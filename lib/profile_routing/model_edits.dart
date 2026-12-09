import 'package:collection/collection.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

/// The health-check URL a new subscription group starts with.
const defaultGroupTestUrl = 'http://www.gstatic.com/generate_204';

/// Appends -2, -3, ... until the name is free. Server, group and list names
/// key maps on write, so a collision would silently drop an entry.
String uniqueName(String base, Set<String> taken) {
  var unique = base;
  var n = 2;
  while (taken.contains(unique)) {
    unique = '$base-${n++}';
  }
  return unique;
}

/// Every server and group name in [m]: they share one namespace.
Set<String> takenNames(RoutingModel m, {String? except}) => {
  for (final s in m.servers)
    if (s.name != except) s.name,
  for (final g in m.groups)
    if (g.name != except) g.name,
};

/// Adds imported proxies as nodes with unique names, in order.
RoutingModel addNodes(RoutingModel m, List<Map<String, dynamic>> proxies) {
  final taken = takenNames(m);
  final added = <ServerSource>[];
  for (final p in proxies) {
    var base = (p['name'] as String?)?.trim() ?? '';
    if (base.isEmpty) base = 'node';
    final name = uniqueName(base, taken);
    taken.add(name);
    added.add(ServerSource.node(name: name, proxy: {...p, 'name': name}));
  }
  return m.copyWith(servers: [...m.servers, ...added]);
}

/// Adds a subscription as a provider with an auto group over it, so it is
/// usable as an exit at once. The provider key and its `<name>-auto` group
/// must both be free.
({RoutingModel model, String name}) addSubscription(
  RoutingModel m, {
  required String name,
  required String url,
  Map<String, dynamic>? marker,
}) {
  final taken = takenNames(m);
  var key = name;
  var n = 2;
  while (taken.contains(key) || taken.contains('$key-auto')) {
    key = '$name-${n++}';
  }
  final group = SmartGroup(
    name: '$key-auto',
    behavior: GroupBehavior.autoFastest,
    use: [key],
    interval: 300,
    extra: const {'url': defaultGroupTestUrl},
  );
  return (
    model: m.copyWith(
      servers: [
        ...m.servers,
        ServerSource.subscription(name: key, url: url, xray: marker),
      ],
      groups: [...m.groups.where((g) => g.name != group.name), group],
      exitGroup: m.groups.any((g) => g.name == m.exitGroup)
          ? m.exitGroup
          : group.name,
    ),
    name: key,
  );
}

/// The materialize marker for a subscription body: `by-remark` for grouped
/// xray (split into per-remark groups), `flat` for any other body the core
/// cannot serve as a provider, none for a clash body.
Map<String, dynamic>? subscriptionMarker(Normalized n) {
  if (n.groups != null) return const {'groups': 'by-remark'};
  if (n.proxies.isNotEmpty) return const {'groups': 'flat'};
  return null;
}

/// Saves [group] in place of the group named [original] (or appends it when
/// new), renaming references when the name changed.
RoutingModel saveGroup(RoutingModel m, ServerGroup group, {String? original}) {
  var next = m;
  final from = original;
  if (from != null && from != group.name) {
    next = next.renameGroup(from, group.name);
  }
  final at = next.groups.indexWhere((g) => g.name == group.name);
  if (at == -1) {
    return next.copyWith(
      groups: [...next.groups, group],
      exitGroup: next.groups.any((g) => g.name == next.exitGroup)
          ? next.exitGroup
          : group.name,
    );
  }
  return next.copyWith(groups: List.of(next.groups)..[at] = group);
}

/// The groups that contain group [name], directly or through other groups:
/// made a member of it, any of them would close a circle.
Set<String> groupsContaining(RoutingModel m, String name) {
  final out = <String>{};
  void add(String inner) {
    for (final g in m.groups) {
      final members = switch (g) {
        SmartGroup(:final members) => members,
        RawGroup(:final spec) => spec.proxies,
      };
      if (members.contains(inner) && out.add(g.name)) add(g.name);
    }
  }

  add(name);
  return out;
}

/// Adds a copy of group [name] right after it.
({RoutingModel model, String name})? duplicateGroup(
  RoutingModel m,
  String name,
) {
  final i = m.groups.indexWhere((g) => g.name == name);
  if (i == -1) return null;
  final copyName = uniqueName(name, takenNames(m));
  final copy = switch (m.groups[i]) {
    final SmartGroup g => g.copyWith(name: copyName),
    RawGroup(:final spec) => RawGroup(spec.copyWith(name: copyName)),
  };
  return (
    model: m.copyWith(groups: List.of(m.groups)..insert(i + 1, copy)),
    name: copyName,
  );
}

