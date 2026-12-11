import 'dart:async';
import 'dart:io';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flint/common/quickstart_repair.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/state.dart';
import 'package:flint/update/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'common/common.dart';
import 'database/database.dart';
import 'l10n/l10n.dart';
import 'models/models.dart';

/// The channel of a build, told by the package it is installed as: the
/// one Gradle picked when it built it.
enum BuildChannel {
  stable,
  canary,
  dev;

  /// A package of no updating channel, such as a local `.dev` build, is dev.
  static BuildChannel ofPackage(String installedPackage) =>
      switch (updateChannelFor(installedPackage)) {
        UpdateChannel.stable => stable,
        UpdateChannel.canary => canary,
        null => dev,
      };
}

/// What is fixed for the process and read where no provider graph is: the
/// channel of the build, and the package's info, which [bootstrap] reads
/// before the graph (the updater, a request's User-Agent, the banner over
/// the app read them). State that changes as the app runs lives in
/// providers; the dialogs over the app are [UiHost]'s, the lane of profile
/// writes is [profileQueueProvider]'s.
@immutable
class AppBuild {
  final PackageInfo packageInfo;

  const AppBuild({required this.packageInfo});

  /// Any build but a stable release.
  static bool get isPre => channel != BuildChannel.stable;

  /// The channel of the running package. Read before [bootstrap] sets the
  /// package, it is stable: no banner and no forced crash.
  static BuildChannel get channel => BuildChannel.ofPackage(runningPackageName);
}

/// This process's build, set once by [bootstrap].
late final AppBuild appBuild;

/// Builds the provider graph at launch: the system's colours, a restore cut
/// off before, the stored settings brought up to date, the profiles and the
/// last groups shown, and the strings of the language.
Future<ProviderContainer> bootstrap(int version) => _Bootstrap().run(version);

class _Bootstrap {
  Future<ProviderContainer> run(int version) async {
    final colors = await _readSystemColors();
    return await _initData(version, colors);
  }

  Future<SystemColors> _readSystemColors() async {
    ({Color light, Color dark})? wallpaper;
    Color? accent;
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette != null) {
        wallpaper = (
          light: palette.toColorScheme().primary,
          dark: palette.toColorScheme(brightness: Brightness.dark).primary,
        );
      }
      accent = await DynamicColorPlugin.getAccentColor();
    } catch (e) {
      commonPrint.log('dynamic color unavailable: $e');
    }
    return SystemColors(
      accent: accent ?? const Color(defaultPrimaryColor),
      wallpaper: wallpaper,
    );
  }

  Future<ProviderContainer> _initData(int version, SystemColors colors) async {
    final appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      requests: FixedList(maxLength),
      logs: FixedList(maxLength),
      traffics: FixedList(30),
      totalTraffic: const Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final appStateOverrides = buildAppStateOverrides(appState);
    appBuild = AppBuild(packageInfo: await PackageInfo.fromPlatform());
    initRunningPackageName(appBuild.packageInfo.packageName);
    await _completeInterruptedRestore();
    final configMap = await preferences.getConfigMap();
    final config = await migrateStoredConfig(
      configMap,
      seedAccepted: _seedAccepted,
      repairProfiles: () => repairQuickStartTunnels(
        database.profilesDao,
        profilePath: (id) => appPath.getProfilePath('$id'),
        sync: (paths) async => app?.syncFiles(paths),
      ),
    );
    await _moveStoredAccessControl();
    final configOverrides = buildConfigOverrides(config);
    final overrides = <Override>[
      ...appStateOverrides,
      ...configOverrides,
      systemColorsProvider.overrideWithValue(colors),
    ];
    final container = ProviderContainer(overrides: overrides);
    final profiles = await database.profilesDao.all().get();
    container.read(profilesProvider.notifier).setAndReorder(profiles);
    // Hydrate the proxy groups from the last persisted snapshot so the Proxies
    // screen renders immediately instead of blinking empty until the core loads.
    final currentProfileId = config.currentProfileId;
    if (currentProfileId != null) {
      final snapshot = await preferences.getGroupsSnapshot(currentProfileId);
      if (snapshot.isNotEmpty) {
        container.read(groupsProvider.notifier).value = snapshot;
      }
    }
    await AppLocalizations.load(
      utils.getLocaleForString(config.appSettingProps.locale) ??
          WidgetsBinding.instance.platformDispatcher.locale,
    );
    return container;
  }

  // A restore cut off after its commit began is finished before anything
  // reads the settings, the rows or the profile files. One that cannot be,
  // tried twice, stops the launch on its error (RestoreNotFinished): the app
  // never starts on half-restored data, and the next launch tries again.
  Future<void> _completeInterruptedRestore() async {
    if (await completeInterruptedRestore(await appRestoreTarget())) {
      commonPrint.log('finished an interrupted restore');
    }
  }

  // The app sets the database migration took out of the profile rows go into
  // the profile files, at every launch while any is left (one whose file is
  // missing stays). The file and its directory entry are on disk before the
  // set is cleared, so a power loss in between moves it again.
  Future<void> _moveStoredAccessControl() async {
    final stored = await database.profilesDao.storedAccessControl();
    if (stored.isEmpty) return;
    await moveStoredAccessControl(
      stored,
      passByFailures: true,
      readProfile: (id) async {
        final file = File(await appPath.getProfilePath('$id'));
        return await file.exists() ? file.readAsString() : null;
      },
      writeProfile: (id, yaml) async {
        final file = File(await appPath.getProfilePath('$id'));
        await file.writeAtomically(yaml);
        await app?.syncFiles([file.path, file.parent.path]);
      },
      clear: (id, {required edited}) => database.profilesDao.clearAccessControl(
        id,
        editedAt: edited ? DateTime.now() : null,
      ),
    );
  }

  // The first accepted snapshot of an upgraded install, from what older builds
  // kept in the preferences, so a start without the app always has one to
  // run; kept on disk by the Android side only when it has none yet.
  Future<void> _seedAccepted() async {
    final legacy = await preferences.legacyStartState();
    final profiles = await database.profilesDao.all().get();
    final snapshot = legacyAcceptedSnapshot(
      sharedState: legacy.sharedState,
      appliedProfileId: legacy.appliedProfileId,
      revisionOf: (id) => profiles.getProfile(id)?.revision,
    );
    if (snapshot == null) return;
    await app?.writeAccepted(snapshot, onlyIfAbsent: true);
  }
}
