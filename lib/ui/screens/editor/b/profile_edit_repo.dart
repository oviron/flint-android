import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why a change was not written, from the profile as it is at write time
/// (a name taken meanwhile, the last node): thrown by an edit's change.
class EditRefused implements Exception {
  final String message;

  const EditRefused(this.message);
}

/// What an [ProfileEditRepo.edit] did: [error] when nothing was written,
/// otherwise the file [before] and [after] it.
class ProfileEdit {
  final String? error;

  /// The core refused [error]; otherwise the change itself did.
  final bool byCore;
  final String before;
  final String after;

  const ProfileEdit({
    this.error,
    this.byCore = false,
    required this.before,
    required this.after,
  });

  bool get written => error == null && before != after;
}

/// Reads and writes one profile for the editor screens. An edit reads the
/// file, changes it and writes it as one step, one at a time per repo, so a
/// change is always made to the profile as it is then. Every write is
/// checked by the core and applied on the active profile; a refusal comes
/// back as the reason and the file stays as it was.
abstract class ProfileEditRepo {
  /// The lane the profile's writes run in: the app's one lane for every
  /// profile write and apply.
  @protected
  SerialQueue get queue;

  Future<String> readYaml(int profileId);

  Future<RoutingModel> readModel(int profileId) async =>
      RoutingModel.fromYaml(await readYaml(profileId));

  /// Writes [text] through the core's checks; the reason it was not
  /// written, or null.
  @protected
  Future<String?> writeChecked(int profileId, String text);

  /// Reads the file, passes it to [change] and writes what comes back
  /// (null or the same text: nothing to write). [change] may throw
  /// [EditRefused].
  Future<ProfileEdit> edit(
    int profileId,
    String? Function(String yaml) change,
  ) => queue.run(() async {
    final before = await readYaml(profileId);
    final String? next;
    try {
      next = change(before);
    } on EditRefused catch (e) {
      return ProfileEdit(error: e.message, before: before, after: before);
    } on ProfileRulesWriteException catch (e) {
      return ProfileEdit(error: e.message, before: before, after: before);
    }
    if (next == null || next == before) {
      return ProfileEdit(before: before, after: before);
    }
    final error = await writeChecked(profileId, next);
    return ProfileEdit(
      error: error,
      byCore: error != null,
      before: before,
      after: error == null ? next : before,
    );
  });

  /// Puts [previous] back if the file is still [expected]; false when it
  /// changed since, the reason when the core refused, null when restored.
  Future<({bool changed, String? error})> restore(
    int profileId, {
    required String expected,
    required String previous,
  }) => queue.run(() async {
    if (await readYaml(profileId) != expected) {
      return (changed: true, error: null);
    }
    return (changed: false, error: await writeChecked(profileId, previous));
  });

  /// The config the core runs for this profile, overrides included.
  Future<String> compiledYaml(int profileId);

  /// The ingest pipeline: a link, a pasted list or a subscription URL.
  Future<Ingested> ingest(String input);

  /// Saves the profile file where the person picks; true when saved.
  Future<bool> exportProfile(int profileId);

  Future<void> deleteProfile(int profileId);

  /// Text of a file the person picks, or null.
  Future<String?> pickTextFile();

  /// Fetches a rule list the core has loaded again; the error or ''.
  Future<String> updateRuleProvider(ExternalProvider provider);

  /// Saves an override rule of the profile after the core accepted the
  /// config it gives, then applies it; a new rule goes first, an edited
  /// one keeps its place. Returns the reason it was not kept (the previous
  /// rules then run again), or null.
  Future<String?> saveOverrideRule(int profileId, Rule rule);

  Future<void> deleteOverrideRules(int profileId, List<int> ruleIds);

  /// The profile's own override rules, as stored.
  Future<List<Rule>> storedOverrideRules(int profileId);

  /// Puts deleted rules back, each at its former place.
  Future<void> restoreOverrideRules(
    int profileId,
    List<({Rule rule, int index})> rules,
  );

  /// Moves rule [ruleId] to [index] of the profile's override rules.
  Future<void> placeOverrideRule(int profileId, int ruleId, int index);

