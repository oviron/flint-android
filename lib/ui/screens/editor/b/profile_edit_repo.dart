import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/database.dart';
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
  final _queue = SerialQueue();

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
  ) => _queue.run(() async {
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
  }) => _queue.run(() async {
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
  /// config it gives; the core's refusal, or null. Keeps the rule's place.
  Future<String?> saveOverrideRule(int profileId, Rule rule);

  Future<void> deleteOverrideRules(int profileId, List<int> ruleIds);

  /// Puts deleted rules back, each at its former place.
  Future<void> restoreOverrideRules(
    int profileId,
    List<({Rule rule, int index})> rules,
  );

  /// Moves rule [ruleId] to [index] of the profile's override rules.
  Future<void> placeOverrideRule(int profileId, int ruleId, int index);

  Future<void> setGlobalRuleEnabled(int profileId, int ruleId, bool enabled);

  /// Applies an override change (mode, script, rules) to the running core,
  /// once the change is stored.
  Future<void> applyOverride(int profileId);
}

/// [ProfileEditRepo.edit] over the routing model of the profile.
Future<ProfileEdit> editModel(
  ProfileEditRepo repo,
  int profileId,
  RoutingModel? Function(RoutingModel model) change,
) => repo.edit(
  profileId,
  (yaml) => change(RoutingModel.fromYaml(yaml))?.toYaml(yaml),
);

final profileEditRepoProvider = Provider<ProfileEditRepo>(
  AppProfileEditRepo.new,
);

class AppProfileEditRepo extends ProfileEditRepo {
  final Ref _ref;

  AppProfileEditRepo(this._ref);

  @override
  Future<String> readYaml(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return await file.exists() ? file.readAsString() : '';
  }

  @override
  Future<String?> writeChecked(int profileId, String text) =>
      appController.writeProfileYaml(profileId, text);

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

  Future<List<Rule>> _profileRules(int profileId) =>
      database.rulesDao.allProfileAddedRules(profileId).get();

  @override
  Future<String?> saveOverrideRule(int profileId, Rule rule) async {
    try {
      final state = await _ref.read(setupStateProvider(profileId).future);
      final rules = state.addedRules;
      final at = rules.indexWhere((r) => r.id == rule.id);
      final candidate = at == -1
          ? [rule, ...rules]
          : (List.of(rules)..[at] = rule);
      final config = await appController.getProfile(
        setupState: state.copyWith(addedRules: candidate),
        patchConfig: _ref.read(patchClashConfigProvider),
      );
      final error = await coreController.validateConfigWithData(
        await encodeYamlTask(config),
      );
      if (error.isNotEmpty) return error;
    } catch (e) {
      return '$e';
    }
    await database.rulesDao.putProfileAddedRule(profileId, rule);
    // Writing the rule clears its place; an edited rule keeps it.
    final order = rule.order;
    if (order != null) {
      await database.rulesDao.orderProfileAddedRule(
        profileId,
        ruleId: rule.id,
        order: order,
      );
    }
    await applyOverride(profileId);
    return null;
  }

  @override
  Future<void> deleteOverrideRules(int profileId, List<int> ruleIds) async {
    await database.rulesDao.delRules(ruleIds);
    await applyOverride(profileId);
  }

  @override
  Future<void> restoreOverrideRules(
    int profileId,
    List<({Rule rule, int index})> rules,
  ) async {
    final ordered = List.of(rules)..sort((a, b) => a.index - b.index);
    for (final r in ordered) {
      await database.rulesDao.putProfileAddedRule(profileId, r.rule);
      await _place(profileId, r.rule.id, r.index);
    }
    await applyOverride(profileId);
  }

  @override
  Future<void> placeOverrideRule(int profileId, int ruleId, int index) async {
    await _place(profileId, ruleId, index);
    await applyOverride(profileId);
  }

  Future<void> _place(int profileId, int ruleId, int index) async {
    final rules = await _profileRules(profileId);
    final from = rules.indexWhere((r) => r.id == ruleId);
    if (from == -1) return;
    final to = index.clamp(0, rules.length - 1);
    if (from == to) return;
    final order = orderKeyFor(rules, from, to);
    if (order == null) return;
    await database.rulesDao.orderProfileAddedRule(
      profileId,
      ruleId: ruleId,
      order: order,
    );
  }

  @override
  Future<void> setGlobalRuleEnabled(
    int profileId,
    int ruleId,
    bool enabled,
  ) async {
    if (enabled) {
      await database.rulesDao.delDisabledLink(profileId, ruleId);
    } else {
      await database.rulesDao.putDisabledLink(profileId, ruleId);
    }
    await applyOverride(profileId);
  }

  @override
  Future<void> applyOverride(int profileId) async {
    // The setup state reads the rules from their own stream: refresh it so
    // the apply sees what was just stored.
    _ref.invalidate(addedRuleStreamProvider(profileId));
    await appController.applyProfile();
  }
}

Future<Ingested> _ingestPipeline(String input) => ingest(input);
