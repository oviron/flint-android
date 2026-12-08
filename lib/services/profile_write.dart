import 'dart:io';

import 'package:flint/common/file.dart';
import 'package:flint/common/provider_cache.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

// Changes a profile's file with [write]. Returns why it was refused, or null;
// a refused file is put back as it was.
//
// [write] checks and writes the new text, and returns or throws its refusal.
// Then [checkBuilt] names what is wrong with the config the app builds from
// the file (with the override). It leaves the core alone, so a refusal does
// not disturb the connection; what was already wrong before is let through,
// or a broken profile could not be mended bit by bit.
//
// When the profile is [active] by then, the running core has its say in
// [apply]. After its refusal the profile's servers come back from [cache]
// too, and [restore] applies what was put back.
Future<String?> writeProfileFile({
  required File file,
  required ProviderCacheHold? cache,
  required Future<String?> Function() write,
  required bool Function() active,
  required Future<List<String>> Function() checkBuilt,
  required Future<String?> Function() apply,
  required Future<void> Function() restore,
  required void Function() onWritten,
  required void Function() onPutBack,
}) async {
  final before = await file.exists() ? await file.readAsBytes() : null;

  Future<void> putBack() async {
    if (before == null) {
      await file.safeDelete();
    } else {
      await file.safeWriteAsBytes(before);
    }
  }

  Future<String?> refusalOf(Future<String?> Function() step) async {
    try {
      return await step();
    } catch (e) {
      return '$e';
    }
  }

  Future<List<String>> problems() async {
    try {
      return await checkBuilt();
    } catch (e) {
      return ['$e'];
    }
  }

  try {
    final refused = await refusalOf(write);
    if (refused != null) {
      await putBack();
      return refused;
    }
    final wrong = await problems();
    if (wrong.isNotEmpty) {
      final written = await file.readAsBytes();
      await putBack();
      final old = before == null ? const <String>[] : await problems();
      for (final problem in wrong) {
        if (!old.contains(problem)) return problem;
      }
      await file.safeWriteAsBytes(written);
    }
    onWritten();
    if (!active()) return null;
    final refusal = await refusalOf(apply);
    if (refusal == null) return null;
    await putBack();
    await cache?.restore();
    onPutBack();
    await restore();
    return refusal;
  } finally {
    cache?.release();
  }
}

// What the rules of [config] refer to and it does not define, as the core
// would report it. The core itself looks only once it has let go of the
// config it runs.
//
// A subscription split by its remarks brings groups of its own when it is
// converted: with one in the profile ([splits]) what seems missing is looked
// for again after [convert], which works on copies of the cached files: the
// config may yet be refused.
Future<List<String>> missingInConfig(
  Map<String, dynamic> config, {
  required Future<String> Function(Map<String, dynamic>) encode,
  required bool splits,
  required Future<void> Function(Map<String, dynamic>) convert,
}) async {
  final missing = _missingIn(await encode(config));
  if (missing.isEmpty || !splits) return missing;
  await withScratchProviders(config, () => convert(config));
  return _missingIn(await encode(config));
}

List<String> _missingIn(String config) {
  final doc = ProfileRulesDocument(config);
  final rules = [
    ...doc.rules,
    for (final rules in doc.subRules.values) ...rules,
  ];
  final lists = doc.ruleProviders.keys.toSet();
  return [
    for (final target in danglingTargets(rules, configTargets(config)))
      'proxy [$target] not found',
    for (final list in {...rules.expand(_listsOf)}.difference(lists))
      'rule set [$list] not found',
  ];
}

Iterable<String> _listsOf(RoutingRule r) => switch (r) {
  TypedRule(action: RuleAction.RULE_SET, :final value) => [value],
  SubRuleRoute(action: RuleAction.RULE_SET, :final params) => [
    params.split(',').first,
  ],
  LogicalRule(:final clauses) => [
    for (final c in clauses)
      if (c.action == RuleAction.RULE_SET) c.params.split(',').first,
  ],
  _ => const [],
};

// Has the core run a profile with [setup] and returns why it does not, or
// null. Whether it ran before makes no difference.
Future<String?> runOnCore(
  int profileId, {
  required Future<void> Function() setup,
  required int? Function() currentId,
  required Future<int?> Function() appliedId,
  required String geoRefusal,
}) async {
  try {
    await setup();
  } catch (e) {
    return '$e';
  }
  // Another profile was picked meanwhile; that one is not this edit's.
  if (currentId() != profileId) return null;
  // Setup passes over a geo database error, with the core on its defaults.
  return await appliedId() == profileId ? null : geoRefusal;
}
