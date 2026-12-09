import 'package:yaml/yaml.dart';

import 'rule_codec.dart';

const _builtinTargets = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'PASS-RULE',
  'GLOBAL',
  'COMPATIBLE',
};

bool isBuiltinTarget(String target) => _builtinTargets.contains(target);

// Names a rule target may legitimately reference in [yaml]: every proxy-group
// name plus every proxy name. Empty when the document fails to parse.
Set<String> configTargets(String yaml) {
  final Object? doc;
  try {
    doc = loadYaml(yaml);
  } on YamlException {
    return const {};
  }
  if (doc is! YamlMap) return const {};
  final names = <String>{};
  for (final key in const ['proxy-groups', 'proxies']) {
    final list = doc[key];
    if (list is! YamlList) continue;
    for (final item in list) {
      if (item is YamlMap && item['name'] != null) {
        names.add(item['name'].toString());
      }
    }
  }
  final subRules = doc['sub-rules'];
  if (subRules is YamlMap) {
    for (final key in subRules.keys) {
      names.add(key.toString());
    }
  }
  return names;
}

// Targets of typed and logical rules that resolve to neither a builtin policy
// nor a name in [valid], i.e. dangling after a subscription renamed/removed a
// group. De-duplicated, order-preserving. Passthrough rules are skipped.
List<String> danglingTargets(List<RoutingRule> rules, Set<String> valid) {
  final out = <String>[];
  void check(String target) {
    if (target.isEmpty) return;
    if (isBuiltinTarget(target) || valid.contains(target)) return;
    if (!out.contains(target)) out.add(target);
  }

  for (final r in rules) {
    switch (r) {
      case TypedRule():
        check(r.target);
      case LogicalRule():
        check(r.target);
      case AppToSubRuleRoute():
        check(r.subRuleName);
      case SubRuleRoute():
        check(r.subRuleName);
      case PassthroughRule():
        break;
    }
  }
  return out;
}

// Names a built config refers to that nothing in it defines: rule targets
// and group members that are neither a builtin policy, a proxy, a group nor
// a sub-rule. The core only finds these on a full apply, so a script
// renaming a group is caught here first.
List<String> unresolvedReferences(Map<String, dynamic> config) {
  final names = <String>{};
  for (final key in const ['proxy-groups', 'proxies']) {
    final list = config[key];
    if (list is! List) continue;
    for (final item in list) {
      if (item is Map && item['name'] is String) names.add(item['name']);
    }
  }
  final subRules = config['sub-rules'];
  if (subRules is Map) names.addAll(subRules.keys.map((k) => '$k'));
  final rules = config['rules'];
  final out = danglingTargets(
    parseRoutingRules([
      if (rules is List)
        for (final r in rules) '$r',
    ]),
    names,
  );
  final groups = config['proxy-groups'];
  if (groups is List) {
    for (final group in groups) {
      final members = group is Map ? group['proxies'] : null;
      if (members is! List) continue;
      for (final m in members) {
        final name = '$m';
        if (_builtinTargets.contains(name) || names.contains(name)) continue;
        if (!out.contains(name)) out.add(name);
      }
    }
  }
  // A RULE-SET rule names a rule provider; the core's parse does not check
  // that it exists, the full apply does.
  final providers = config['rule-providers'];
  final providerNames = {
    if (providers is Map) ...providers.keys.map((k) => '$k'),
  };
  for (final line in [
    if (rules is List) ...rules,
    if (subRules is Map)
      for (final list in subRules.values)
        if (list is List) ...list,
  ]) {
    final parts = '$line'.split(',');
    if (parts.length < 2 || parts.first.trim() != 'RULE-SET') continue;
    final name = parts[1].trim();
    if (!providerNames.contains(name) && !out.contains(name)) out.add(name);
  }
  return out;
}
