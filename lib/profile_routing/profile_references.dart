import 'package:flint/enum/enum.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:yaml/yaml.dart';

const _builtinPolicies = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'PASS-RULE',
  'GLOBAL',
  'COMPATIBLE',
};

final _ruleSet = RegExp(r'RULE-SET\s*,\s*([^,()]+)');

/// The lists (`rule-providers`) a rule line names, in any form: plain, in a
/// composite (AND / OR / NOT) or in a sub-rule condition; spacing around
/// commas is trimmed as the core trims it.
Iterable<String> ruleSetsIn(String line) =>
    _ruleSet.allMatches(line).map((m) => m.group(1)!.trim());

const _snifferDomains = ['force-domain', 'skip-domain'];
const _snifferAddresses = ['skip-src-address', 'skip-dst-address'];

Iterable<String> _settingRefs(Object? entry) sync* {
  const prefix = 'rule-set:';
  final text = '$entry';
  final at = text.toLowerCase().indexOf(prefix);
  if (at == -1) return;
  for (final name in text.substring(at + prefix.length).split(',')) {
    if (name.trim().isNotEmpty) yield name.trim();
  }
}

Set<String> _snifferSets(Map<dynamic, dynamic> config, List<String> keys) => {
  if (config['sniffer'] case final Map<Object?, Object?> sniffer)
    for (final key in keys)
      if (sniffer[key] case final List<Object?> list)
        for (final e in list) ..._settingRefs(e),
};

/// The lists DNS and the sniffer name, by section: `rule-set:<name>` in
/// `nameserver-policy` and `proxy-server-nameserver-policy` keys (a key can
/// list several), in `fake-ip-filter` (there also as `RULE-SET` rules), and
/// in the sniffer's domain and address lists.
Map<String, Set<String>> settingRuleSets(Map<dynamic, dynamic> config) {
  final dns = config['dns'];
  return {
    'dns': {
      if (dns is Map) ...[
        for (final key in const [
          'nameserver-policy',
          'proxy-server-nameserver-policy',
        ])
          if (dns[key] case final Map<Object?, Object?> policy)
            for (final k in policy.keys) ..._settingRefs(k),
        if (dns['fake-ip-filter'] case final List<Object?> filter)
          for (final e in filter) ...[..._settingRefs(e), ...ruleSetsIn('$e')],
      ],
    },
    'sniffer': _snifferSets(config, [..._snifferDomains, ..._snifferAddresses]),
  };
}

/// Why a rule line would not load in the core, or null: a rule needs its
/// target (and a payload, except MATCH), read as the core reads it.
String? ruleFormatError(String line) {
  final items = splitRuleLine(line).fields;
  if (items.length < 2) return line;
  final type = items.first.toUpperCase();
  if (type == 'MATCH') {
    return items.length > 1 && items[1].isNotEmpty ? null : line;
  }
  if (items.length < 3) return line;
  const lastIsTarget = {
    'NOT',
    'OR',
    'AND',
    'SUB-RULE',
    'DOMAIN-REGEX',
    'PROCESS-NAME-REGEX',
    'PROCESS-PATH-REGEX',
  };
  final target = lastIsTarget.contains(type) ? items.last : items[2];
  return target.isEmpty || items[1].isEmpty ? line : null;
}

