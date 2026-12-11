import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/controllers/profile_write_controller.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/database/database.dart';
import 'package:flint/ingest/pipeline.dart' as pipeline;
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_model.dart'
    as routing
    show switchTunnelMode;
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_undo.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// How replacing a profile's file went; neither when nothing was picked.
typedef FileReplacement = ({bool replaced, String? error});

// A tunnel mode switch: the profile on both sides of it, the app lists the
// other modes kept before it, and what it wrote, to go back.
typedef ModeSwitch = ({
  RoutingModel before,
  RoutingModel after,
  AppFilterStash? stash,
  ProfileEdit written,
});

/// Every read and write the profile editor makes of a profile, and the
/// changes Diagnostics makes to one. There is one write: [edit] reads the
/// file, changes it and writes it as one step in the app's profile lane
/// ([queue]), so a change is made to the profile as it is then, and two
/// screens and an undo never overwrite each other. The write itself
/// ([writeChecked]) is checked by the core and applied on the active
/// profile; a refusal comes back as the reason, with the file as it was.
/// [undo] takes back any edit, and the Override changes the same way
/// through [changeOverride].
///
/// Subclasses stand for the world outside: the file, the core, the
/// database and the phone. The app's is [AppProfileEditRepo]; tests have
/// their own.
abstract class ProfileEditRepo implements ProfileFileEditor {
  final _written = StreamController<int>.broadcast();

  /// The profiles written through this repo, as they are written.
  Stream<int> get written => _written.stream;

  /// The lane the profile's writes run in: the app's one lane for every
  /// profile write and apply.
  SerialQueue get queue;

  /// The profile's file; '' when it has none.
  Future<String> readYaml(int profileId);

  Future<RoutingModel> readModel(int profileId) async =>
      RoutingModel.fromYaml(await readYaml(profileId));

  /// Where the editor shows rule [number] of the profile's file.
  Future<RulePlace?> rulePlace(int profileId, int number) async =>
      rulePlaceOf(await readYaml(profileId), number);

  /// Writes [text] as the profile's file through the core's checks and
  /// applies it on the active profile; the reason it was not written, or
  /// null.
  @protected
  Future<String?> writeChecked(int profileId, String text);

  /// Reads the file, passes it to [change] and writes what comes back, all
  /// in one turn of the lane. [check] sees the new text before it is
  /// written and may refuse it.
  @override
  Future<ProfileEdit> edit(
    int profileId,
    String? Function(String yaml) change, {
    Future<String?> Function(String next)? check,
  }) => queue.run(() async {
    final before = await readYaml(profileId);
    ProfileEdit refused(String error) =>
        ProfileEdit(error: error, before: before, after: before);
    final String? next;
    try {
      next = change(before);
      if (next == null || next == before) {
        return ProfileEdit(before: before, after: before);
      }
      if (await check?.call(next) case final refusal?) return refused(refusal);
    } on EditRefused catch (e) {
      return refused(e.message);
    } catch (e) {
      return refused(errorText(e));
    }
    return _write(profileId, before, next);
  });

  Future<ProfileEdit> _write(int profileId, String before, String next) async {
    final error = await writeChecked(profileId, next);
    if (error == null) _written.add(profileId);
    return ProfileEdit(
      error: error,
      byCore: error != null,
      before: before,
      after: error == null ? next : before,
    );
  }

  /// Takes back [done], as every edit is taken back ([undoneFile]): the
  /// file as it was while nothing changed it since. After another change
  /// [redo] is made again on the file as it is; it gives null when what it
  /// takes back was changed since. Then, as without a [redo], nothing is
  /// taken back and the answer is [ProfileEdit.stale].
  Future<ProfileEdit> undo(
    int profileId,
    ProfileEdit done, {
    RoutingChange? redo,
  }) {
    if (!done.written) {
      return edit(
        profileId,
        (yaml) => redo == null ? null : patchModel(yaml, redo),
      );
    }
    return queue.run(() async {
      final now = await readYaml(profileId);
      final String? next;
      try {
        next = undoneFile(now, (before: done.before, after: done.after), redo);
      } catch (e) {
        return ProfileEdit(error: errorText(e), before: now, after: now);
      }
      if (next == null || next == now) {
        return ProfileEdit(before: now, after: now, stale: next == null);
      }
      return _write(profileId, now, next);
    });
  }

