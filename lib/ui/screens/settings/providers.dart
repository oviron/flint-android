// State the settings screens read from the system rather than from the
// stored config.

import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/dav_client.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/transfer.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'logic.dart';

/// Whether Android leaves Flint out of battery optimisation; null where it
/// cannot be told (not Android, or not read yet).
final batteryExemptionProvider = NotifierProvider<BatteryExemption, bool?>(
  BatteryExemption.new,
);

class BatteryExemption extends Notifier<bool?> {
  @override
  bool? build() {
    // The permission plugin is Android only; tests run on the host.
    if (!system.isAndroid) return null;
    // Read again on every return to the app: the exemption is also granted
    // from onboarding's own request and changed in the system settings.
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(lifecycle.dispose);
    unawaited(refresh());
    return null;
  }

  Future<void> refresh() async {
    final status = await Permission.ignoreBatteryOptimizations.status;
    if (!ref.mounted) return;
    state = status.isGranted;
  }

  /// Shows the system request; Android answers in its own dialog.
  Future<void> request() async {
    final status = await requestOverFlint(
      Permission.ignoreBatteryOptimizations,
    );
    if (!ref.mounted) return;
    state = status.isGranted;
  }
}

/// Live updates on this phone: whether they exist (Android 16 QPR1+) and
/// whether the system allows them for Flint.
final liveUpdateStateProvider =
    NotifierProvider<LiveUpdateSystem, ({bool supported, bool allowed})>(
      LiveUpdateSystem.new,
    );

class LiveUpdateSystem extends Notifier<({bool supported, bool allowed})> {
  @override
  ({bool supported, bool allowed}) build() {
    final plugin = app;
    if (plugin == null) return (supported: false, allowed: false);
    // The switch is flipped in the system settings, so read again on return.
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(lifecycle.dispose);
    unawaited(refresh());
    return (supported: false, allowed: false);
  }

  Future<void> refresh() async {
    final next = await app?.getLiveUpdateState();
    if (next == null || !ref.mounted) return;
    state = next;
  }

  Future<void> openSettings() async {
    final plugin = app;
    if (plugin != null) await overFlint(plugin.openLiveUpdateSettings);
  }
}

/// «Подключаться при включении телефона»: the boot receiver is enabled.
/// Null where there is no such receiver.
final autoStartProvider = NotifierProvider<AutoStart, bool?>(AutoStart.new);

class AutoStart extends Notifier<bool?> {
  @override
  bool? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final enabled = await app?.isAutoStartEnabled();
    if (!ref.mounted) return;
    state = enabled;
  }

  Future<void> set(bool enabled) async {
    state = enabled;
    await app?.setAutoStartEnabled(enabled);
  }
}

/// How many rules the profile has, as its editor counts them; null when its
/// file cannot be read.
final profileRuleCountProvider = FutureProvider.autoDispose.family<int?, int>((
  ref,
  profileId,
) async {
  ref.watch(profileProvider(profileId).select((p) => p?.revision));
  try {
    final model = await ref
        .read(profileEditorIoProvider)
        .readRouting(profileId);
    return model.globalRules.length;
  } on Exception catch (e) {
    commonPrint.log('routing rules unreadable: $e', logLevel: LogLevel.warning);
    return null;
  }
});

/// The `sniffer:` block of the active profile's YAML; null without a
/// profile or when the file cannot be read.
final profileSnifferProvider = FutureProvider.autoDispose<ProfileSniffer?>((
  ref,
) async {
  final profile = ref.watch(currentProfileProvider);
  if (profile == null) return null;
  try {
    final path = await appPath.getProfilePath(profile.id.toString());
    return profileSnifferOf(await File(path).readAsString());
  } on Exception catch (e) {
    commonPrint.log('profile unreadable: $e', logLevel: LogLevel.warning);
    return null;
  }
});

/// Size and age of a geo database on the device; null when it is missing.
/// The core restarts its date when a check finds it current.
final geoFileInfoProvider = FutureProvider.autoDispose
    .family<FileInfo?, GeoItem>((ref, item) async {
      try {
        final file = geoFileOf(item, await appPath.homeDirPath);
        if (!await file.exists()) return null;
        return FileInfo(
          size: await file.length(),
          lastModified: await file.lastModified(),
        );
      } on FileSystemException catch (e) {
        commonPrint.log('geo file unreadable: $e', logLevel: LogLevel.warning);
        return null;
      }
    });

/// The name of the other local build of Flint, if it is installed.
final siblingBuildProvider = FutureProvider.autoDispose<String?>(
  (ref) => transfer?.sibling() ?? Future.value(),
);

/// Where the debug log is written.
final logDirectoryProvider = FutureProvider.autoDispose<String?>(
  (ref) => app?.getLogDirectory() ?? Future.value(),
);

/// The version of the installed app.
final appVersionProvider = Provider<String>(
  (ref) => globalState.packageInfo.version,
);

/// When the WebDAV backup was last written; null when unbound or unknown.
final davLastBackupProvider = FutureProvider.autoDispose<DateTime?>((
  ref,
) async {
  final dav = ref.watch(davSettingProvider);
  if (dav == null) return null;
  return DAVClient(dav).lastBackupTime();
});
