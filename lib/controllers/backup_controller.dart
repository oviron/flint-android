part of '../controller.dart';

extension BackupControllerExt on AppController {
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
    final pathsToDelete = await shakingProfileTask(VM2(profileIds, scriptIds));
    await Future.wait(
      pathsToDelete.map((path) async {
        final res = await coreController.deleteFile(path);
        if (res.isNotEmpty) throw res;
      }),
    );
  }

  // In the lane of profile writes and applies, so no profile file changes
  // while it is read: the database copied at one moment, the files of the
  // copy's rows and the settings of that moment.
  Future<String> backup() => globalState.profileQueue.run(() async {
    final snapshot = await appPath.tempFilePath;
    try {
      final fileNames = await snapshotDatabase(database, snapshot);
      final configMap = _ref.read(configProvider).toJson();
      configMap['version'] = await preferences.getVersion();
      final includeDavCreds = _ref.read(
        appSettingProvider.select((state) => state.includeDavCredsInBackup),
      );
      // Consent to reports belongs to this install: a backup neither carries
      // it nor brings it to another.
      configMap['appSettingProps'] = _ref
          .read(appSettingProvider)
          .copyWith(crashReports: null, usageStats: null);
      if (!includeDavCreds) {
        final davProps = configMap['davProps'];
        if (davProps is Map<String, Object?>) {
          davProps['user'] = '';
          davProps['password'] = '';
        }
      }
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

  // Staged and checked whole first, then committed as one recoverable
  // transaction (restore_transaction.dart), then applied: throws when the
  // core does not take what was restored, which stays restored.
  Future<void> restore(RestoreOption option, {bool fromSibling = false}) async {
    final target = await appRestoreTarget(publish: _publishRestored);
    final hold = globalState.profileQueue;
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
          validate: (path) => coreController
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
      if (!await applyProfile(force: true)) {
        throw appLocalizations.setRestoreNotApplied(
          _ref.read(profileApplyResultProvider)?.failure ??
              appLocalizations.homeErrNoReplyTitle,
        );
      }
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
  Config _restoredConfig(Map<String, Object?> configMap) {
    final config = Config.fromJson(configMap);
    final local = _ref.read(appSettingProvider);
    return config.copyWith(
      appSettingProps: config.appSettingProps.copyWith(
        crashReports: local.crashReports,
        usageStats: local.usageStats,
      ),
    );
  }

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