  /// The app lists of the tunnel modes not in use.
  AppFilterStash? appFilterStash(int profileId);

  @protected
  void putAppFilterStash(int profileId, AppFilterStash? stash);

  /// Switches which apps enter the tunnel; each mode keeps its own app list
  /// ([routing.switchTunnelMode]). The mode is read, switched and written
  /// with the lists it keeps in one turn of the lane, so an edit queued
  /// before it is not undone. [done] is null when [error] says why not.
  Future<({ModeSwitch? done, String? error})> switchTunnelMode(
    int profileId,
    TunnelMode mode,
  ) => queue.run(() async {
    final stash = appFilterStash(profileId);
    RoutingModel? before;
    AppFilterStash? kept;
    final written = await edit(profileId, (yaml) {
      final current = before = RoutingModel.fromYaml(yaml);
      if (current.tunnelMode == mode) return null;
      final result = routing.switchTunnelMode(
        current: current,
        stashInclude: stash?.include ?? const [],
        stashExclude: stash?.exclude ?? const [],
        newMode: mode,
      );
      kept = AppFilterStash(
        include: result.stashInclude,
        exclude: result.stashExclude,
      );
      return patchModel(yaml, (_) => result.model);
    });
    if (written.error case final error?) return (done: null, error: error);
    if (kept case final next?) putAppFilterStash(profileId, next);
    return (
      done: (
        before: before ?? RoutingModel.fromYaml(written.before),
        after: RoutingModel.fromYaml(written.after),
        stash: stash,
        written: written,
      ),
      error: null,
    );
  });

  /// Takes a switch back as any edit is ([undo]), unless the mode was
  /// switched again since; the app lists of the other modes come back with
  /// it.
  Future<ProfileEdit> undoTunnelMode(int profileId, ModeSwitch s) =>
      queue.run(() async {
        final undone = await undo(
          profileId,
          s.written,
          redo: (now) => now.tunnelMode == s.after.tunnelMode
              ? now.withModeUndone(before: s.before, after: s.after)
              : null,
        );
        if (undone.written) putAppFilterStash(profileId, s.stash);
        return undone;
      });

  /// Downloads the subscription again, from [url] when it is a new link,
  /// and keeps it once the core takes it; why it did not, or null.
  @protected
  Future<String?> download(int profileId, {String? url});

  /// [download] in the lane; the edits wait for it.
  Future<String?> updateSubscription(int profileId, {String? url}) =>
      queue.run(() async {
        final String? error;
        try {
          error = await download(profileId, url: url);
        } catch (e) {
          return errorText(e);
        }
        if (error == null) _written.add(profileId);
        return error;
      });

  /// The text of a file the person picks; null when nothing was picked. A
  /// file that is not UTF-8 text is refused, not read with stand-ins.
  Future<String?> pickTextFile();

  /// Replaces the whole file with one the person picks, as an [edit]. The
  /// picker is open outside the lane, so applies and other writes go on
  /// meanwhile.
  Future<FileReplacement> replaceFile(int profileId) async {
    final String? text;
    try {
      text = await pickTextFile();
    } catch (e) {
      return (replaced: false, error: errorText(e));
    }
    if (text == null) return (replaced: false, error: null);
    final result = await edit(profileId, (_) => text);
    return (replaced: result.error == null, error: result.error);
  }

