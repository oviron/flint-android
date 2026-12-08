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
  // into one routed to the exit group. A null from [edit] leaves the file
  // alone. When the running core then refuses the edit, the file goes back as
  // it was. One such edit runs at a time. Returns the refusal, or null.
  Future<String?> editProfileRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit,
  ) => profileEdits.run(() async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    final raw = await file.exists() ? await file.readAsString() : 'rules: []\n';
    final doc = ProfileRulesDocument(raw);
    final String next;
    try {
      final rules = edit(doc.rules);
      if (rules == null) return null;
      next = doc.withRules(rules);
    } on ProfileRulesWriteException catch (e) {
      return e.message;
    }
    return _writeValidatedApply(file, profileId, next, restore: raw);
  });

  // Marks the profile as changed, so everything keyed on its file (the
  // Network Rules bake) reads it again.
  void _touchProfile(int profileId) {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile != null) {
      putProfile(profile.copyWith(lastUpdateDate: DateTime.now()));
    }
  }

  // Validate the candidate config, persist it, and hot-apply when it targets the
  // active profile. Returns a validation error (file untouched) or null. With
  // [restore], a core that refuses to run the saved file gets [restore] back,
  // unless the file changed again meanwhile, and the tunnel stays up on the
  // config it ran before.
  Future<String?> _writeValidatedApply(
    File file,
    int profileId,
    String next, {
    String? restore,
  }) async {
    final error = await coreController.validateConfigWithData(next);
    if (error.isNotEmpty) return error;
    await file.safeWriteAsString(next);
    _touchProfile(profileId);
    if (profileId == _ref.read(currentProfileIdProvider)) {
      // The apply compares the tunnel's app list with this off-graph YAML read.
      return applyOrRestore(
        apply: ({required bool stopOnFailure}) {
          _ref.invalidate(effectiveAccessControlProvider);
          return applyProfile(force: true, stopOnFailure: stopOnFailure);
        },
        restore: restore == null
            ? null
            : () async {
                final restored = await restoreIfUnchanged(
                  read: file.readAsString,
                  write: file.safeWriteAsString,
                  written: next,
                  previous: restore,
                );
                if (restored) _touchProfile(profileId);
              },
        refusal: appLocalizations.diagApplyFailed,
      );
    }
    return null;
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

// Runs profile edits one after another, so an edit that is refused and
// restored never overlaps one that started after it.
class SerialTasks {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() task) {
    final result = _tail.then((_) => task());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

final profileEdits = SerialTasks();