  /// Turns a rule of every profile on or off for this one; returns the
  /// reason it was not turned on, or null.
  Future<String?> setGlobalRuleEnabled(int profileId, Rule rule, bool enabled);

  /// Changes how the profile is overridden (the mode, the script, a rule):
  /// the config [candidate] gives is checked first, then [store] keeps it
  /// and it is applied; if the core cannot start it, [revert] puts the
  /// previous setting back and that runs again. Returns the reason, or null.
  Future<String?> changeOverride(
    int profileId, {
    required SetupState Function(SetupState current) candidate,
    required Future<void> Function() store,
    required Future<void> Function() revert,
  }) => queue.run(() async {
    final refusal = await configRefusal(
      build: () => buildConfig(profileId, candidate),
      describe: (problem) => profileProblemText(appLocalizations, problem),
      validate: validateConfig,
    );
    if (refusal.isNotEmpty) return refusal;
    await store();
    return applyOverride(profileId, revert);
  });

  /// The config the profile gives with [change] made to its setup, rules
  /// and script applied.
  @protected
  Future<Map<dynamic, dynamic>> buildConfig(
    int profileId,
    SetupState Function(SetupState current) change,
  );

  /// The core's check of a built config; '' when it passes.
  @protected
  Future<String> validateConfig(Map<dynamic, dynamic> config);

  /// Runs a stored override if the profile is the running one, or calls
  /// [revert] and returns why not.
  @protected
  Future<String?> applyOverride(int profileId, Future<void> Function() revert);
}

/// [ProfileEditRepo.edit] over the routing model of the profile, written
/// as a patch of only what [change] touched ([patchProfile]): rules, tunnel
/// apps and everything else stay byte for byte. [renamed] names the node or
/// group the change renamed, so the rule lines that name it follow. [check]
/// sees the file first and may throw [EditRefused].
Future<ProfileEdit> editModel(
  ProfileEditRepo repo,
  int profileId,
  RoutingModel? Function(RoutingModel model) change, {
  void Function(String yaml)? check,
  Map<String, String> renamed = const {},
}) => repo.edit(profileId, (yaml) {
  check?.call(yaml);
  final model = RoutingModel.fromYaml(yaml);
  final next = change(model);
  if (next == null) return null;
  return patchProfile(
    yaml,
    before: model.sectionsToYaml(yaml),
    after: next.sectionsToYaml(yaml),
    renamed: renamed,
  );
});

final profileEditRepoProvider = Provider<ProfileEditRepo>(
  AppProfileEditRepo.new,
);

class AppProfileEditRepo extends ProfileEditRepo {
  final Ref _ref;

  AppProfileEditRepo(this._ref);

  @override
  SerialQueue get queue => _ref.read(profileQueueProvider);

  @override
  Future<String> readYaml(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return await file.exists() ? file.readAsString() : '';
  }

  @override
  Future<String?> writeChecked(int profileId, String text) =>
      appController.replaceProfileYaml(profileId, text);

  @override
  Future<String> compiledYaml(int profileId) async =>
      encodeYamlTask(await appController.getProfileWithId(profileId));

  @override
  Future<Ingested> ingest(String input) => _ingestPipeline(input);