  /// Edits the profile's `rules:` in place: the lines [change] leaves alone
  /// stay as written, where a model rewrite would turn an app routed to a
  /// group into one routed to the exit group. A null from [change] leaves
  /// the file alone. [check] reads the rules of the config the core would
  /// run with the new file, Override or script included, and may refuse it.
  /// Only the lines that change are written
  /// ([ProfileRulesDocument.withRulesPatched]); the answer is the edit, for
  /// [undo].
  Future<ProfileEdit> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) change, {
    CoreRulesCheck? check,
  }) => edit(
    profileId,
    (yaml) {
      final doc = ProfileRulesDocument(yaml);
      final rules = change(doc.rules);
      return rules == null ? null : doc.withRulesPatched(rules);
    },
    check: check == null
        ? null
        : (next) async =>
              checkCoreRules(await buildConfig(profileId, yaml: next), check),
  );

  /// The profile's own Override rules, as stored, first first.
  Future<List<Rule>> storedOverrideRules(int profileId);

  /// Stores [rule] among the profile's own Override rules at [index].
  @protected
  Future<void> storeOverrideRuleAt(int profileId, Rule rule, int index);

  @protected
  Future<void> deleteRules(List<int> ruleIds);

  @protected
  Future<void> moveOverrideRule(int profileId, int ruleId, int index);

  /// Turns a rule of every profile off for this one, or on again.
  @protected
  Future<void> setRuleDisabled(int profileId, Rule rule, bool disabled);

  /// The config the profile gives with [change] made to its setup and
  /// [yaml] as its file when given, rules and script applied.
  @protected
  Future<Map<dynamic, dynamic>> buildConfig(
    int profileId, {
    SetupState Function(SetupState current)? change,
    String? yaml,
  });

  /// The core's check of a built config; '' when it passes.
  @protected
  Future<String> validateConfig(Map<dynamic, dynamic> config);

  /// The core's verdict on a group or subscription filter: '' when it
  /// compiles it, [coreNoReply] when it did not answer.
  Future<String> validateFilter(String filter);

  /// Runs a stored Override if the profile is the running one. If the core
  /// cannot start it, [revert] puts the previous Override back and that
  /// runs again; the reason is returned then, otherwise null.
  @protected
  Future<String?> applyOverride(
    int profileId, {
    Future<void> Function()? revert,
  });

  /// Changes how the profile is overridden (the mode, the script, a rule):
  /// the config [candidate] gives is checked first, by the core and by
  /// [check] when given, then [store] keeps it and it is applied ([applyOverride]
  /// with [revert]). Returns the reason it was not kept, or null.
  Future<String?> changeOverride(
    int profileId, {
    required SetupState Function(SetupState current) candidate,
    required Future<void> Function() store,
    required Future<void> Function() revert,
    CoreRulesCheck? check,
  }) => queue.run(() async {
    Map<dynamic, dynamic>? built;
    final refusal = await configRefusal(
      build: () async =>
          built = await buildConfig(profileId, change: candidate),
      describe: (problem) => profileProblemText(appLocalizations, problem),
      validate: validateConfig,
      checkFilter: validateFilter,
    );
    if (refusal.isNotEmpty) return refusal;
    if (check != null && built != null) {
      if (checkCoreRules(built!, check) case final refused?) return refused;
    }
    await store();
    return applyOverride(profileId, revert: revert);
  });

  /// Puts [rule] first among the profile's own Override rules, the layer a
  /// subscription update keeps, or in the place of [replaces] there, as
  /// [changeOverride] changes the Override. Returns the reason it was not
  /// kept, or null.
  Future<String?> putOverrideRule(
    int profileId,
    Rule rule, {
    Rule? replaces,
    CoreRulesCheck? check,
  }) => queue.run(() async {
    final own = await storedOverrideRules(profileId);
    final ownIds = {for (final r in own) r.id};
    final put = replaces == null
        ? rule
        : rule.copyWith(id: replaces.id, order: replaces.order);
    final at = replaces == null
        ? 0
        : own.indexWhere((r) => r.id == replaces.id).clamp(0, own.length);
    return changeOverride(
      profileId,
      // The rules of every profile come before the profile's own.
      candidate: (state) => state.copyWith(
        addedRules: replaces == null
            ? [
                for (final r in state.addedRules)
                  if (!ownIds.contains(r.id)) r,
                put,
                for (final r in state.addedRules)
                  if (ownIds.contains(r.id)) r,
              ]
            : [for (final r in state.addedRules) r.id == replaces.id ? put : r],
      ),
      store: () => storeOverrideRuleAt(profileId, put, at),
      revert: () => replaces == null
          ? deleteRules([put.id])
          : storeOverrideRuleAt(profileId, replaces, at),
      check: check,
    );
  });

  /// Saves an Override rule of the profile from the editor: a new one goes
  /// first, an edited one keeps its place ([putOverrideRule]).
  Future<String?> saveOverrideRule(int profileId, Rule rule) =>
      queue.run(() async {
        final own = await storedOverrideRules(profileId);
        return putOverrideRule(
          profileId,
          rule,
          replaces: own.firstWhereOrNull((r) => r.id == rule.id),
        );
      });

  /// Undoes [putOverrideRule]: [added] goes, [replaced] comes back in its
  /// place, checked as any change of the Override ([changeOverride]).
  /// Returns why it was not, or null.
  Future<String?> takeBackOverrideRule(
    int profileId,
    Rule added, {
    Rule? replaced,
  }) => queue.run(() async {
    if (replaced == null) {
      await deleteRules([added.id]);
      await applyOverride(profileId);
      return null;
    }
    final own = await storedOverrideRules(profileId);
    final found = own.indexWhere((r) => r.id == replaced.id);
    final at = found == -1 ? 0 : found;
    return changeOverride(
      profileId,
      candidate: (state) => state.copyWith(
        addedRules: [
          for (final r in state.addedRules) r.id == replaced.id ? replaced : r,
        ],
      ),
      store: () => storeOverrideRuleAt(profileId, replaced, at),
      revert: () async {
        if (found != -1) await storeOverrideRuleAt(profileId, own[found], at);
      },
    );
  });

  Future<void> deleteOverrideRules(int profileId, List<int> ruleIds) =>
      queue.run(() async {
        await deleteRules(ruleIds);
        await applyOverride(profileId);
      });

  /// Puts deleted rules back, each at its former place, checked as any
  /// change of the Override ([changeOverride]): the core may refuse them by
  /// now. Returns why they stay deleted, or null.
  Future<String?> restoreOverrideRules(
    int profileId,
    List<({Rule rule, int index})> rules,
  ) => queue.run(() async {
    final ordered = List.of(rules)..sort((a, b) => a.index - b.index);
    final back = await storedOverrideRules(profileId);
    for (final r in ordered) {
      back.insert(r.index.clamp(0, back.length), r.rule);
    }
    final ownIds = {for (final r in back) r.id};
    return changeOverride(
      profileId,
      // The rules of every profile come before the profile's own.
      candidate: (state) => state.copyWith(
        addedRules: [
          for (final r in state.addedRules)
            if (!ownIds.contains(r.id)) r,
          ...back,
        ],
      ),
      store: () async {
        for (final r in ordered) {
          await storeOverrideRuleAt(profileId, r.rule, r.index);
        }
      },
      revert: () => deleteRules([for (final r in ordered) r.rule.id]),
    );
  });

  /// Moves rule [ruleId] to [index] of the profile's Override rules.
  Future<void> placeOverrideRule(int profileId, int ruleId, int index) =>
      queue.run(() async {
        await moveOverrideRule(profileId, ruleId, index);
        await applyOverride(profileId);
      });

  /// Turns a rule of every profile on or off for this one; returns the
  /// reason it was not turned on, or null.
  Future<String?> setGlobalRuleEnabled(
    int profileId,
    Rule rule,
    bool enabled,
  ) async {
    if (!enabled) {
      await queue.run(() async {
        await setRuleDisabled(profileId, rule, true);
        await applyOverride(profileId);
      });
      return null;
    }
    return changeOverride(
      profileId,
      candidate: (state) =>
          state.copyWith(addedRules: [...state.addedRules, rule]),
      store: () => setRuleDisabled(profileId, rule, false),
      revert: () => setRuleDisabled(profileId, rule, true),
    );
  }

  void putProfile(Profile profile);

  Future<List<Package>> installedApps();

  /// True when the phone hides installed apps until a permission is granted.
  Future<bool> appListRestricted();

  /// Geo categories of the phone's database; empty when it has none.
  Future<List<String>> geoCategories();

  Future<bool> urlWarningSeen();

  Future<void> markUrlWarningSeen();

  /// The config the core runs for this profile, overrides included.
  Future<String> compiledYaml(int profileId);

  /// The ingest pipeline: a link, a pasted list or a subscription URL.
  Future<pipeline.Ingested> ingest(String input);

  /// Saves the profile file where the person picks; true when saved.
  Future<bool> exportProfile(int profileId);

  Future<void> deleteProfile(int profileId);

  /// Fetches a rule list the core has loaded again; the error or ''.
  Future<String> updateRuleProvider(ExternalProvider provider);
}

