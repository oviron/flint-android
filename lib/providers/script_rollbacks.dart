// The way back for scripts refreshed by link, kept per profile that uses
// them until that profile is applied once with the new version. A profile
// not active at the refresh is only built later, when it is switched to;
// if the core refuses it then, the old version comes back. The records are
// kept on disk, so a restart in between does not lose the way back.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/services/profile_queue.dart';
import 'package:flint/common/common.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';

/// The previous version of one refreshed script, and the profiles still to
/// prove the new one.
class ScriptRollback {
  final Set<int> profileIds;
  final String content;

  const ScriptRollback({required this.profileIds, required this.content});
}

/// Where the records live between runs.
abstract interface class ScriptRollbackStore {
  Future<Map<int, ScriptRollback>> load();

  Future<void> save(Map<int, ScriptRollback> records);
}

/// One JSON file in the app's folder, beside the scripts.
class FileScriptRollbackStore implements ScriptRollbackStore {
  /// The folder; the app's own unless given.
  final Future<String> Function()? directory;

  const FileScriptRollbackStore({this.directory});

  Future<File> get _file async => File(
    join(
      await (directory ?? () => appPath.homeDirPath)(),
      'script_rollbacks.json',
    ),
  );

  @override
  Future<Map<int, ScriptRollback>> load() async {
    final file = await _file;
    if (!await file.exists()) return const {};
    final data = json.decode(await file.readAsString());
    if (data is! Map) return const {};
    return {
      for (final e in data.entries)
        if (int.tryParse('${e.key}') case final id?)
          if (e.value case {
            'profiles': final List<dynamic> profiles,
            'content': final String content,
          })
            id: ScriptRollback(
              profileIds: {
                for (final p in profiles)
                  if (p is int) p,
              },
              content: content,
            ),
    };
  }

  @override
  Future<void> save(Map<int, ScriptRollback> records) async {
    final file = await _file;
    if (records.isEmpty) {
      await file.safeDelete();
      return;
    }
    await file.safeWriteAsStringAtomic(
      json.encode({
        for (final e in records.entries)
          '${e.key}': {
            'profiles': e.value.profileIds.toList(),
            'content': e.value.content,
          },
      }),
    );
  }
}

final scriptRollbackStoreProvider = Provider<ScriptRollbackStore>(
  (_) => const FileScriptRollbackStore(),
);

/// Writes [content] back as script [scriptId]; nothing when it is gone.
typedef ScriptRestorer = Future<void> Function(int scriptId, String content);

final scriptRestorerProvider = Provider<ScriptRestorer>(
  (ref) => (scriptId, content) async {
    final script = (await ref.read(scriptsProvider.future)).get(scriptId);
    if (script == null) return;
    // A refresh still running for it drops what it fetched.
    final generations = ref.read(scriptGenerationsProvider);
    generations[scriptId] = (generations[scriptId] ?? 0) + 1;
    ref
        .read(scriptsProvider.notifier)
        .put(await script.save(content, lane: ref.read(profileQueueProvider)));
  },
);

/// How many times each script was deleted or saved by hand. A refresh that
/// began before sees another number when it ends and drops what it fetched,
/// so a reset or a manual edit is not undone by a download still in flight.
final scriptGenerationsProvider = Provider<Map<int, int>>((ref) => {});

final scriptRollbacksProvider =
    NotifierProvider<ScriptRollbacks, Map<int, ScriptRollback>>(
      ScriptRollbacks.new,
    );

class ScriptRollbacks extends Notifier<Map<int, ScriptRollback>> {
  late Future<void> _loaded;
  // What this run decided before the saved records were read: they give
  // way to it.
  final _settled = <int>{};
  final _proven = <int>{};
  Future<void> _writing = Future.value();

  @override
  Map<int, ScriptRollback> build() {
    _loaded = _load();
    return const {};
  }

  Future<void> _load() async {
    Map<int, ScriptRollback> saved;
    try {
      saved = await ref.read(scriptRollbackStoreProvider).load();
    } catch (e) {
      commonPrint.log('script rollbacks not read: ${errorText(e)}');
      return;
    }
    final merged = <int, ScriptRollback>{
      for (final e in saved.entries)
        if (!_settled.contains(e.key) &&
            e.value.profileIds.difference(_proven).isNotEmpty)
          e.key: ScriptRollback(
            profileIds: e.value.profileIds.difference(_proven),
            content: e.value.content,
          ),
    };
    if (merged.isEmpty) return;
    _set({...merged, ...state});
  }

  void _set(Map<int, ScriptRollback> next) {
    state = next;
    final store = ref.read(scriptRollbackStoreProvider);
    _writing = _writing.then((_) async {
      try {
        await store.save(next);
      } catch (e) {
        commonPrint.log('script rollbacks not saved: ${errorText(e)}');
      }
    });
  }