/// True when [next] drops the last server or the last group of [before].
/// The file keeps a section the model has emptied (an empty model section
/// means «not edited»), so such a deletion would never reach the profile.
bool leavesProfileEmpty(RoutingModel before, RoutingModel next) =>
    (before.servers.isNotEmpty && next.servers.isEmpty) ||
    (before.groups.isNotEmpty && next.groups.isEmpty);

/// A group that deleting [deleted] would empty and drop (removing a node
/// prunes the groups left without members), with what still points to it.
({String group, BlockingUse use})? cascadeBlockingUse(
  RoutingModel before,
  RoutingModel next,
  String yaml,
  String deleted,
) {
  final left = {for (final g in next.groups) g.name};
  for (final g in before.groups) {
    if (g.name == deleted || left.contains(g.name)) continue;
    final use = blockingUse(before, yaml, g.name);
    if (use != null) return (group: g.name, use: use);
  }
  return null;
}

/// The groups that list [name] among their members, by name.
List<String> groupsHolding(RoutingModel m, String name) => [
  for (final g in m.groups)
    if (g.name != name &&
        switch (g) {
          SmartGroup(:final members) => members.contains(name),
          RawGroup(:final spec) => [
            for (final p in spec.raw['proxies'] as List? ?? const []) '$p',
          ].contains(name),
        })
      g.name,
];

/// What keeps a node or group from being deleted.
sealed class BlockingUse {
  const BlockingUse();
}

/// A top-level rule targets it; [number] counts from 1 in `rules:`, where
/// the editor goes, and [shown] counts it among the rules the person sees
/// (the app routes are on «Приложения»).
final class RuleUse extends BlockingUse {
  final int number;
  final int shown;

  const RuleUse(this.number, {int? shown}) : shown = shown ?? number;

  /// The use of rule [i] (from 0) of [rules], a `rules:` list.
  factory RuleUse.at(List<RoutingRule> rules, int i) => RuleUse(
    i + 1,
    shown: 1 + rules.take(i).where((r) => !isAppRouteLine(r)).length,
  );
}

/// Whether [r] is an app's route, shown on «Приложения», not in the rules.
bool isAppRouteLine(RoutingRule r) =>
    r is AppToSubRuleRoute || (r is TypedRule && r.isAppRouting);

/// A rule inside a scenario (`sub-rules`) targets it.
final class ScenarioUse extends BlockingUse {
  final String scenario;

  const ScenarioUse(this.scenario);
}

/// «Everything else» (the terminal MATCH) targets it.
final class FallbackUse extends BlockingUse {
  const FallbackUse();
}

/// Node [node] dials through it (`dialer-proxy`).
final class ChainUse extends BlockingUse {
  final String node;

  const ChainUse(this.node);
}

/// A setting outside the rules names it: a DNS policy or the sniffer
/// ([section] is the top-level key).
final class SectionUse extends BlockingUse {
  final String section;

  const SectionUse(this.section);
}

/// A reference the model reports but the file does not locate.
final class OtherUse extends BlockingUse {
  const OtherUse();
}

/// Why [name] cannot be deleted, or null when it can: a raw rule, a chain
/// ([RoutingModel.isReferencedByRule], [RoutingModel.isReferencedByProxyChain])
/// or, for the exit group, any rule of the file that sends traffic to it.
/// [yaml] locates the reference so it can be named.
BlockingUse? blockingUse(RoutingModel m, String yaml, String name) {
  if (m.isReferencedByProxyChain(name)) {
    final node = m.servers.firstWhere(
      (s) =>
          s is NodeSource && s.name != name && s.proxy['dialer-proxy'] == name,
    );
    return ChainUse(node.name);
  }
  // Rules «via VPN» name the exit group too, but the model reads them as
  // VPN, not as the group: for the exit, the file decides.
  final raw = m.isReferencedByRule(name);
  if (!raw && name != m.exitGroup) return null;
  final doc = ProfileRulesDocument(yaml);
  final rules = doc.rules;
  for (var i = 0; i < rules.length; i++) {
    if (policyTargetOf(rules[i]) != name) continue;
    final r = rules[i];
    final terminal =
        i == rules.length - 1 && r is TypedRule && r.action == RuleAction.MATCH;
    return terminal ? const FallbackUse() : RuleUse.at(rules, i);
  }
  for (final e in doc.subRules.entries) {
    if (e.value.any((r) => policyTargetOf(r) == name)) {
      return ScenarioUse(e.key);
    }
  }
  return raw ? const OtherUse() : null;
}