final profileEditRepoProvider = Provider<ProfileEditRepo>(
  AppProfileEditRepo.new,
);

/// [ProfileEditRepo] over the app: the profile's file goes through
/// [ProfileWriteController], the Override through the database.
class AppProfileEditRepo extends ProfileEditRepo {
  final Ref _ref;

  AppProfileEditRepo(this._ref);

  static const _urlWarningKey = 'editorUrlWarningSeen';

  @override
  SerialQueue get queue => _ref.read(profileQueueProvider);

  @override
  Future<String> readYaml(int profileId) =>
      _ref.read(profileWriteControllerProvider).readProfileText(profileId);

  @override
  Future<String?> writeChecked(int profileId, String text) => _ref
      .read(profileWriteControllerProvider)
      .writeProfileText(profileId, text);

  @override
  AppFilterStash? appFilterStash(int profileId) =>
      _ref.read(profilesProvider).getProfile(profileId)?.appFilterStash;

  @override
  void putAppFilterStash(int profileId, AppFilterStash? stash) => _ref
      .read(profilesProvider.notifier)
      .updateProfile(profileId, (p) => p.copyWith(appFilterStash: stash));

  @override
  Future<String?> download(int profileId, {String? url}) => _ref
      .read(profilesControllerProvider)
      .whileUpdating(
        profileId,
        () => _ref
            .read(profileWriteControllerProvider)
            .updateProfileChecked(profileId, url: url),
      );

