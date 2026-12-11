import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/core/core.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/transfer.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final backupControllerProvider = Provider<BackupController>(
  BackupController.new,
);

/// Backs the app's data up, restores it, and takes it over from the other
/// local build.
class BackupController {
  final Ref _ref;

  BackupController(this._ref);

  UiHost get _ui => _ref.read(uiHostProvider);

  CoreController get _core => _ref.read(coreControllerProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  Future<void> shakingStore() async {
    final profileIds = _ref.read(
      profilesProvider.select((state) => state.map((item) => item.id)),
    );
    final scriptIds = await _ref.read(
      scriptsProvider.future.select(
        (state) async => (await state).map((item) => item.id),
      ),
    );
    await _deleteStoreFilesExcept(profileIds, scriptIds);
  }

  Future<void> _deleteStoreFilesExcept(
    Iterable<int> profileIds,
    Iterable<int> scriptIds,
  ) async {
    final pathsToDelete = await shakingProfileTask(
      profileIds: profileIds,
      scriptIds: scriptIds,
    );
    await Future.wait(
      pathsToDelete.map((path) async {
        final res = await _core.deleteFile(path);
        if (res.isNotEmpty) throw res;
      }),
    );
  }

  // In the lane of profile writes and applies, so no profile file changes
  // while it is read: the database copied at one moment, the files of the
  // copy's rows and the settings of that moment.
  Future<String> backup() => _profileQueue.run(() async {
    final snapshot = await appPath.tempFilePath;
    try {
      final fileNames = await snapshotDatabase(database, snapshot);
      final config = _ref.read(configProvider);
      final configMap = backupConfigMap(
        config,
        version: await preferences.getVersion(),
        includeDavCreds: config.appSettingProps.includeDavCredsInBackup,
      );
      return await backupTask(configMap, snapshot, fileNames);
    } finally {
      await File(snapshot).safeDelete();
    }
  });

  /// Replaces all of this build's data with the other local build's; false
  /// if the user declined there.
  Future<bool> transferFromSibling() async {
    final archive = File(await appPath.backupFilePath);
    try {
      final from = transfer;
      if (from == null || !await overFlint(() => from.pull(archive.path))) {
        return false;
      }
      await restore(RestoreOption.all, fromSibling: true);
      return true;
    } finally {
      await archive.safeDelete();
    }
  }

  /// Fetches a backup into the archive's place ([download]), then restores
  /// it: decrypted with what [passphrase] gives when it is encrypted, none
  /// restored when that is null. On this controller, with the loading shown
  /// under [title], so the page that asked may go meanwhile. True once
  /// restored; null when nothing was, the failure told.
  Future<bool?> downloadAndRestore(
    RestoreOption option, {
    required Future<void> Function() download,
    required Future<String?> Function() passphrase,
    required String title,
  }) async {
    final path = await appPath.backupFilePath;
    final loading = _ref.read(
      loadingProvider(LoadingTag.backup_restore).notifier,
    );
    return withBackupArchive(path, () async {
      final downloaded = await _ui.loadingRun<bool>(
        () async {
          await download();
          return true;
        },
        loading: loading,
        title: title,
      );
      if (downloaded != true) return null;
      return restoreArchive(option, passphrase: passphrase, title: title);
    });
  }

  /// Restores the archive in place, decrypted with what [passphrase] gives
  /// when it is encrypted (null: none restored), under [title]'s loading.
  /// True once restored; null when nothing was, the failure told.
  Future<bool?> restoreArchive(
    RestoreOption option, {
    required Future<String?> Function() passphrase,
    required String title,
  }) async {
    final path = await appPath.backupFilePath;
    final format = await detectBackupFormat(path);
    final secret = format.encrypted ? await passphrase() : '';
    if (secret == null) return null;
    return _ui.loadingRun<bool>(
      () async {
        if (secret.isNotEmpty) {
          final decrypted = decryptedBackupPath(path);
          await tellingRefusal(() async {
            if (await decryptBackupFileTask(path, decrypted, secret)) {
              await File(decrypted).rename(path);
            }
          });
        }
        await restore(option);
        return true;
      },
      loading: _ref.read(loadingProvider(LoadingTag.backup_restore).notifier),
      title: title,
    );
  }

  // Staged and checked whole first, then committed as one recoverable
  // transaction (restore_transaction.dart), then applied: throws when the
  // core does not take what was restored, which stays restored.
  Future<void> restore(RestoreOption option, {bool fromSibling = false}) async {
    final target = await appRestoreTarget(publish: _publishRestored);
    final hold = _profileQueue;
    // A restore cut off before is finished first: this one stages where it
    // did.
    await completeInterruptedRestore(target, lane: hold);
    final restoreStrategy = _ref.read(
      appSettingProvider.select((state) => state.restoreStrategy),
    );
    final isOverride =
        fromSibling || restoreStrategy == RestoreStrategy.override;
    // A refused archive leaves nothing staged.
    final staged = await restoreTask();
    try {
      await tellingRefusal(
        () => checkStagedProfiles(
          target.stagingDirPath,
          staged.profiles,
          validate: (path) => _core
              .validateConfig(path)
              .withTimeout(
                timeout: profileValidationTimeoutDuration,
                tag: 'validateConfig',
              ),
        ),
      );
    } catch (_) {
      await Directory(target.stagingDirPath).safeDelete(recursive: true);
      rethrow;
    }
    final configMap = staged.configMap;
    final config = option == RestoreOption.onlyProfiles || configMap == null
        ? null
        : _restoredConfig(configMap);
    final switching = _ref.read(selfAppliedSwitchProvider.notifier);
    try {
      await commitRestore(
        target,
        RestoreJournal(
          override: isOverride,
          fromSibling: fromSibling,
          config: config,
          restoredAt: DateTime.now(),
        ),
        hold: hold,
      );
      // Before the first launch apply, that one takes it.
      if (!_ref.read(initProvider)) return;
      // Applied here, awaited, so the person is told what the core did.
      await applyRestored(
        apply: () => _applier.applyProfileVerdict(force: true),
        failure: () => _ref.read(profileApplyResultProvider)?.failure,
      );
    } finally {
      switching.value = null;
    }
  }

  // In the commit's turn of the lane: the restored settings in what the app
  // reads; their change saves them again, as the commit kept them. The
  // profile it picks is applied by restore, not by the switch it makes.
  void _publishRestored(Config config) {
    _ref.read(selfAppliedSwitchProvider.notifier).value =
        config.currentProfileId;
    _useConfig(config);
  }

  // Migrated and checked when it was staged; consent stays this install's,
  // whatever an older archive holds.
  Config _restoredConfig(Map<String, Object?> configMap) => restoredConfig(
    configMap,
    local: _ref.read(appSettingProvider),
    localDav: _ref.read(davSettingProvider),
  );

  // The settings already kept by the commit, now in what the app reads.
  void _useConfig(Config config) {
    _ref.read(patchClashConfigProvider.notifier).value =
        config.patchClashConfig;
    _ref.read(appSettingProvider.notifier).value = config.appSettingProps;
    _ref.read(currentProfileIdProvider.notifier).value =
        config.currentProfileId;
    _ref.read(davSettingProvider.notifier).value = config.davProps;
    _ref.read(themeSettingProvider.notifier).value = config.themeProps;
    _ref.read(vpnSettingProvider.notifier).value = config.vpnProps;
    _ref.read(proxiesStyleSettingProvider.notifier).value =
        config.proxiesStyleProps;
    _ref.read(overrideDnsProvider.notifier).value = config.overrideDns;
    _ref.read(networkSettingProvider.notifier).value = config.networkProps;
    _ref.read(networkRulesSettingsProvider.notifier).value =
        config.networkRulesProps;
  }
}

/// The settings a backup carries: [config] at preferences [version], the
/// WebDAV login only when [includeDavCreds], and never the answer about
/// reports, which belongs to this install.
Map<String, Object?> backupConfigMap(
  Config config, {
  required int version,
  required bool includeDavCreds,
}) {
  // On the models, not the map: toJson leaves the nested ones as objects.
  final dav = config.davProps;
  final kept = config.copyWith(
    appSettingProps: config.appSettingProps.copyWith(
      crashReports: null,
      usageStats: null,
    ),
    davProps: includeDavCreds || dav == null
        ? dav
        : dav.copyWith(user: '', password: ''),
  );
  return kept.toJson()..['version'] = version;
}

/// A restored [configMap], migrated and checked when it was staged, with
/// the answer about reports this install's ([local]) whatever an older
/// archive holds. A backup made without the WebDAV login ([backupConfigMap])
/// keeps the WebDAV details in use ([localDav]), if any: its empty login
/// would only lock this install out of its server.
Config restoredConfig(
  Map<String, Object?> configMap, {
  required AppSettingProps local,
  required DAVProps? localDav,
}) {
  final config = Config.fromJson(configMap);
  final dav = config.davProps;
  final noLogin = dav == null || (dav.user.isEmpty && dav.password.isEmpty);
  return config.copyWith(
    appSettingProps: config.appSettingProps.copyWith(
      crashReports: local.crashReports,
      usageStats: local.usageStats,
    ),
    davProps: noLogin && localDav != null ? localDav : dav,
  );
}