/// The rule lines of [config] the core would not load, in order.
List<String> badRules(Map<dynamic, dynamic> config) => [
  for (final r in config['rules'] as List<Object?>? ?? const [])
    ?ruleFormatError('$r'),
  if (config['sub-rules'] case final Map<Object?, Object?> bodies)
    for (final body in bodies.values)
      if (body is List)
        for (final r in body) ?ruleFormatError('$r'),
];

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
  for (final names in settingRuleSets(config).values) {
    for (final list in names) {
      need(list, lists);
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

/// The first circle of names in [config], ending with the name it starts
/// with, or null: groups that contain each other, at any depth, or nodes
/// that dial through each other. The core refuses both on a start.

/// Every link of [config] that closes a circle of names, each as
/// `[from, to, …, from]`: groups that contain each other, then nodes that
/// dial through each other. A link is in a circle when both ends reach each
/// other, so circles that share a group are all seen, and the same link
/// reads the same before and after an edit, whatever else changed.
List<List<String>> allCycles(Map<dynamic, dynamic> config) {
  Iterable<Map<dynamic, dynamic>> entries(String section) =>
      (config[section] as List<Object?>? ?? const []).whereType();
  return [
    ..._linksInCircles({
      for (final g in entries('proxy-groups'))
        '${g['name']}': [for (final m in g['proxies'] as List? ?? []) '$m'],
    }),
    ..._linksInCircles({
      for (final p in entries('proxies'))
        if (p['dialer-proxy'] != null) '${p['name']}': ['${p['dialer-proxy']}'],
    }),
  ];
}

// The links whose ends are in one strongly connected part (Tarjan), a link
// to itself included, in the order of [links].
List<List<String>> _linksInCircles(Map<String, List<String>> links) {
  final index = <String, int>{};
  final low = <String, int>{};
  final part = <String, int>{};
  final stack = <String>[];
  final onStack = <String>{};
  var next = 0;
  var parts = 0;
  void connect(String v) {
    index[v] = low[v] = next++;
    stack.add(v);
    onStack.add(v);
    for (final w in links[v] ?? const <String>[]) {
      if (!index.containsKey(w)) {
        connect(w);
        low[v] = low[v]! < low[w]! ? low[v]! : low[w]!;
      } else if (onStack.contains(w)) {
        low[v] = low[v]! < index[w]! ? low[v]! : index[w]!;
      }
    }
    if (low[v] == index[v]) {
      String w;
      do {
        w = stack.removeLast();
        onStack.remove(w);
        part[w] = parts;
      } while (w != v);
      parts++;
    }
  }

  for (final v in links.keys) {
    if (!index.containsKey(v)) connect(v);
  }
  return [
    for (final MapEntry(key: from, value: tos) in links.entries)
      for (final to in {...tos})
        if (part[from] != null && part[from] == part[to])
          // Read the same whatever else closes the circle, so a save that
          // mends one of two circles through it is not taken for a new one.
          from == to ? [from, from] : [from, to, '…', from],
  ];
}

/// The first rule of the profile that names list [id] (in any form, see
/// [ruleSetsIn]), else the DNS or sniffer setting that does, or null.
BlockingUse? listUseIn(String yaml, String id) {
  final Object? doc;
  try {
    doc = loadYaml(yaml);
  } on YamlException {
    return null;
  }
  if (doc is! YamlMap) return null;
  if (doc['rules'] case final YamlList rules) {
    final parsed = parseRoutingRules([for (final r in rules) '$r']);
    for (var i = 0; i < rules.length; i++) {
      if (ruleSetsIn('${rules[i]}').contains(id)) return RuleUse.at(parsed, i);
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
  for (final e in settingRuleSets(doc).entries) {
    if (e.value.contains(id)) return SectionUse(e.key);
  }
  return null;
}

/// The section (`dns` or `sniffer`) whose use of list [id] does not take a
/// list of [behavior], or null: the core refuses an IP list where domains
/// are expected and a domain list where addresses are; a mixed one fits both.
String? listKindBlocker(
  Map<dynamic, dynamic> config,
  String id,
  String? behavior,
) {
  switch (behavior) {
    case 'ipcidr':
      if (settingRuleSets(config)['dns']!.contains(id)) return 'dns';
      if (_snifferSets(config, _snifferDomains).contains(id)) return 'sniffer';
    case 'domain':
      if (_snifferSets(config, _snifferAddresses).contains(id)) {
        return 'sniffer';
      }
  }
  return null;
}