  @override
  Future<String?> pickTextFile() async {
    final bytes = (await picker.pickFile())?.bytes;
    return bytes == null ? null : utf8.decode(bytes);
  }

  @override
  Future<List<Rule>> storedOverrideRules(int profileId) =>
      database.rulesDao.allProfileAddedRules(profileId).get();

  @override
  Future<void> storeOverrideRuleAt(int profileId, Rule rule, int index) =>
      putProfileRuleAt(database.rulesDao, profileId, rule, index);

  @override
  Future<void> deleteRules(List<int> ruleIds) =>
      database.rulesDao.delRules(ruleIds);

  @override
  Future<void> moveOverrideRule(int profileId, int ruleId, int index) =>
      moveProfileRule(database.rulesDao, profileId, ruleId, index);

  @override
  Future<void> setRuleDisabled(int profileId, Rule rule, bool disabled) =>
      disabled
      ? database.rulesDao.putDisabledLink(profileId, rule.id)
      : database.rulesDao.delDisabledLink(profileId, rule.id);

  @override
  Future<Map<dynamic, dynamic>> buildConfig(
    int profileId, {
    SetupState Function(SetupState current)? change,
    String? yaml,
  }) => _ref
      .read(profileWriteControllerProvider)
      .buildProfileConfig(profileId, change: change, yaml: yaml);

  @override
  Future<String> validateConfig(Map<dynamic, dynamic> config) async => _ref
      .read(coreControllerProvider)
      .validateConfigWithData(await encodeYamlTask(config));

  @override
  Future<String> validateFilter(String filter) =>
      _ref.read(coreControllerProvider).validateFilter(filter);

  @override
  Future<String?> applyOverride(
    int profileId, {
    Future<void> Function()? revert,
  }) => _ref
      .read(profileWriteControllerProvider)
      .applyOverride(profileId, revert: revert);

  @override
  void putProfile(Profile profile) =>
      _ref.read(profilesControllerProvider).putProfile(profile);

  @override
  Future<List<Package>> installedApps() =>
      _ref.read(appControllerProvider).getPackages();

  @override
  Future<bool> appListRestricted() async =>
      await app?.isInstalledAppsPermissionMissing() ?? false;

  @override
  Future<List<String>> geoCategories() => loadGeositeCategories();

  @override
  Future<bool> urlWarningSeen() async {
    final prefs = await Preferences().sharedPreferencesCompleter.future;
    return prefs?.getBool(_urlWarningKey) ?? false;
  }

  @override
  Future<void> markUrlWarningSeen() async {
    final prefs = await Preferences().sharedPreferencesCompleter.future;
    await prefs?.setBool(_urlWarningKey, true);
  }

  @override
  Future<String> compiledYaml(int profileId) async => encodeYamlTask(
    await _ref.read(configBuilderProvider).getProfileWithId(profileId),
  );

  @override
  Future<pipeline.Ingested> ingest(String input) => pipeline.ingest(input);

  @override
  Future<bool> exportProfile(int profileId) async {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile == null) return false;
    final file = await profile.file;
    return picker.saveFileFrom(profile.realLabel, file.path);
  }

  @override
  Future<void> deleteProfile(int profileId) =>
      _ref.read(profilesControllerProvider).deleteProfile(profileId);

  @override
  Future<String> updateRuleProvider(ExternalProvider provider) => _ref
      .read(proxiesControllerProvider)
      .updateProvider(provider, showLoading: true);
}

