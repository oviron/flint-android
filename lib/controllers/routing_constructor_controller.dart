part of '../controller.dart';

// Constructor and Advanced editors share one validated hot-apply write path so
// they never diverge.
extension RoutingConstructorController on AppController {
  Future<RoutingModel> readRoutingModel(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    if (!await file.exists()) {
      return const RoutingModel(
        exitGroup: quickStartExitGroup,
        lists: [],
        scenarios: [],
        apps: [],
      );
    }
    return RoutingModel.fromYaml(await file.readAsString());
  }

  // Materializes [model] onto the live profile (rest preserved) and hot-applies
  // on the active profile. Returns a validation error (file untouched) or null.
  Future<String?> writeRoutingModel(int profileId, RoutingModel model) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    final raw = await file.exists() ? await file.readAsString() : 'rules: []\n';
    final String next;
    try {
      next = model.toYaml(raw);
    } on ProfileRulesWriteException catch (e) {
      return e.message;
    }
    return _writeValidatedApply(file, profileId, next);
  }

  // Switches tunnel mode, preserving each mode's app selection via the
  // per-profile stash so passing through `all` never loses a list. Returns a
  // validation error (nothing persisted) or null.
  Future<String?> applyTunnelModeSwitch(
    int profileId,
    TunnelMode newMode,
  ) async {
    final current = await readRoutingModel(profileId);
    if (current.tunnelMode == newMode) return null;
    final stash = appFilterStash(profileId) ?? const AppFilterStash();
    final result = switchTunnelMode(
      current: current,
      stashInclude: stash.include,
      stashExclude: stash.exclude,
      newMode: newMode,
    );
    final error = await writeRoutingModel(profileId, result.model);
    if (error != null) return error;
    putAppFilterStash(
      profileId,
      AppFilterStash(
        include: result.stashInclude,
        exclude: result.stashExclude,
      ),
    );
    return null;
  }

  AppFilterStash? appFilterStash(int profileId) =>
      _ref.read(profilesProvider).getProfile(profileId)?.appFilterStash;

  void putAppFilterStash(int profileId, AppFilterStash? stash) => _ref
      .read(profilesProvider.notifier)
      .updateProfile(profileId, (p) => p.copyWith(appFilterStash: stash));

  // Replaces the profile's whole file. Returns the core's refusal (file
  // untouched) or null.
  Future<String?> replaceProfileYaml(int profileId, String yaml) async =>
      _writeValidatedApply(
        File(await appPath.getProfilePath(profileId.toString())),
        profileId,
        yaml,
      );

  // Downloads a subscription again, from [url] when it is a new link, and
  // keeps it and the link once the core takes it. Returns why it did not, or
  // null. For the editor, whose edits wait in the profile's queue.
  Future<String?> updateProfileChecked(int profileId, {String? url}) async {
    Profile? stored() => _ref.read(profilesProvider).getProfile(profileId);
    final before = stored();
    if (before == null) return appLocalizations.edANotFound;
    final asked = before.copyWith(url: url ?? before.url);
    late Profile updated;
    _ref.read(isUpdatingProvider(asked.updatingKey).notifier).value = true;
    try {
      return await _writeProfile(
        profileId,
        write: () async {
          updated = await asked.update();
          return null;
        },
        onWritten: () {
          if (stored() case final now?) {
            putProfile(
              updatedProfile(asked: asked, updated: updated, now: now),
            );
          }
        },
        onPutBack: () {
          if (stored() case final now?) {
            putProfile(
              now.copyWith(
                url: before.url,
                lastUpdateDate: before.lastUpdateDate,
                subscriptionInfo: before.subscriptionInfo,
                autoUpdateDuration: before.autoUpdateDuration,
              ),
            );
          }
        },
      );
    } finally {
      _ref.read(isUpdatingProvider(asked.updatingKey).notifier).value = false;
    }
  }

  // Validates the candidate profile, persists it, and hot-applies when it is
  // the active one. Returns why it was refused (the file and what runs are as
  // before) or null.
  Future<String?> _writeValidatedApply(File file, int profileId, String next) =>
      _writeProfile(
        profileId,
        write: () async {
          final message = await coreController.validateConfigWithData(next);
          if (message.isNotEmpty) return message;
          await file.safeWriteAsString(next);
          return null;
        },
        onWritten: () => _touchProfile(profileId),
        onPutBack: () => _touchProfile(profileId),
      );

  Future<String?> _writeProfile(
    int profileId, {
    required Future<String?> Function() write,
    required void Function() onWritten,
    required void Function() onPutBack,
  }) async {
    // What the edit could break: a profile that did not run before it is not
    // held to running after.
    final ran = await preferences.getAppliedProfileId() == profileId;
    final hadProxy = ran && _ref.read(groupsProvider).hasProxy;
    return writeProfileFile(
      cache: await _holdProviderFiles(profileId),
      file: File(await appPath.getProfilePath(profileId.toString())),
      write: write,
      active: () => profileId == _ref.read(currentProfileIdProvider),
      checkBuilt: () => _checkBuiltConfig(profileId),
      apply: () => _applyWritten(profileId, ran: ran, hadProxy: hadProxy),
      restore: () async {
        final refusal = await _applyWritten(
          profileId,
          ran: ran,
          hadProxy: hadProxy,
        );
        // Not even the old file runs now: the usual handling of that.
        if (refusal != null) await applyProfile(force: true);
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
      putProfile(profile.copyWith(lastUpdateDate: DateTime.now()));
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
      commonPrint.log('holdProviderCache: $e');
      return null;
    }
  }

  // What is wrong with the config the profile on disk builds, with the
  // override and the app's own settings in it. Only a geo database problem is
  // let through, as setup does.
  Future<List<String>> _checkBuiltConfig(int profileId) async {
    final config = await encodeYamlTask(
      await getProfile(
        setupState: await _ref.read(setupStateProvider(profileId).future),
        patchConfig: _ref.read(patchClashConfigProvider),
      ),
    );
    final message = await coreController.validateConfigWithData(config);
    if (message.isNotEmpty && !isGeoDataWarning(message)) return [message];
    // Subscriptions the app materializes bring groups of their own on setup.
    return await _profileHasXrayProviders(profileId)
        ? const []
        : danglingTargetsIn(config);
  }

  // Has the core run the active profile and returns why it does not, or null.
  // Unlike [applyProfile] it leaves the VPN on, for the caller to put a
  // working file back.
  Future<String?> _applyWritten(
    int profileId, {
    required bool ran,
    required bool hadProxy,
  }) async {
    final loading = _ref.read(loadingProvider(LoadingTag.proxies).notifier);
    // The apply compares the tunnel's app list with this off-graph YAML read.
    _ref.invalidate(effectiveAccessControlProvider);
    loading.start();
    try {
      await _setupConfig();
      await updateGroups();
      await updateProviders();
      // Another profile was picked meanwhile; that one is not this edit's.
      if (profileId != _ref.read(currentProfileIdProvider)) return null;
      // Setup passes over a geo database error, with the core on its defaults.
      if (ran && await preferences.getAppliedProfileId() != profileId) {
        return appLocalizations.edAGeoRefused;
      }
      return hadProxy && !_ref.read(groupsProvider).hasProxy
          ? appLocalizations.noProxy
          : null;
    } catch (e) {
      if (ran) return '$e';
      // It did not run before either; keep what was mended so far.
      globalState.showNotifier('$e');
      return null;
    } finally {
      unawaited(loading.stop());
    }
  }
}
