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
    final stash =
        _ref.read(profilesProvider).getProfile(profileId)?.appFilterStash ??
        const AppFilterStash();
    final result = switchTunnelMode(
      current: current,
      stashInclude: stash.include,
      stashExclude: stash.exclude,
      newMode: newMode,
    );
    final error = await writeRoutingModel(profileId, result.model);
    if (error != null) return error;
    _ref
        .read(profilesProvider.notifier)
        .updateProfile(
          profileId,
          (p) => p.copyWith(
            appFilterStash: AppFilterStash(
              include: result.stashInclude,
              exclude: result.stashExclude,
            ),
          ),
        );
    return null;
  }

  // Replaces the profile file with [text] through the same checked path as
  // the constructor. Returns the core's refusal (file untouched) or null.
  Future<String?> writeProfileYaml(int profileId, String text) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return _writeValidatedApply(file, profileId, text);
  }

  // Validate the candidate file and the config built from it, persist it,
  // and hot-apply when it targets the active profile. Returns the reason it
  // was not saved (previous file kept and running) or null.
  Future<String?> _writeValidatedApply(
    File file,
    int profileId,
    String next,
  ) async {
    Future<String> read() async =>
        await file.exists() ? await file.readAsString() : '';
    final previous = await read();
    final active = profileId == _ref.read(currentProfileIdProvider);
    final error = await checkedProfileWrite(
      previous: previous,
      next: next,
      read: read,
      validate: coreController.validateConfigWithData,
      write: file.safeWriteAsString,
      validateBuilt: () => _validateBuiltConfig(profileId),
      apply: active
          ? () {
              // Stamped before the apply, so the setup it records already has
              // the new date and the next apply does not run it again.
              _touchProfile(profileId);
              // The apply compares the tunnel's app list with this off-graph YAML read.
              _ref.invalidate(effectiveAccessControlProvider);
              return applyProfile(force: true, keepRunningOnFailure: true);
            }
          : null,
      changedMeanwhile: appLocalizations.edBProfileChangedMeanwhile,
      applyRefused: appLocalizations.edBApplyRefused,
      keptNewer: appLocalizations.edBApplyRefusedKeptNewer,
    );
    if (error != null) return error;
    if (!active) _touchProfile(profileId);
    return null;
  }

  // Like a raw-editor save, so everything keyed on the file (Network Rules
  // bake) sees the edit.
  void _touchProfile(int profileId) {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile != null) {
      putProfile(profile.copyWith(lastUpdateDate: DateTime.now()));
    }
  }

  // The config the core would run for [profileId], checked by the core; a
  // failure to build it (a script error) is a refusal too.
  Future<String> _validateBuiltConfig(int profileId) async {
    final setupState = await _ref.read(setupStateProvider(profileId).future);
    final config = await getProfile(
      setupState: setupState,
      patchConfig: _ref.read(patchClashConfigProvider),
    );
    // The core's check of a config skips references; a profile that is not
    // running would only fail on its next start.
    final bad = firstBadRule(config);
    if (bad != null) return appLocalizations.edBBadRule(bad);
    final missing = missingReferences(config);
    if (missing.isNotEmpty) {
      return appLocalizations.edBMissingReference(missing.first);
    }
    return coreController.validateConfigWithData(await encodeYamlTask(config));
  }
}
