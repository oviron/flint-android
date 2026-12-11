import 'package:collection/collection.dart';
import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flutter/foundation.dart';

/// The changes to how a profile is overridden: its mode, its script, its
/// own rules and which rules of every profile it turns off. These are kept
/// in the database, not the profile's file, and each runs in [queue], the
/// lane of the profile's file edits. One that adds or brings back a rule,
/// or changes the mode or the script, goes through [changeOverride]: the
/// config it gives is checked by the core first, and one the running core
/// does not start with is put back. Taking rules out, moving them and
/// turning one off are applied as they are.
///
/// The members without a body stand for the world outside: the database,
/// the config the profile builds and the core.
mixin ProfileOverrideEdits {
  /// The lane the changes run in.
  SerialQueue get queue;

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
}