  /// Done once the saved records are read and every change is written.
  Future<void> get settled async {
    await _loaded;
    await _writing;
  }

  /// Keeps [content], the version before a refresh, for script [scriptId]
  /// until each of [profileIds] has been applied with the new one.
  void register(int scriptId, Set<int> profileIds, String content) {
    _settled.add(scriptId);
    if (profileIds.isEmpty) {
      clear(scriptId);
      return;
    }
    _set({
      ...state,
      scriptId: ScriptRollback(profileIds: profileIds, content: content),
    });
  }

  /// The script is settled another way (taken back, deleted, edited).
  void clear(int scriptId) {
    _settled.add(scriptId);
    if (!state.containsKey(scriptId)) return;
    _set({...state}..remove(scriptId));
  }

  /// [profileId] was applied in full and the core took it: its scripts are
  /// proven.
  void applied(int profileId) {
    _proven.add(profileId);
    if (!state.values.any((r) => r.profileIds.contains(profileId))) return;
    _set({
      for (final e in state.entries)
        if (e.value.profileIds.difference({profileId}).isNotEmpty)
          e.key: ScriptRollback(
            profileIds: e.value.profileIds.difference({profileId}),
            content: e.value.content,
          ),
    });
  }

  /// The previous content of each script [profileId] runs unproven, by
  /// script ID; empty when there is none.
  Future<Map<int, String>> previousScriptsFor(int profileId) async {
    await _loaded;
    return {
      for (final e in state.entries)
        if (e.value.profileIds.contains(profileId)) e.key: e.value.content,
    };
  }

  /// [profileId] was refused: puts back the scripts it got new versions
  /// of. True when something was put back, so the profile can be built
  /// again.
  Future<bool> restoreFor(int profileId) async {
    await _loaded;
    final due = {
      for (final e in state.entries)
        if (e.value.profileIds.contains(profileId)) e.key: e.value.content,
    };
    if (due.isEmpty) return false;
    _settled.addAll(due.keys);
    _set({
      for (final e in state.entries)
        if (!due.containsKey(e.key)) e.key: e.value,
    });
    final restore = ref.read(scriptRestorerProvider);
    for (final e in due.entries) {
      await restore(e.key, e.value);
    }
    return true;
  }
}

/// Whether [config] carries servers of its own or providers that bring
/// them; without either nothing but direct and reject is left to route to.
bool hasProxies(Map<String, dynamic> config) =>
    (config['proxies'] is List && (config['proxies'] as List).isNotEmpty) ||
    (config['proxy-providers'] is Map &&
        (config['proxy-providers'] as Map).isNotEmpty);

/// Why [built], a profile's config after its script ran, cannot run, or
/// null when it can: a rule target or group member that does not exist, no
/// servers left where [before] (the config before the script, when known)
/// had some, or what the core says when it parses it ([validate]).
Future<String?> scriptedConfigProblem(
  Map<String, dynamic> built, {
  Map<String, dynamic>? before,
  required Future<String> Function(Map<String, dynamic> config) validate,
}) async {
  final missing = missingReferences(built);
  if (missing.isNotEmpty) {
    return appLocalizations.setScriptMissingTargets(missing.join(', '));
  }
  if ((before == null || hasProxies(before)) && !hasProxies(built)) {
    return appLocalizations.setScriptNoProxies;
  }
  final message = await validate(built);
  return message.isEmpty ? null : message;
}

/// What follows an apply. [done]: the core took it. [retry]: the scripts
/// the profile ran before are back, so it is applied again. [fallBack]: the
/// profile that ran before is applied instead. [superseded]: another
/// profile was chosen meanwhile and its own apply follows. [stop]: nothing
/// is left to try.
enum ApplyFollowUp { done, retry, fallBack, superseded, stop }

/// Settles an apply that built [builtProfileId] while [selectedProfileId]
/// is the profile chosen now; the two differ when another was picked during
/// the apply, and only the built one's records are touched.
Future<ApplyFollowUp> settleProfileApply(
  ScriptRollbacks rollbacks, {
  required bool accepted,
  required int? builtProfileId,
  required int? selectedProfileId,
  int? fallbackProfileId,
}) async {
  if (accepted) {
    if (builtProfileId != null) rollbacks.applied(builtProfileId);
    return ApplyFollowUp.done;
  }
  final current = builtProfileId == selectedProfileId;
  if (builtProfileId != null && await rollbacks.restoreFor(builtProfileId)) {
    return current ? ApplyFollowUp.retry : ApplyFollowUp.superseded;
  }
  if (!current) return ApplyFollowUp.superseded;
  if (fallbackProfileId != null && fallbackProfileId != builtProfileId) {
    return ApplyFollowUp.fallBack;
  }
  return ApplyFollowUp.stop;
}

