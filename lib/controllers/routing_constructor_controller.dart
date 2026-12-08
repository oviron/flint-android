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
      profileEdits.run(() async {
        final file = File(await appPath.getProfilePath(profileId.toString()));
        final raw = await file.exists()
            ? await file.readAsString()
            : 'rules: []\n';
        final String next;
        try {
          next = model.toYaml(raw);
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
  // for the core (Override or script included), and may refuse. See
  // [editProfileFile] for the rest. Returns the refusal, or null.
  Future<String?> editProfileRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    CoreRulesCheck? check,
  }) => profileEdits.run(() async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    Future<String> read() async =>
        await file.exists() ? await file.readAsString() : 'rules: []\n';
    return editProfileFile(
      read: read,
      write: file.safeWriteAsString,
      edit: (raw) {
        final doc = ProfileRulesDocument(raw);
        final rules = edit(doc.rules);
        return rules == null ? null : doc.withRules(rules);
      },
      validate: coreController.validateConfigWithData,
      check: check == null
          ? null
          : (next) async {
              final built = await coreConfigFor(profileId, yaml: next);
              return check(built.rules, built.exitGroup);
            },
      apply: profileId == _ref.read(currentProfileIdProvider)
          ? ({required bool stopOnFailure}) {
              _ref.invalidate(effectiveAccessControlProvider);
              return applyProfile(force: true, stopOnFailure: stopOnFailure);
            }
          : null,
      touch: () => _touchProfile(profileId),
      changedMeanwhile: appLocalizations.diagProfileChanged,
      refused: appLocalizations.diagApplyFailed,
    );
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
  }) => profileEdits.run(() async {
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
    final order =
        put.order ?? indexing.generateKeyBetween(own.firstOrNull?.order, null)!;
    await _putOverride(profileId, put, order);
    return _applyOverride(
      profileId,
      restore: () => replaces == null
          ? dao.delRules([put.id])
          : _putOverride(profileId, replaces, replaces.order),
    );
  });

  // Undoes [putOverrideRule]: [added] goes, [replaced] comes back.
  Future<String?> takeBackOverrideRule(
    int profileId,
    Rule added, {
    Rule? replaced,
  }) => profileEdits.run(() async {
    final dao = database.rulesDao;
    if (replaced == null) {
      await dao.delRules([added.id]);
    } else {
      await _putOverride(profileId, replaced, replaced.order);
    }
    return _applyOverride(profileId);
  });

  Future<void> _putOverride(int profileId, Rule rule, String? order) async {
    final dao = database.rulesDao;
    await dao.putProfileAddedRule(profileId, rule);
    if (order != null) {
      await dao.orderProfileAddedRule(profileId, ruleId: rule.id, order: order);
    }
  }

  // Applies the profile once its setup state holds the Override just saved.
  Future<String?> _applyOverride(
    int profileId, {
    Future<void> Function()? restore,
  }) async {
    _ref.invalidate(addedRuleStreamProvider(profileId));
    await _ref.read(setupStateProvider(profileId).future);
    if (profileId != _ref.read(currentProfileIdProvider)) return null;
    return applyOrRestore(
      apply: ({required bool stopOnFailure}) =>
          applyProfile(force: true, stopOnFailure: stopOnFailure),
      restore: restore == null
          ? null
          : () async {
              await restore();
              _ref.invalidate(addedRuleStreamProvider(profileId));
              await _ref.read(setupStateProvider(profileId).future);
            },
      refusal: appLocalizations.diagApplyFailed,
    );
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
  Future<String?> updateProfileChecked(int profileId, {String? url}) =>
      updateStoredProfile(
        url: url,
        stored: () => _ref.read(profilesProvider).getProfile(profileId),
        put: putProfile,
        download: (profile) => profile.update(),
        save: ({required write, required onWritten, required onPutBack}) =>
            _writeProfile(
              profileId,
              write: write,
              onWritten: onWritten,
              onPutBack: onPutBack,
            ),
        gone: appLocalizations.edANotFound,
      );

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
    final config = await getProfile(
      setupState: await _ref.read(setupStateProvider(profileId).future),
      patchConfig: _ref.read(patchClashConfigProvider),
    );
    final message = await coreController.validateConfigWithData(
      await encodeYamlTask(config),
    );
    if (message.isNotEmpty && !isGeoDataWarning(message)) return [message];
    return missingInConfig(
      config,
      encode: encodeYamlTask,
      splits: (await _proxyProviders(profileId)).any(splitsByRemark),
      convert: (config) => _materializeSubscriptions(
        config,
        _ref.read(profilesProvider).getProfile(profileId),
        preview: true,
      ),
    );
  }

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

// Hot-applies a saved edit. When the core refuses to run it and [restore] is
// given, the tunnel is left up, the file goes back and that is applied
// instead (stopping the tunnel only if that fails too), and [refusal] is
// returned; without [restore] a refusal is left to the apply's own notice.
Future<String?> applyOrRestore({
  required Future<bool> Function({required bool stopOnFailure}) apply,
  Future<void> Function()? restore,
  required String refusal,
}) async {
  if (await apply(stopOnFailure: restore == null) || restore == null) {
    return null;
  }
  await restore();
  await apply(stopOnFailure: true);
  return refusal;
}

// Puts [previous] back only while the file still holds what this edit
// [written]: an edit saved meanwhile is never undone by an older refusal.
Future<bool> restoreIfUnchanged({
  required Future<String> Function() read,
  required Future<void> Function(String) write,
  required String written,
  required String previous,
}) async {
  if (await read() != written) return false;
  await write(previous);
  return true;
}

// One edit of a profile file: [edit] the text read, [validate] the result,
// let [check] refuse it, then write it only if the file still holds what was
// read (a subscription update saved meanwhile wins), and apply it when it is
// the active profile ([apply] not null). A refused apply puts the old text
// back (see [applyOrRestore]). [touch] tells the profile's readers (the
// Network Rules bake) after the outcome is known. Returns the refusal, or
// null.
Future<String?> editProfileFile({
  required Future<String> Function() read,
  required Future<void> Function(String text) write,
  required String? Function(String raw) edit,
  required Future<String> Function(String next) validate,
  Future<String?> Function(String next)? check,
  Future<bool> Function({required bool stopOnFailure})? apply,
  required void Function() touch,
  required String changedMeanwhile,
  required String refused,
}) async {
  final raw = await read();
  final String? next;
  try {
    next = edit(raw);
  } on ProfileRulesWriteException catch (e) {
    return e.message;
  }
  if (next == null) return null;
  final error = await validate(next);
  if (error.isNotEmpty) return error;
  final refusal = await check?.call(next);
  if (refusal != null) return refusal;
  if (await read() != raw) return changedMeanwhile;
  await write(next);
  final result = apply == null
      ? null
      : await applyOrRestore(
          apply: apply,
          restore: () => restoreIfUnchanged(
            read: read,
            write: write,
            written: next!,
            previous: raw,
          ),
          refusal: refused,
        );
  touch();
  return result;
}

/// Reads the rules of the config built for the core, and the exit group an
/// Override rule «через VPN» went to there; a message refuses the edit.
typedef CoreRulesCheck =
    String? Function(List<String> coreRules, String? exitGroup);
