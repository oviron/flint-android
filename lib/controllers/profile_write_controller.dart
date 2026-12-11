import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/read_settled.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flint/providers/profile_update_errors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileWriteControllerProvider = Provider<ProfileWriteController>(
  ProfileWriteController.new,
);

/// The one write of a profile's file, behind every change made to it: the
/// editor's and Diagnostics' through the profile edit repo
/// ([ProfileEditRepo]), and a subscription update. The core checks the text
/// before the file changes, the app checks the config it builds from it, and
/// the running core has its say when the profile is in use; a refusal leaves
/// the file, the servers and what runs as they were.
class ProfileWriteController {
  final Ref _ref;

  ProfileWriteController(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  ConfigBuilder get _builder => _ref.read(configBuilderProvider);

  ProxiesController get _proxies => _ref.read(proxiesControllerProvider);

  ProfilesController get _profiles => _ref.read(profilesControllerProvider);

  // The profile's file; '' when it has none.
  Future<String> readProfileText(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return await file.exists() ? file.readAsString() : '';
  }

  // Writes [next] as the profile's file ([saveProfileText]) and applies it
  // when the profile is the active one. Returns why it was refused, or null.
  Future<String?> writeProfileText(int profileId, String next) =>
      _profileQueue.run(
        () async => saveProfileText(
          file: File(await appPath.getProfilePath(profileId.toString())),
          releasedApps: File(
            await appPath.getReleasedAppsPath(profileId.toString()),
          ),
          next: next,
          validate: _core.validateConfigWithData,
          save: ({required write, required onWritten, required onPutBack}) =>
              _writeProfile(
                profileId,
                write: write,
                onWritten: onWritten,
                onPutBack: onPutBack,
              ),
          onChanged: () => _touchProfile(profileId),
        ),
      );

  // The config the core would run for [profileId]: its setup with [change]
  // made to it, and [yaml] as its file when given. The groups a subscription
  // split by remarks brings count, as when a write is checked.
  Future<Map<String, dynamic>> buildProfileConfig(
    int profileId, {
    SetupState Function(SetupState current)? change,
    String? yaml,
  }) async {
    final setupState = await _ref.readSettled(
      setupStateProvider(profileId).future,
    );
    final config = await _builder.getProfile(
      setupState: change?.call(setupState) ?? setupState,
      patchConfig: _ref.read(patchClashConfigProvider),
      rawYaml: yaml,
    );
    await _withRemarkGroups(profileId, config);
    return config;
  }

  // Applies [profileId] once its setup holds the Override just stored. When
  // the core does not start it, [revert] puts the previous Override back and
  // that runs again, without stopping the VPN. Returns why, or null.
  Future<String?> applyOverride(
    int profileId, {
    Future<void> Function()? revert,
  }) async {
    await _overrideSettled(profileId);
    if (profileId != _ref.read(currentProfileIdProvider)) return null;
    if (revert == null) {
      await _applier.applyProfile(force: true);
      return null;
    }
    final runs = await applyOrRevert(
      apply: () => _applier.applyProfile(force: true, stopOnFailure: false),
      revert: () async {
        await revert();
        await _overrideSettled(profileId);
      },
      applyAgain: () => _applier.applyProfile(force: true),
    );
    return runs ? null : appLocalizations.edBApplyRefused;
  }

  // The setup state reads the Override rules from their own stream: refresh
  // it and wait for it, so the apply sees what was just stored.
  Future<void> _overrideSettled(int profileId) async {
    _ref.invalidate(addedRuleStreamProvider(profileId));
    await _ref.readSettled(setupStateProvider(profileId).future);
  }

  // Downloads a subscription again, from [url] when it is a new link, and
  // keeps it and the link once the core takes it. Returns why it did not, or
  // null. Runs inside the profile's queue.
  Future<String?> updateProfileChecked(int profileId, {String? url}) async {
    Object? failure;
    final asked =
        url ?? _ref.read(profilesProvider).getProfile(profileId)?.url ?? '';
    final refusal = await clearedOnSuccess(
      _ref.read(profileUpdateErrorsProvider.notifier),
      profileId,
      newLink: url != null,
      () => updateStoredProfile(
        url: url,
        stored: () => _ref.read(profilesProvider).getProfile(profileId),
        put: _profiles.putProfile,
        download: (profile) async {
          try {
            return await profile.update(
              lane: _profileQueue,
              validate: _core.validateConfig,
            );
          } catch (e) {
            failure = e;
            rethrow;
          }
        },
        save: ({required write, required onWritten, required onPutBack}) =>
            _writeProfile(
              profileId,
              write: write,
              onWritten: onWritten,
              onPutBack: onPutBack,
            ),
        gone: appLocalizations.edANotFound,
      ),
    );
    // To Diagnostics → Logs; also for an update from the editor.
    if (refusal != null) {
      commonPrint.log(
        updateFailureText(asked, failure ?? refusal),
        logLevel: LogLevel.warning,
      );
    }
    return refusal;
  }

  Future<String?> _writeProfile(
    int profileId, {
    required Future<String?> Function() write,
    required void Function() onWritten,
    required void Function() onPutBack,
  }) async {
    // A profile without servers is let be one; an edit does not make it one.
    final hadProxy =
        await loadAppliedProfileId() == profileId &&
        _ref.read(groupsProvider).hasProxy;
    return writeProfileFile(
      cache: await _holdProviderFiles(profileId),
      files: [
        File(await appPath.getProfilePath(profileId.toString())),
        File(await appPath.getOriginalPath(profileId.toString())),
      ],
      write: write,
      active: () => profileId == _ref.read(currentProfileIdProvider),
      checkBuilt: () => _checkBuiltConfig(profileId),
      apply: () => _applyWritten(profileId, hadProxy: hadProxy),
      restore: () async {
        final refusal = await _applyWritten(profileId, hadProxy: hadProxy);
        // Not even the old file runs now: the usual handling of that.
        if (refusal != null) await _applier.applyProfile(force: true);
      },
      onWritten: onWritten,
      onPutBack: onPutBack,
    );
  }

  // Like a raw-editor save, so everything keyed on the file (Network Rules
  // bake) sees the edit.
  void _touchProfile(int profileId) {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile != null) {
      _profiles.putProfile(profile.copyWith(editedAt: DateTime.now()));
    }
  }