/// What one apply step that built [attempted] means, decided inside the
/// step: the core's [failure] (null when it took the profile) settles the
/// script records first ([settleProfileApply]), so a refused profile is
/// tried again with its old scripts or replaced by [fallbackProfileId];
/// only then does [guard] judge the switch. A core that did not answer
/// settles nothing.
Future<ApplyOutcome> settleApplyStep(
  ProfileSwitchGuard guard,
  ScriptRollbacks rollbacks, {
  required int? attempted,
  required int? current,
  required String? failure,
  int? fallbackProfileId,
  required Iterable<int> profileIds,
}) async {
  final unanswered = failure == coreNoReply;
  if (!unanswered) {
    switch (await settleProfileApply(
      rollbacks,
      accepted: failure == null,
      builtProfileId: attempted,
      selectedProfileId: current,
      // A profile deleted during the switch is no way back.
      fallbackProfileId: profileIds.contains(fallbackProfileId)
          ? fallbackProfileId
          : null,
    )) {
      case ApplyFollowUp.retry:
        return const ApplyRetry();
      case ApplyFollowUp.fallBack:
        return ApplyFallBack(fallbackProfileId!);
      case ApplyFollowUp.done || ApplyFollowUp.superseded || ApplyFollowUp.stop:
    }
  }
  return guard.finish(
    attempted: attempted,
    current: current,
    failure: failure,
    unanswered: unanswered,
    profileIds: profileIds,
  );
}

/// Applies until it settles: [step] runs one apply (with the fallback still
/// to try) and says what follows. A retry runs it again; a fallback is
/// [select]ed and applied in the same call. Returns the last outcome and
/// whether the fallback is what runs now.
Future<({ApplyOutcome outcome, bool fellBack})> applyUntilSettled({
  required Future<ApplyOutcome> Function(int? fallbackProfileId) step,
  required void Function(int profileId) select,
  int? fallbackProfileId,
}) async {
  var fallback = fallbackProfileId;
  var fellBack = false;
  while (true) {
    final outcome = await step(fallback);
    switch (outcome) {
      case ApplyRetry():
        continue;
      case ApplyFallBack(:final profileId):
        select(profileId);
        fallback = null;
        fellBack = true;
      default:
        return (outcome: outcome, fellBack: fellBack);
    }
  }
}

/// The profile a switch that applies itself is bringing in (its target,
/// then its fallback), or null. A change of the chosen profile to it, or
/// through null on the way, is not applied a second time.
final selfAppliedSwitchProvider = NotifierProvider<SelfAppliedSwitch, int?>(
  SelfAppliedSwitch.new,
);

class SelfAppliedSwitch extends Notifier<int?> {
  @override
  int? build() => null;

  int? get value => state;

  set value(int? next) => state = next;
}

/// Whether a change of the built profile from [prev] to [next] needs a
/// full apply of its own, given the switch in flight ([switching]).
bool needsFullSetup(int? prev, int? next, int? switching) {
  if (prev == next) return false;
  if (switching == null) return true;
  return next != null && next != switching;
}

/// A profile baked for the network-rules service, and the same profile
/// built with the scripts it ran before their refresh, which the service
/// tries when the core refuses the first.
typedef BakedProfile = ({
  Map<String, dynamic> config,
  Map<String, dynamic>? previous,
});

/// Builds profile [profileId] for a start the app does not watch: the
/// network-rules service switches to it on its own. While a script of the
/// profile waits for proof, the build is checked first; a refused one puts
/// the previous script back and is built again, as a refused switch in the
/// app does. One that passes comes with a build on the previous scripts,
/// for the core to fall back on.
Future<BakedProfile> buildProvenProfile(
  int profileId, {
  required Future<Map<String, dynamic>> Function(
    int profileId,
    Map<int, String> scriptContents,
  )
  build,
  required ScriptRollbacks rollbacks,
  required Future<String?> Function(Map<String, dynamic> config) check,
}) async {
  final config = await build(profileId, const {});
  if (config.isEmpty) return (config: config, previous: null);
  final previousScripts = await rollbacks.previousScriptsFor(profileId);
  if (previousScripts.isEmpty) return (config: config, previous: null);
  final problem = await check(config);
  if (problem == null) {
    final previous = await build(profileId, previousScripts);
    return (config: config, previous: previous.isEmpty ? null : previous);
  }
  commonPrint.log('profile $profileId refused with a new script: $problem');
  if (!await rollbacks.restoreFor(profileId)) {
    return (config: config, previous: null);
  }
  return (config: await build(profileId, const {}), previous: null);
}