/// The format of a list at [url], which the core does not find out itself:
/// what the file name says, whatever follows it (`?token=…`). A link that
/// says nothing, or that only changed after the file name, keeps the format
/// of [previous], the list as it was; null there is the core's YAML.
String? listFormatFromUrl(String url, {RoutingList? previous}) {
  final uri = Uri.tryParse(url.trim());
  final old = Uri.tryParse(previous?.url ?? '');
  final sameFile =
      previous?.url != null &&
      uri?.authority == old?.authority &&
      uri?.path == old?.path;
  if (sameFile) return previous?.format;
  final path = (uri?.path ?? url).toLowerCase();
  if (path.endsWith('.mrs')) return 'mrs';
  if (path.endsWith('.txt') || path.endsWith('.list')) return 'text';
  if (path.endsWith('.yaml') || path.endsWith('.yml')) return 'yaml';
  return previous?.url == null ? 'yaml' : previous?.format;
}

/// A provider key from a list name; keeps letters and digits of any script.
String listIdFromName(String name) {
  final base = name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}._-]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return base.isEmpty ? 'list' : base;
}

/// Saves [list] in place of the list [originalId] (or appends it when new).
/// A changed id renames every rule that points to the list.
RoutingModel saveList(RoutingModel m, RoutingList list, {String? originalId}) {
  final from = originalId;
  var next = m;
  if (from != null && from != list.id) next = _renameList(next, from, list.id);
  final at = next.lists.indexWhere((l) => l.id == (from ?? list.id));
  final lists = List.of(next.lists);
  if (at == -1) {
    lists.add(list);
  } else {
    lists[at] = list;
  }
  return next.copyWith(lists: lists);
}

RoutingModel _renameList(RoutingModel m, String from, String to) {
  ScenarioRule ren(ScenarioRule r) => switch (r) {
    final ListRule l when l.listId == from => ListRule(
      listId: to,
      dest: l.dest,
      noResolve: l.noResolve,
      src: l.src,
    ),
    final LogicRule l => LogicRule(
      op: l.op,
      clauses: _renameClauses(l.clauses, from, to),
      dest: l.dest,
      noResolve: l.noResolve,
      src: l.src,
    ),
    RawScenarioRule(:final raw, :final priority) => RawScenarioRule(
      _renameRaw(raw, from, to),
      priority: priority,
      origin: r.origin,
    ),
    _ => r,
  };
  return m.copyWith(
    globalRules: [for (final r in m.globalRules) ren(r)],
    scenarios: [
      for (final s in m.scenarios)
        Scenario(
          name: s.name,
          rules: [for (final r in s.rules) ren(r)],
          defaultDest: s.defaultDest,
        ),
    ],
  );
}

RoutingRule _renameRaw(RoutingRule r, String from, String to) => switch (r) {
  final TypedRule t when t.action == RuleAction.RULE_SET && t.value == from =>
    t.copyWith(value: to),
  final LogicalRule l => l.copyWith(
    clauses: _renameClauses(l.clauses, from, to),
  ),
  _ => r,
};

List<LogicalClause> _renameClauses(
  List<LogicalClause> clauses,
  String from,
  String to,
) => [
  for (final c in clauses)
    if (c.action == RuleAction.RULE_SET &&
        c.params.split(',').first.trim() == from)
      LogicalClause(
        action: c.action,
        params: [to, ...c.params.split(',').skip(1)].join(','),
      )
    else
      c,
];

/// Where a list is used: in the top-level rules (scenario null) or in a
/// scenario, and where that rule sends traffic: a modeled [dest], or the
/// [policy] name of a rule the model keeps raw (another group, a composite).
typedef ListUse = ({String? scenario, Destination? dest, String? policy});

List<ListUse> listUses(RoutingModel m, String id) {
  ListUse? use(ScenarioRule r, String? scenario) => switch (r) {
    ListRule(:final listId, :final dest) when listId == id => (
      scenario: scenario,
      dest: dest,
      policy: null,
    ),
    LogicRule(:final clauses, :final dest) when _clausesUse(clauses, id) => (
      scenario: scenario,
      dest: dest,
      policy: null,
    ),
    RawScenarioRule(:final raw) when _rawUses(raw, id) => (
      scenario: scenario,
      dest: null,
      policy: policyTargetOf(raw),
    ),
    _ => null,
  };
  return [
    for (final r in m.globalRules) ?use(r, null),
    for (final s in m.scenarios)
      for (final r in s.rules) ?use(r, s.name),
  ];
}