  // The servers the profile runs with, to come back with its file.
  Future<ProviderCacheHold?> _holdProviderFiles(int profileId) async {
    try {
      return await holdProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
      );
    } catch (e) {
      commonPrint.log('holdProviderCache: ${errorText(e)}');
      return null;
    }
  }

  // Everything wrong with the config the profile on disk builds, with the
  // override and the app's own settings in it: what keeps it from starting
  // that only a start would show ([allProfileProblems]), the core's verdict
  // (but for a geo database it could not load, which says nothing of the
  // file: the start downloads it or says so) and the names it lacks. A
  // subscription split by remarks is converted first, on copies of its
  // files, so the groups it brings count. The whole set is compared with the
  // file's before ([writeProfileFile]).
  Future<List<String>> _checkBuiltConfig(int profileId) async {
    final config = await _builder.getProfile(
      setupState: await _ref.readSettled(setupStateProvider(profileId).future),
      patchConfig: _ref.read(patchClashConfigProvider),
    );
    final message = await _core.validateConfigWithData(
      await encodeYamlTask(config),
    );
    await _withRemarkGroups(profileId, config);
    return [
      for (final problem in await allProfileProblems(
        config,
        _core.validateFilter,
      ))
        profileProblemText(appLocalizations, problem),
      if (message.isNotEmpty && !isGeoDataError(message)) message,
      ...await missingInConfig(config, encode: encodeYamlTask),
    ];
  }

  // Adds to [config], a built config being checked, the groups a
  // subscription split by remarks brings, when something it names is missing
  // otherwise. It works on copies of the cached files and reads no network,
  // so a save never waits for the subscription's server.
  Future<void> _withRemarkGroups(int profileId, Map<String, dynamic> config) =>
      addRemarkGroups(
        config,
        splits: () async =>
            (await _builder.proxyProviders(profileId)).any(splitsByRemark),
        convert: (config) => _builder.materializeSubscriptions(
          config,
          _ref.read(profilesProvider).getProfile(profileId),
          preview: true,
        ),
      );

  // Has the core run the active profile and returns why it does not, or null.
  // Unlike [applyProfile] it leaves the VPN on, for the caller to put a
  // working file back.
  Future<String?> _applyWritten(int profileId, {required bool hadProxy}) async {
    final loading = _ref.read(loadingProvider(LoadingTag.proxies).notifier);
    // The Settings page shows the app set of this off-graph YAML read.
    _ref.invalidate(effectiveAccessControlProvider);
    loading.start();
    try {
      final refusal = await runOnCore(
        profileId,
        setup: () async {
          await _applier.setupConfig();
          await _proxies.updateGroups();
          await _proxies.updateProviders();
        },
        currentId: () => _ref.read(currentProfileIdProvider),
        appliedId: loadAppliedProfileId,
        geoRefusal: appLocalizations.edAGeoRefused,
      );
      if (refusal != null) return refusal;
      return hadProxy && !_ref.read(groupsProvider).hasProxy
          ? appLocalizations.noProxy
          : null;
    } finally {
      unawaited(loading.stop());
    }
  }
}
