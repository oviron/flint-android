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

  // Edits the profile's `rules:` list in place: the lines [edit] leaves alone
  // stay as written, where a model rewrite would turn an app routed to a group
  // into one routed to the exit group. When the running core then refuses the
  // edit, the file goes back as it was. Returns the refusal, or null.
  Future<String?> editProfileRules(
    int profileId,
    List<RoutingRule> Function(List<RoutingRule> rules) edit,
  ) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    final raw = await file.exists() ? await file.readAsString() : 'rules: []\n';
    final doc = ProfileRulesDocument(raw);
    final String next;
    try {
      next = doc.withRules(edit(doc.rules));
    } on ProfileRulesWriteException catch (e) {
      return e.message;
    }
    return _writeValidatedApply(file, profileId, next, restore: raw);
  }

  // Validate the candidate config, persist it, and hot-apply when it targets the
  // active profile. Returns a validation error (file untouched) or null. With
  // [restore], a core that refuses to run the saved file gets [restore] back.
  Future<String?> _writeValidatedApply(
    File file,
    int profileId,
    String next, {
    String? restore,
  }) async {
    final error = await coreController.validateConfigWithData(next);
    if (error.isNotEmpty) return error;
    await file.safeWriteAsString(next);
    // Like a raw-editor save, so everything keyed on the file (Network Rules bake) sees the edit.
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile != null) {
      putProfile(profile.copyWith(lastUpdateDate: DateTime.now()));
    }
    if (profileId == _ref.read(currentProfileIdProvider)) {
      // The apply compares the tunnel's app list with this off-graph YAML read.
      return applyOrRestore(
        apply: () {
          _ref.invalidate(effectiveAccessControlProvider);
          return applyProfile(force: true);
        },
        restore: restore == null ? null : () => file.safeWriteAsString(restore),
        refusal: appLocalizations.diagApplyFailed,
      );
    }
    return null;
  }
}

// Hot-applies a saved edit. When the core refuses to run it and [restore] is
// given, the file goes back and that is applied instead, and [refusal] is
// returned; without [restore] a refusal is left to the apply's own notice.
Future<String?> applyOrRestore({
  required Future<bool> Function() apply,
  Future<void> Function()? restore,
  required String refusal,
}) async {
  if (await apply() || restore == null) return null;
  await restore();
  await apply();
  return refusal;
}