// The routing of one profile as the editor's routing pages show it. Every
// change goes through the repo's [ProfileEditRepo.edit], which reads the
// file as it is then.
class ProfileRouting extends AsyncNotifier<RoutingModel> {
  final int profileId;

  ProfileRouting(this.profileId);

  // Kept apart from `ref`, so an edit under way when the screen closes still
  // reaches the file.
  late ProfileEditRepo _repo;

  // Shown already, not in the file yet.
  final _pending = <RoutingChange>[];

  @override
  Future<RoutingModel> build() {
    final repo = _repo = ref.watch(profileEditRepoProvider);
    // What another screen writes (a node, a group, the YAML) shows here too.
    final written = repo.written
        .where((id) => id == profileId)
        .listen((_) => unawaited(repo.queue.run(reload)));
    ref.onDispose(written.cancel);
    return repo.readModel(profileId);
  }

  // Applies [change] to the profile as it is now and keeps the result once
  // the core accepts it. Returns the core's refusal, or null; a null change
  // is a no-op.
  Future<String?> apply(RoutingChange change) async =>
      (await edit(change)).error;

  // [apply], telling what it did to the file, for [undo].
  Future<ProfileEdit> edit(RoutingChange change) => _showing(
    change,
    () => _repo.edit(profileId, (yaml) => patchModel(yaml, change)),
  );

  // Takes back what [done] wrote ([ProfileEditRepo.undo]), with [undo] made
  // again on the file when it changed since.
  Future<ProfileEdit> undo(RoutingChange undo, ProfileEdit done) =>
      _showing(undo, () => _repo.undo(profileId, done, redo: undo));

  // The screen shows [change] at once (a swiped or dragged rule must not
  // come back while the core checks it), then what the file holds: it may
  // order the rules differently, and it keeps the old ones when the core
  // refuses the change.
  Future<T> _showing<T>(RoutingChange change, Future<T> Function() write) {
    _pending.add(change);
    if (ref.mounted) {
      if (state.value case final shown?) {
        state = AsyncData(change(shown) ?? shown);
      }
    }
    return _reloading(() async {
      try {
        return await write();
      } finally {
        _pending.remove(change);
      }
    });
  }

  // Switches the tunnel mode; [done] is null when [error] says why not.
  Future<({ModeSwitch? done, String? error})> switchTunnelMode(
    TunnelMode mode,
  ) => _reloading(() => _repo.switchTunnelMode(profileId, mode));

  Future<ProfileEdit> undoTunnelMode(ModeSwitch s) =>
      _reloading(() => _repo.undoTunnelMode(profileId, s));

  // Downloads the subscription again, from [url] when it is a new link.
  Future<String?> updateSubscription({String? url}) =>
      _reloading(() => _repo.updateSubscription(profileId, url: url));

  // Replaces the whole file with one the person picks.
  Future<FileReplacement> replaceFile() async {
    final result = await _repo.replaceFile(profileId);
    await _repo.queue.run(reload);
    return result;
  }

  // Runs [task] in the lane and then shows the file, before the next write.
  Future<T> _reloading<T>(Future<T> Function() task) =>
      _repo.queue.run(() async {
        try {
          return await task();
        } finally {
          await reload();
        }
      });

  // Shows the file as it is now, with the changes still on their way to it.
  Future<void> reload() async {
    final read = await AsyncValue.guard(() => _repo.readModel(profileId));
    if (!ref.mounted) return;
    state = switch (read) {
      AsyncData(:final value) => AsyncData(
        _pending.fold(value, (m, change) => change(m) ?? m),
      ),
      _ => read,
    };
  }
}

final profileRoutingProvider = AsyncNotifierProvider.autoDispose
    .family<ProfileRouting, RoutingModel, int>(ProfileRouting.new);

// The phone's apps that can reach the network, by name, and whether the
// phone hides some of them from Flint.
final installedAppsProvider =
    FutureProvider.autoDispose<({List<Package> apps, bool restricted})>((
      ref,
    ) async {
      final repo = ref.watch(profileEditRepoProvider);
      final apps =
          (await repo.installedApps()).where((p) => p.internet).toList()..sort(
            (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
          );
      return (apps: apps, restricted: await repo.appListRestricted());
    });

final geoCategoriesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(profileEditRepoProvider).geoCategories(),
);
