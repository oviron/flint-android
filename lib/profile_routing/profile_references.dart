import 'package:flint/enum/enum.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:yaml/yaml.dart';

const _builtinPolicies = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'GLOBAL',
  'COMPATIBLE',
};

final _ruleSet = RegExp(r'RULE-SET\s*,\s*([^,()]+)');

/// The lists (`rule-providers`) a rule line names, in any form: plain, in a
/// composite (AND / OR / NOT) or in a sub-rule condition; spacing around
/// commas is trimmed as the core trims it.
Iterable<String> ruleSetsIn(String line) =>
    _ruleSet.allMatches(line).map((m) => m.group(1)!.trim());

/// Names [config] refers to that nothing in it defines, in the order found:
/// rule targets and group members that are neither a builtin policy, a node
/// nor a group; sub-rules, subscriptions (`use`) and lists (`RULE-SET`) that
/// do not exist; a `dialer-proxy` with no such node or group. The core's
/// quick check of a file does not look at these, only a full start does,
/// so a profile that is not running is checked here before it is saved.
List<String> missingReferences(Map<dynamic, dynamic> config) {
  final named = <String>{
    for (final key in const ['proxies', 'proxy-groups'])
      if (config[key] case final List<Object?> list)
        for (final item in list)
          if (item is Map && item['name'] != null) '${item['name']}',
  };
  Set<String> keys(String section) => {
    if (config[section] case final Map<Object?, Object?> map)
      for (final k in map.keys) '$k',
  };
  final subRules = keys('sub-rules');
  final providers = keys('proxy-providers');
  final lists = keys('rule-providers');
  final out = <String>[];
  void need(String name, Set<String> among, {bool builtin = false}) {
    if (name.isEmpty || out.contains(name)) return;
    if (builtin && _builtinPolicies.contains(name)) return;
    if (!among.contains(name)) out.add(name);
  }

  void rule(String line) {
    final parsed = ParsedRule.parseString(line);
    if (parsed.ruleAction == RuleAction.SUB_RULE) {
      need(parsed.subRule ?? '', subRules);
    } else {
      need(parsed.ruleTarget ?? '', named, builtin: true);
    }
    for (final list in ruleSetsIn(line)) {
      need(list, lists);
    }
  }

  if (config['rules'] case final List<Object?> rules) {
    for (final r in rules) {
      rule('$r');
    }
  }
  if (config['sub-rules'] case final Map<Object?, Object?> bodies) {
    for (final body in bodies.values) {
      if (body is! List) continue;
      for (final r in body) {
        rule('$r');
      }
    }
  }
  if (config['proxy-groups'] case final List<Object?> groups) {
    for (final g in groups) {
      if (g is! Map) continue;
      for (final m in g['proxies'] as List? ?? const []) {
        need('$m', named, builtin: true);
      }
      for (final p in g['use'] as List? ?? const []) {
        need('$p', providers);
      }
    }
  }
  if (config['proxies'] case final List<Object?> proxies) {
    for (final p in proxies) {
      if (p is Map && p['dialer-proxy'] != null) {
        need('${p['dialer-proxy']}', named, builtin: true);
      }
    }
  }
  return out;
}

/// The first rule of the profile that names list [id] (in any form, see
/// [ruleSetsIn]), or null when none does.
BlockingUse? listUseIn(String yaml, String id) {
  final Object? doc;
  try {
    doc = loadYaml(yaml);
  } on YamlException {
    return null;
  }
  if (doc is! YamlMap) return null;
  if (doc['rules'] case final YamlList rules) {
    for (var i = 0; i < rules.length; i++) {
      if (ruleSetsIn('${rules[i]}').contains(id)) return RuleUse(i + 1);
    }
  }
  if (doc['sub-rules'] case final YamlMap bodies) {
    for (final e in bodies.entries) {
      if (e.value case final YamlList body) {
        if (body.any((r) => ruleSetsIn('$r').contains(id))) {
          return ScenarioUse('${e.key}');
        }
      }
    }
  }
  return null;
}