bool _clausesUse(List<LogicalClause> clauses, String id) => clauses.any(
  (c) =>
      c.action == RuleAction.RULE_SET && c.params.split(',').first.trim() == id,
);

bool _rawUses(RoutingRule r, String id) => switch (r) {
  TypedRule(:final action, :final value) =>
    action == RuleAction.RULE_SET && value == id,
  LogicalRule(:final clauses) => _clausesUse(clauses, id),
  _ => false,
};

/// A rule the model cannot rewrite (kept verbatim, e.g. a nested composite)
/// that names list [id]: renaming the list would leave it pointing nowhere.
BlockingUse? listRenameBlocker(String yaml, String id) {
  final mention = RegExp('RULE-SET,\\s*${RegExp.escape(id)}\\s*[,)]');
  bool hit(RoutingRule r) => r is PassthroughRule && mention.hasMatch(r.raw);
  final doc = ProfileRulesDocument(yaml);
  final rules = doc.rules;
  for (var i = 0; i < rules.length; i++) {
    if (hit(rules[i])) return RuleUse.at(rules, i);
  }
  for (final e in doc.subRules.entries) {
    if (e.value.any(hit)) return ScenarioUse(e.key);
  }
  return null;
}

/// The profile file with [list] saved in place of [originalId] (or added).
/// A renamed list keeps its provider settings (headers, path, interval)
/// under the new key, and the rules that use it follow.
///
/// With [sectionsOnly] it is [RoutingModel.sectionsToYaml] of that file.
String saveListYaml(
  String yaml,
  RoutingList list, {
  String? originalId,
  bool sectionsOnly = false,
}) {
  final from = originalId;
  final model = saveList(RoutingModel.fromYaml(yaml), list, originalId: from);
  var base = yaml;
  if (from != null && from != list.id) {
    final doc = ProfileRulesDocument(yaml);
    base = doc.withRuleProviders({
      for (final e in doc.ruleProviders.entries)
        e.key == from ? list.id : e.key: e.value,
    });
  }
  return sectionsOnly ? model.sectionsToYaml(base) : model.toYaml(base);
}

/// The group [name] as the file has it, or null.
Map<String, dynamic>? groupEntry(String yaml, String name) {
  for (final g in ProfileRulesDocument(yaml).proxyGroups) {
    if (g.name == name) return g.raw;
  }
  return null;
}

/// The rule list [id] as the file has it, or null.
Map<String, dynamic>? listEntry(String yaml, String id) =>
    ProfileRulesDocument(yaml).ruleProviders[id]?.raw;

/// Whether [entry] (read when a form opened) is still what the file has.
bool sameEntry(Map<String, dynamic>? entry, Map<String, dynamic>? now) =>
    const DeepCollectionEquality().equals(entry, now);

/// A copy of node [name] right after it, with a free name, as a patch of
/// the `proxies` list alone: every other part of the file stays as it is.
/// Null when the file has no such node.
({String yaml, String name})? duplicateNodeYaml(String yaml, String name) {
  final Object? doc;
  try {
    doc = loadYaml(yaml);
  } on YamlException {
    return null;
  }
  if (doc is! YamlMap) return null;
  final proxies = doc['proxies'];
  if (proxies is! YamlList) return null;
  final at = proxies.indexWhere((p) => p is YamlMap && p['name'] == name);
  if (at == -1) return null;
  final taken = <String>{
    for (final p in proxies)
      if (p is YamlMap && p['name'] != null) '${p['name']}',
    for (final key in const ['proxy-groups'])
      if (doc[key] is YamlList)
        for (final g in doc[key] as YamlList)
          if (g is YamlMap && g['name'] != null) '${g['name']}',
    if (doc['proxy-providers'] is YamlMap)
      for (final k in (doc['proxy-providers'] as YamlMap).keys) '$k',
  };
  final copyName = uniqueName(name, taken);
  final copy = (yamlToDart(proxies[at]) as Map).cast<String, dynamic>()
    ..['name'] = copyName;
  final copied = writingSection(
    yaml,
    'proxies',
    () => (YamlEditor(
      yaml,
    )..insertIntoList(['proxies'], at + 1, copy)).toString(),
  );
  return (yaml: copied, name: copyName);
}
