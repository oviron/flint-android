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
  Future<String?> writeRoutingModel(int profileId, RoutingModel model) =>
      writeRoutingText(profileId, model.patchOnto);

  // [writeRoutingModel] for the text [edit] makes of the file.
  Future<String?> writeRoutingText(
    int profileId,
    String Function(String raw) edit,
  ) => globalState.profileQueue.run(() async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    final raw = await file.exists() ? await file.readAsString() : 'rules: []\n';
    final String next;
    try {
      next = edit(raw);
    } on ProfileRulesWriteException catch (e) {
      return e.message;
    }
    final refusal = await _writeValidatedApply(file, profileId, next);
    if (refusal == null) {
      await recordReleasedApps(
        File(await appPath.getReleasedAppsPath(profileId.toString())),
        before: raw,
        after: next,
      );
    }
    return refusal;
  });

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

  // Edits the profile's `rules:` list in place: the lines [edit] leaves alone
  // stay as written, where a model rewrite would turn an app routed to a group
  // into one routed to the exit group. A null from [edit] leaves the file
  // alone. [check] sees the rules of the config the core would run, built as
  // for the core (Override or script included), and may refuse. The rest is
  // the editor's write ([_writeValidatedApply]). Returns the refusal, or null.
  Future<String?> editProfileRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    CoreRulesCheck? check,
  }) => globalState.profileQueue.run(() async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    final raw = await file.exists() ? await file.readAsString() : 'rules: []\n';
    final String next;
    try {
      final doc = ProfileRulesDocument(raw);
      final rules = edit(doc.rules);
      if (rules == null) return null;
      next = doc.withRules(rules);
    } on ProfileRulesWriteException catch (e) {
      return e.message;
    }
    if (check != null) {
      final built = await coreConfigFor(profileId, yaml: next);
      final refusal = check(built.rules, built.exitGroup);
      if (refusal != null) return refusal;
    }
    return _writeValidatedApply(file, profileId, next);
  });

  // The config the core would run for [profileId] with [yaml]
  // as its file and [addedRules] as its Override: the builder the core's
  // setup uses.
  Future<({List<String> rules, String? exitGroup})> coreConfigFor(
    int profileId, {
    String? yaml,
    List<Rule>? addedRules,
  }) async {
    final setupState = await _ref.read(setupStateProvider(profileId).future);
    final config = await getProfile(
      setupState: addedRules == null
          ? setupState
          : setupState.copyWith(addedRules: addedRules),
      patchConfig: _ref.read(patchClashConfigProvider),
      rawYaml: yaml,
    );
    return (
      rules: [for (final rule in config['rules'] as List? ?? const []) '$rule'],
      // Where an Override rule «через VPN» (`@VPN`) was sent.
      exitGroup: exitGroupOfConfig(config),
    );
  }

  // Puts [rule] first among the profile's own Override rules («Стандартный»),
  // the layer a subscription update keeps, or in the place of [replaces]
  // there. [check] sees the rules of the config the core would run and may
  // refuse; a core that then refuses to run it gets the Override back as it
  // was. Returns the refusal, or null.
  Future<String?> putOverrideRule(
    int profileId,
    Rule rule, {
    Rule? replaces,
    CoreRulesCheck? check,
  }) => globalState.profileQueue.run(() async {
    final dao = database.rulesDao;
    final own = await dao.allProfileAddedRules(profileId).get();
    final all = await dao.allAddedRules(profileId).get();
    final ownIds = {for (final r in own) r.id};
    final put = replaces == null
        ? rule
        : rule.copyWith(id: replaces.id, order: replaces.order);
    final candidate = replaces == null
        ? [
            for (final r in all)
              if (!ownIds.contains(r.id)) r,
            put,
            for (final r in all)
              if (ownIds.contains(r.id)) r,
          ]
        : [for (final r in all) r.id == replaces.id ? put : r];
    if (check != null) {
      final built = await coreConfigFor(profileId, addedRules: candidate);
      final refusal = check(built.rules, built.exitGroup);
      if (refusal != null) return refusal;
    }
    // First among the profile's own rules, or where the replaced one stood.
    final at = replaces == null
        ? 0
        : own.indexWhere((r) => r.id == replaces.id).clamp(0, own.length);
    await putProfileRuleAt(dao, profileId, put, at);
    return _applyOverride(
      profileId,
      restore: () => replaces == null
          ? dao.delRules([put.id])
          : putProfileRuleAt(dao, profileId, replaces, at),
    );
  });

  // Undoes [putOverrideRule]: [added] goes, [replaced] comes back in its
  // place.
  Future<String?> takeBackOverrideRule(
    int profileId,
    Rule added, {
    Rule? replaced,
  }) => globalState.profileQueue.run(() async {
    final dao = database.rulesDao;
    if (replaced == null) {
      await dao.delRules([added.id]);
    } else {
      final own = await dao.allProfileAddedRules(profileId).get();
      final at = own.indexWhere((r) => r.id == replaced.id);
      await putProfileRuleAt(dao, profileId, replaced, at == -1 ? 0 : at);
    }
    return _applyOverride(profileId);
  });

  // Applies the profile once its setup state holds the Override just saved.
  Future<String?> _applyOverride(
    int profileId, {
    Future<void> Function()? restore,
  }) async {
    _ref.invalidate(addedRuleStreamProvider(profileId));
    await _ref.read(setupStateProvider(profileId).future);
    if (profileId != _ref.read(currentProfileIdProvider)) return null;
    if (restore == null) {
      await applyProfile(force: true);
      return null;
    }
    final runs = await applyOrRevert(
      apply: () => applyProfile(force: true, stopOnFailure: false),
      revert: () async {
        await restore();
        _ref.invalidate(addedRuleStreamProvider(profileId));
        await _ref.read(setupStateProvider(profileId).future);
      },
      applyAgain: () => applyProfile(force: true),
    );
    return runs ? null : appLocalizations.diagApplyFailed;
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
        put: putProfile,
        download: (profile) async {
          try {
            return await profile.update();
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
    // A profile without servers is let be one; an edit does not make it one.
    final hadProxy =
        await preferences.getAppliedProfileId() == profileId &&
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
      putProfile(profile.copyWith(editedAt: DateTime.now()));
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
  // file: the start downloads it or says so) and the names it lacks. A subscription split by remarks is converted first, on
  // copies of its files, so the groups it brings count. The whole set is
  // compared with the file's before ([writeProfileFile]).
  Future<List<String>> _checkBuiltConfig(int profileId) async {
    final config = await getProfile(
      setupState: await _ref.read(setupStateProvider(profileId).future),
      patchConfig: _ref.read(patchClashConfigProvider),
    );
    final message = await coreController.validateConfigWithData(
      await encodeYamlTask(config),
    );
    await withRemarkGroups(profileId, config);
    return [
      for (final problem in await allProfileProblems(
        config,
        coreController.validateFilter,
      ))
        profileProblemText(appLocalizations, problem),
      if (message.isNotEmpty && !isGeoDataError(message)) message,
      ...await missingInConfig(
        config,
        encode: encodeYamlTask,
        splits: false,
        convert: (_) async {},
      ),
    ];
  }

  /// Adds to [config], a built config being checked, the groups a
  /// subscription split by remarks brings, when something it names is
  /// missing otherwise. It works on copies of the cached files and reads no
  /// network, so a save never waits for the subscription's server.
  Future<void> withRemarkGroups(int profileId, Map<String, dynamic> config) =>
      addRemarkGroups(
        config,
        splits: () async =>
            (await _proxyProviders(profileId)).any(splitsByRemark),
        convert: (config) => _materializeSubscriptions(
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
    // The apply compares the tunnel's app list with this off-graph YAML read.
    _ref.invalidate(effectiveAccessControlProvider);
    loading.start();
    try {
      final refusal = await runOnCore(
        profileId,
        setup: () async {
          await _setupConfig();
          await updateGroups();
          await updateProviders();
        },
        currentId: () => _ref.read(currentProfileIdProvider),
        appliedId: preferences.getAppliedProfileId,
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

/// Reads the rules of the config built for the core, and the exit group an
/// Override rule «через VPN» went to there; a message refuses the edit.
typedef CoreRulesCheck =
    String? Function(List<String> coreRules, String? exitGroup);