  @override
  Future<bool> exportProfile(int profileId) async {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile == null) return false;
    final file = await profile.file;
    final saved = await picker.saveFile(
      profile.realLabel,
      await file.readAsBytes(),
    );
    return saved != null;
  }

  @override
  Future<void> deleteProfile(int profileId) =>
      appController.deleteProfile(profileId);

  @override
  Future<String?> pickTextFile() async {
    final file = await picker.pickerFile();
    final bytes = file?.bytes;
    if (bytes == null) return null;
    return utf8.decode(bytes, allowMalformed: true);
  }

  @override
  Future<String> updateRuleProvider(ExternalProvider provider) =>
      appController.updateProvider(provider, showLoading: true);

  @override
  Future<Map<dynamic, dynamic>> buildConfig(
    int profileId,
    SetupState Function(SetupState current) change,
  ) async {
    final config = await appController.getProfile(
      setupState: change(await _ref.read(setupStateProvider(profileId).future)),
      patchConfig: _ref.read(patchClashConfigProvider),
    );
    // Groups of a subscription split by remarks count, as in the editor.
    await appController.withRemarkGroups(profileId, config);
    return config;
  }

  @override
  Future<String> validateConfig(Map<dynamic, dynamic> config) async =>
      coreController.validateConfigWithData(await encodeYamlTask(config));

  // If the core cannot start it, the previous state is applied again,
  // without stopping the VPN.
  @override
  Future<String?> applyOverride(
    int profileId,
    Future<void> Function() revert,
  ) async {
    await _settled(profileId);
    if (profileId != _ref.read(currentProfileIdProvider)) return null;
    final runs = await applyOrRevert(
      apply: () =>
          appController.applyProfile(force: true, stopOnFailure: false),
      revert: () async {
        await revert();
        await _settled(profileId);
      },
      applyAgain: () => appController.applyProfile(force: true),
    );
    return runs ? null : appLocalizations.edBApplyRefused;
  }

  @override
  // The rules to go back to are read in the same turn of the lane.
  Future<String?> saveOverrideRule(int profileId, Rule rule) =>
      queue.run(() => _saveOverrideRule(profileId, rule));

  Future<String?> _saveOverrideRule(int profileId, Rule rule) async {
    final dao = database.rulesDao;
    final before = await dao.allProfileAddedRules(profileId).get();
    final at = before.indexWhere((r) => r.id == rule.id);
    return changeOverride(
      profileId,
      candidate: (state) {
        final rules = state.addedRules;
        final at = rules.indexWhere((r) => r.id == rule.id);
        return state.copyWith(
          addedRules: at == -1
              ? [rule, ...rules]
              : (List.of(rules)..[at] = rule),
        );
      },
      store: () => putProfileRuleAt(dao, profileId, rule, at == -1 ? 0 : at),
      revert: () async {
        if (at == -1) {
          await dao.delRules([rule.id]);
        } else {
          await putProfileRuleAt(dao, profileId, before[at], at);
        }
      },
    );
  }

  @override
  Future<List<Rule>> storedOverrideRules(int profileId) =>
      database.rulesDao.allProfileAddedRules(profileId).get();

  @override
  Future<void> deleteOverrideRules(int profileId, List<int> ruleIds) =>
      queue.run(() async {
        await database.rulesDao.delRules(ruleIds);
        await _applyOverride(profileId);
      });

  @override
  Future<void> restoreOverrideRules(
    int profileId,
    List<({Rule rule, int index})> rules,
  ) => queue.run(() async {
    final ordered = List.of(rules)..sort((a, b) => a.index - b.index);
    for (final r in ordered) {
      await putProfileRuleAt(database.rulesDao, profileId, r.rule, r.index);
    }
    await _applyOverride(profileId);
  });

  @override
  Future<void> placeOverrideRule(int profileId, int ruleId, int index) =>
      queue.run(() async {
        await moveProfileRule(database.rulesDao, profileId, ruleId, index);
        await _applyOverride(profileId);
      });

  @override
  Future<String?> setGlobalRuleEnabled(
    int profileId,
    Rule rule,
    bool enabled,
  ) async {
    final dao = database.rulesDao;
    if (!enabled) {
      await queue.run(() async {
        await dao.putDisabledLink(profileId, rule.id);
        await _applyOverride(profileId);
      });
      return null;
    }
    return changeOverride(
      profileId,
      candidate: (state) =>
          state.copyWith(addedRules: [...state.addedRules, rule]),
      store: () => dao.delDisabledLink(profileId, rule.id),
      revert: () => dao.putDisabledLink(profileId, rule.id),
    );
  }

  Future<void> _applyOverride(int profileId) async {
    await _settled(profileId);
    if (profileId != _ref.read(currentProfileIdProvider)) return;
    await appController.applyProfile(force: true);
  }

  // The setup state reads the rules from their own stream: refresh it and
  // wait for it, so the apply sees what was just stored.
  Future<void> _settled(int profileId) async {
    _ref.invalidate(addedRuleStreamProvider(profileId));
    await _ref.read(setupStateProvider(profileId).future);
  }
}

Future<Ingested> _ingestPipeline(String input) => ingest(input);
