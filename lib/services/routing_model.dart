import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/exit_group.dart';
import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

const _unset = Object();

sealed class Destination {
  const Destination();
}

final class ToVpn extends Destination {
  const ToVpn();
}

// Through the VPN by a policy of the profile other than its exit: a group, a
// node. Only apps and a new rule have it; a rule read with such a target
// stays raw.
final class ToGroup extends ToVpn {
  final String name;

  const ToGroup(this.name);

  @override
  bool operator ==(Object other) => other is ToGroup && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

final class ToBypass extends Destination {
  const ToBypass();
}

final class ToBlock extends Destination {
  const ToBlock();
}

final class ToScenario extends Destination {
  final String name;

  const ToScenario(this.name);

  @override
  bool operator ==(Object other) => other is ToScenario && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

const toVpn = ToVpn();
const toBypass = ToBypass();
const toBlock = ToBlock();

enum TunnelMode { whitelist, blacklist, all }

enum ListKind { url, paste, country }

class RoutingList {
  final String id;
  final String name;
  final ListKind kind;
  final String? url;
  final String? behavior;
  final String? format;
  final List<String> payload;
  final String? countryCode;

  const RoutingList({
    required this.id,
    required this.name,
    required this.kind,
    this.url,
    this.behavior,
    this.format,
    this.payload = const [],
    this.countryCode,
  });

  RoutingList copyWith({String? name, String? behavior, String? format}) =>
      RoutingList(
        id: id,
        name: name ?? this.name,
        kind: kind,
        url: url,
        behavior: behavior ?? this.behavior,
        format: format ?? this.format,
        payload: payload,
        countryCode: countryCode,
      );
}

sealed class ScenarioRule {
  // Where its list in the file had this very line when it was read: its
  // number, and its tier if it is of a kind that goes on top of the rules (see
  // [tiersInFile]). A save keeps it there even beside a twin; null for a new
  // rule. It says where the rule stands, not what it is: equality leaves it
  // out.
  final RuleOrigin? origin;

  const ScenarioRule({this.origin});
}

typedef RuleOrigin = ({int line, RuleTier? tier});

final class ListRule extends ScenarioRule {
  final String listId;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const ListRule({
    required this.listId,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is ListRule &&
      other.listId == listId &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(listId, dest, noResolve, src);
}

final class CountryRule extends ScenarioRule {
  final String countryCode;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const CountryRule({
    required this.countryCode,
    required this.dest,
    this.noResolve = true,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is CountryRule &&
      other.countryCode == countryCode &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(countryCode, dest, noResolve, src);
}

final class MatchRule extends ScenarioRule {
  final RuleAction action;
  final String value;
  final Destination dest;
  final bool noResolve;
  final bool src;

  // A rule for one address the file keeps above the app routes, so it holds
  // for an app with a route of its own too (Diagnostics writes them there).
  // It says where the rule stands, not what it is: equality leaves it out.
  final bool priority;

  const MatchRule({
    required this.action,
    required this.value,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    this.priority = false,
    super.origin,
  });

  MatchRule withPriority(bool priority) => MatchRule(
    action: action,
    value: value,
    dest: dest,
    noResolve: noResolve,
    src: src,
    priority: priority,
    origin: origin,
  );

  @override
  bool operator ==(Object other) =>
      other is MatchRule &&
      other.action == action &&
      other.value == value &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(action, value, dest, noResolve, src);
}

final class LogicRule extends ScenarioRule {
  final RuleAction op;
  final List<LogicalClause> clauses;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const LogicRule({
    required this.op,
    required this.clauses,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is LogicRule &&
      other.op == op &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src &&
      _clausesEq(other.clauses, clauses);

  @override
  int get hashCode =>
      Object.hash(op, dest, noResolve, src, Object.hashAll(clauses));

  static bool _clausesEq(List<LogicalClause> a, List<LogicalClause> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

final class RawScenarioRule extends ScenarioRule {
  final RoutingRule raw;

  // As [MatchRule.priority], for one address sent to a group.
  final bool priority;

  const RawScenarioRule(this.raw, {this.priority = false, super.origin});

  @override
  bool operator ==(Object other) =>
      other is RawScenarioRule && other.raw == raw;

  @override
  int get hashCode => raw.hashCode;
}

class Scenario {
  final String name;
  final List<ScenarioRule> rules;
  final Destination? defaultDest;

  const Scenario({required this.name, required this.rules, this.defaultDest});
}

class AppAssignment {
  final String packageName;
  final Destination dest;

  const AppAssignment({required this.packageName, required this.dest});
}

sealed class ServerSource {
  final String name;

  const ServerSource(this.name);

  const factory ServerSource.node({
    required String name,
    required Map<String, dynamic> proxy,
  }) = NodeSource;

  const factory ServerSource.subscription({
    required String name,
    required String? url,
    Map<String, dynamic>? xray,
  }) = SubscriptionSource;
}

final class NodeSource extends ServerSource {
  final Map<String, dynamic> proxy;

  const NodeSource({required String name, required this.proxy}) : super(name);
}

final class SubscriptionSource extends ServerSource {
  final String? url;

  final Map<String, dynamic>? xray;

  const SubscriptionSource({required String name, required this.url, this.xray})
    : super(name);
}

// Maps to clash types: autoFastest -> url-test, failover -> fallback, manual -> select.
enum GroupBehavior { autoFastest, failover, manual }

sealed class ServerGroup {
  const ServerGroup();

  String get name;
}

final class SmartGroup extends ServerGroup {
  @override
  final String name;
  final GroupBehavior behavior;
  final List<String> members;

  final List<String> use;
  final String? filter;
  final int? interval;
  final bool? lazy;

  final String? url;
  final bool hidden;
  final int? tolerance;

  final Map<String, dynamic> extra;

  const SmartGroup({
    required this.name,
    required this.behavior,
    this.members = const [],
    this.use = const [],
    this.filter,
    this.interval,
    this.lazy,
    this.url,
    this.hidden = false,
    this.tolerance,
    this.extra = const {},
  });

  SmartGroup copyWith({
    String? name,
    GroupBehavior? behavior,
    List<String>? members,
    List<String>? use,
    Object? filter = _unset,
    Object? interval = _unset,
    bool? lazy,
    Object? url = _unset,
    bool? hidden,
    Object? tolerance = _unset,
    Map<String, dynamic>? extra,
  }) => SmartGroup(
    name: name ?? this.name,
    behavior: behavior ?? this.behavior,
    members: members ?? this.members,
    use: use ?? this.use,
    filter: identical(filter, _unset) ? this.filter : filter as String?,
    interval: identical(interval, _unset) ? this.interval : interval as int?,
    lazy: lazy ?? this.lazy,
    url: identical(url, _unset) ? this.url : url as String?,
    hidden: hidden ?? this.hidden,
    tolerance: identical(tolerance, _unset)
        ? this.tolerance
        : tolerance as int?,
    extra: extra ?? this.extra,
  );
}

final class RawGroup extends ServerGroup {
  final GroupSpec spec;

  const RawGroup(this.spec);

  @override
  String get name => spec.name;
}

class RoutingModel {
  final String exitGroup;
  final List<RoutingList> lists;
  final List<Scenario> scenarios;
  final List<AppAssignment> apps;

  final List<ScenarioRule> globalRules;

  // The terminal MATCH target as a policy: block (fail-closed whitelist), viaVpn
  // (full tunnel), direct, or null. A non-policy MATCH,<group> is kept raw below.
  final Destination? defaultRoute;

  // A non-policy terminal MATCH,<group>, kept verbatim and written LAST so it is
  // never relocated above per-app rules (MATCH matches all, so a misplaced
  // terminal shadows every per-app rule).
  final RoutingRule? terminalRaw;

  // The lines below the first MATCH, as written. The core reaches them only
  // with UDP the MATCH target cannot carry, so a second MATCH is its spare.
  final List<PassthroughRule> afterMatch;

  final List<ServerSource> servers;
  final List<ServerGroup> groups;

  final TunnelMode tunnelMode;

  final bool degenerateBoth;

  const RoutingModel({
    required this.exitGroup,
    required this.lists,
    required this.scenarios,
    required this.apps,
    this.globalRules = const [],
    this.defaultRoute,
    this.terminalRaw,
    this.afterMatch = const [],
    this.servers = const [],
    this.groups = const [],
    this.tunnelMode = TunnelMode.whitelist,
    this.degenerateBoth = false,
  });

  // Never throws on a malformed file; yields an empty overlay.
  static RoutingModel fromYaml(String raw) => _read(raw);

  // Touches only managed blocks; unmanaged YAML (DNS/sniffer/mesh/comments) round-trips verbatim.
  String toYaml(String base) => _write(this, base);

  /// [toYaml] as far as servers, groups and lists go: what [patchProfile]
  /// takes of it.
  String sectionsToYaml(String base) => _writeNamed(this, base);

  RoutingModel copyWith({
    String? exitGroup,
    List<RoutingList>? lists,
    List<Scenario>? scenarios,
    List<AppAssignment>? apps,
    List<ScenarioRule>? globalRules,
    Destination? defaultRoute,
    RoutingRule? terminalRaw,
    List<ServerSource>? servers,
    List<ServerGroup>? groups,
    TunnelMode? tunnelMode,
    bool? degenerateBoth,
  }) => RoutingModel(
    exitGroup: exitGroup ?? this.exitGroup,
    lists: lists ?? this.lists,
    scenarios: scenarios ?? this.scenarios,
    apps: apps ?? this.apps,
    globalRules: globalRules ?? this.globalRules,
    defaultRoute: defaultRoute ?? this.defaultRoute,
    terminalRaw: terminalRaw ?? this.terminalRaw,
    afterMatch: afterMatch,
    servers: servers ?? this.servers,
    groups: groups ?? this.groups,
    tunnelMode: tunnelMode ?? this.tunnelMode,
    degenerateBoth: degenerateBoth ?? this.degenerateBoth,
  );

  // «Everything else»: the terminal MATCH. [fallback] is its modeled
  // destination, null when it targets another group or is absent;
  // [fallbackTarget] is the policy name it routes to in either case.
  Destination? get fallback => defaultRoute;

  String? get fallbackTarget => switch ((defaultRoute, terminalRaw)) {
    (final Destination d, _) => _targetOf(this, d),
    (null, final RoutingRule t) => policyTargetOf(t),
    _ => null,
  };

  // Where UDP goes that the terminal MATCH cannot carry; null when there is no
  // MATCH for it.
  String? get spareFallback {
    for (final r in afterMatch) {
      if (isMatchRule(RoutingRule.parse(r.raw))) return policyTargetOf(r);
    }
    return null;
  }

  // Sets the terminal MATCH and drops a raw MATCH,<group> it replaces, so the
  // file never ends in two MATCH lines. A scenario cannot be the fallback.
  RoutingModel withFallback(Destination dest) {
    if (dest is ToScenario) {
      throw ArgumentError.value(dest.name, 'dest', 'MATCH needs a policy');
    }
    return RoutingModel(
      exitGroup: exitGroup,
      lists: lists,
      scenarios: scenarios,
      apps: apps,
      globalRules: globalRules,
      defaultRoute: dest,
      afterMatch: afterMatch,
      servers: servers,
      groups: groups,
      tunnelMode: tunnelMode,
      degenerateBoth: degenerateBoth,
    );
  }

  // Where an app with no route of its own goes in the current mode: only the
  // selected apps enter the tunnel in whitelist mode, every app otherwise.
  Destination get appDefault =>
      tunnelMode == TunnelMode.whitelist ? toBypass : toVpn;

  // Whether an app sent to [dest] needs no route of its own: one outside the
  // VPN in whitelist mode, where the file has no way to write it. «Via VPN»
  // elsewhere is a route, as it overrides the rules for that app.
  bool isPlainAppRoute(Destination dest) =>
      dest is ToBypass && appDefault is ToBypass;

  // Adds what the «new rule» sheet saves. An app goes to the app list, where
  // it replaces the package's earlier route (the model keeps one route per
  // package); anything else is inserted into the global rules at [at], or
  // last, which is still above «everything else». Null when the input does
  // not fit the type.
  RoutingModel? withNewRule(
    RuleAction type,
    String input,
    Destination dest, {
    bool? noResolve,
    int? at,
  }) {
    if (type == RuleAction.PROCESS_NAME) {
      final pkg = normalizeRuleValue(type, input);
      if (pkg == null) return null;
      final plain = isPlainAppRoute(dest);
      final route = AppAssignment(packageName: pkg, dest: dest);
      return copyWith(
        apps: [
          for (final a in apps)
            if (a.packageName != pkg) a else if (!plain) route,
          if (!plain && !apps.any((a) => a.packageName == pkg)) route,
        ],
      );
    }
    final row = buildRuleRow(type, input, dest, noResolve: noResolve);
    if (row == null) return null;
    final rules = List.of(globalRules)
      ..insert((at ?? globalRules.length).clamp(0, globalRules.length), row);
    return copyWith(globalRules: rules);
  }

  RoutingModel renameGroup(String from, String to) {
    if (from == to || from.isEmpty) return this;
    List<String> ren(List<String> xs) => _replaceName(xs, from, to);
    return copyWith(
      exitGroup: exitGroup == from ? to : exitGroup,
      apps: _renameAppTarget(apps, from, to),
      groups: [
        for (final g in groups)
          switch (g) {
            SmartGroup() => g.copyWith(
              name: g.name == from ? to : g.name,
              members: ren(g.members),
            ),
            RawGroup(:final spec) => RawGroup(
              spec.copyWith(
                name: spec.name == from ? to : spec.name,
                proxies: ren(spec.proxies),
              ),
            ),
          },
      ],
    );
  }

  RoutingModel renameServer(String from, String to) {
    if (from == to || from.isEmpty || to.isEmpty) return this;
    List<String> ren(List<String> xs) => _replaceName(xs, from, to);
    return copyWith(
      exitGroup: exitGroup == from ? to : exitGroup,
      apps: _renameAppTarget(apps, from, to),
      servers: [
        for (final s in servers)
          if (s.name != from)
            s
          else
            switch (s) {
              NodeSource(:final proxy) => ServerSource.node(
                name: to,
                proxy: {...proxy, 'name': to},
              ),
              SubscriptionSource(:final url, :final xray) =>
                ServerSource.subscription(name: to, url: url, xray: xray),
            },
      ],
      groups: [
        for (final g in groups)
          switch (g) {
            SmartGroup() => g.copyWith(
              members: ren(g.members),
              use: ren(g.use),
            ),
            RawGroup(:final spec) => RawGroup(
              spec.copyWith(proxies: ren(spec.proxies), use: ren(spec.use)),
            ),
          },
      ],
    );
  }

  RoutingModel renameScenario(String from, String to) {
    if (from == to || from.isEmpty || to.isEmpty) return this;
    List<ScenarioRule> remap(List<ScenarioRule> rows) => [
      for (final r in rows) _renameDestScenario(r, from, to),
    ];
    return copyWith(
      scenarios: [
        for (final s in scenarios)
          Scenario(
            name: s.name == from ? to : s.name,
            rules: remap(s.rules),
            defaultDest: s.defaultDest,
          ),
      ],
      globalRules: remap(globalRules),
      apps: [
        for (final a in apps)
          if (a.dest case ToScenario(:final name) when name == from)
            AppAssignment(packageName: a.packageName, dest: ToScenario(to))
          else
            a,
      ],
    );
  }

  RoutingModel removeServer(String name) {
    if (name.isEmpty) return this;
    final scrubbed = _dropGroupRef(groups, name, includeUse: true);
    final pruned = _pruneEmptyGroups(scrubbed, exitGroup);
    return copyWith(
      servers: [
        for (final s in servers)
          if (s.name != name) s,
      ],
      groups: pruned.groups,
      exitGroup: pruned.exitGroup,
    );
  }

  RoutingModel removeGroup(String name) {
    if (name.isEmpty) return this;
    final remaining = <ServerGroup>[
      for (final g in groups)
        if (g.name != name) g,
    ];
    final scrubbed = _dropGroupRef(remaining, name, includeUse: false);
    final exitAfterRemoval = exitGroup == name
        ? (scrubbed.isEmpty ? '' : scrubbed.first.name)
        : exitGroup;
    final pruned = _pruneEmptyGroups(scrubbed, exitAfterRemoval);
    return copyWith(exitGroup: pruned.exitGroup, groups: pruned.groups);
  }

  // True when [name] is the target of an explicit (raw) rule, an app or the raw
  // terminal MATCH. Modeled rules route only to VPN/DIRECT/REJECT/scenarios, so a rule
  // naming a specific proxy or non-exit group survives only as a RawScenarioRule.
  bool isReferencedByRule(String name) {
    bool hit(ScenarioRule r) =>
        r is RawScenarioRule && policyTargetOf(r.raw) == name;
    if (globalRules.any(hit)) return true;
    if (apps.any((a) => a.dest == ToGroup(name))) return true;
    if (afterMatch.any((r) => policyTargetOf(r) == name)) return true;
    if (scenarios.any((s) => s.rules.any(hit))) return true;
    final t = terminalRaw;
    return t != null && policyTargetOf(t) == name;
  }

  // A node's dialer-proxy chains through another proxy/group by name; deleting
  // the referenced entity would silently break the chain, so deletion is
  // restricted rather than cascaded.
  bool isReferencedByProxyChain(String name) => servers.any(
    (s) => s is NodeSource && s.name != name && s.proxy['dialer-proxy'] == name,
  );

  RoutingModel removeList(String id) {
    if (id.isEmpty) return this;
    bool keep(ScenarioRule r) => r is! ListRule || r.listId != id;
    return copyWith(
      lists: [
        for (final l in lists)
          if (l.id != id) l,
      ],
      globalRules: [
        for (final r in globalRules)
          if (keep(r)) r,
      ],
      scenarios: [
        for (final s in scenarios)
          Scenario(
            name: s.name,
            rules: [
              for (final r in s.rules)
                if (keep(r)) r,
            ],
            defaultDest: s.defaultDest,
          ),
      ],
    );
  }

  RoutingModel updateNode(String from, Map<String, dynamic> proxy) {
    final to = (proxy['name'] ?? from).toString();
    final base = from == to ? this : renameServer(from, to);
    return base.copyWith(
      servers: [
        for (final s in base.servers)
          if (s is NodeSource && s.name == to)
            ServerSource.node(name: to, proxy: proxy)
          else
            s,
      ],
    );
  }

  // Replaces the URL and the grouping marker, which the caller re-probes from
  // the new URL (there is no manual Happ toggle).
  RoutingModel updateSubscription(
    String name, {
    String? url,
    Map<String, dynamic>? xray,
  }) => copyWith(
    servers: [
      for (final s in servers)
        if (s is SubscriptionSource && s.name == name)
          ServerSource.subscription(name: name, url: url ?? s.url, xray: xray)
        else
          s,
    ],
  );
}

// Preserves each filtering mode's own app selection across a switch: leaving a mode
// stashes its packages; entering one restores its stash when the profile carries none.
({RoutingModel model, List<String> stashInclude, List<String> stashExclude})
switchTunnelMode({
  required RoutingModel current,
  required List<String> stashInclude,
  required List<String> stashExclude,
  required TunnelMode newMode,
}) {
  List<String> includeOf(RoutingModel m) => [
    for (final a in m.apps)
      if (a.dest is! ToBypass) a.packageName,
  ];
  List<String> excludeOf(RoutingModel m) => [
    for (final a in m.apps)
      if (a.dest is ToBypass) a.packageName,
  ];

  var nextInclude = stashInclude;
  var nextExclude = stashExclude;
  switch (current.tunnelMode) {
    case TunnelMode.whitelist:
      nextInclude = includeOf(current);
    case TunnelMode.blacklist:
      nextExclude = excludeOf(current);
    case TunnelMode.all:
      break;
  }

  final List<AppAssignment> apps;
  switch (newMode) {
    case TunnelMode.whitelist:
      final cur = [
        for (final a in current.apps)
          if (a.dest is! ToBypass) a,
      ];
      apps = cur.isNotEmpty
          ? cur
          : [
              for (final p in nextInclude)
                AppAssignment(packageName: p, dest: toVpn),
            ];
    case TunnelMode.blacklist:
      final cur = excludeOf(current);
      apps = [
        for (final p in cur.isNotEmpty ? cur : nextExclude)
          AppAssignment(packageName: p, dest: toBypass),
      ];
    case TunnelMode.all:
      // «All apps, no exceptions»: a bypass would be written as an in-tunnel
      // DIRECT rule, so it is left in the stash, not carried over.
      apps = [
        for (final a in current.apps)
          if (a.dest is! ToBypass) a,
      ];
  }

  final switched = current.copyWith(
    tunnelMode: newMode,
    apps: apps,
    degenerateBoth: false,
  );
  return (
    // With every app in the tunnel, what no rule matched goes through the VPN:
    // by the one MATCH, also in place of one that names another group.
    model: newMode == TunnelMode.whitelist
        ? switched
        : switched.withFallback(toVpn),
    stashInclude: nextInclude,
    stashExclude: nextExclude,
  );
}

List<AppAssignment> _renameAppTarget(
  List<AppAssignment> apps,
  String from,
  String to,
) => [
  for (final a in apps)
    a.dest == ToGroup(from)
        ? AppAssignment(packageName: a.packageName, dest: ToGroup(to))
        : a,
];

List<String> _replaceName(List<String> xs, String from, String to) => [
  for (final x in xs) x == from ? to : x,
];

// Removes SmartGroups left with no members, no `use:` and no `include-all*` (a
// select/url-test group with none is invalid); iterates because pruning one
// group can empty another.
// RawGroups are user-authored and never pruned. Repoints the exit off a pruned group.
({List<ServerGroup> groups, String exitGroup}) _pruneEmptyGroups(
  List<ServerGroup> groups,
  String exitGroup,
) {
  var current = groups;
  var exit = exitGroup;
  while (true) {
    final empties = {
      for (final g in current)
        if (g is SmartGroup &&
            g.members.isEmpty &&
            g.use.isEmpty &&
            !groupIncludesAll(g))
          g.name,
    };
    if (empties.isEmpty) break;
    var next = <ServerGroup>[
      for (final g in current)
        if (!empties.contains(g.name)) g,
    ];
    for (final name in empties) {
      next = _dropGroupRef(next, name, includeUse: false);
    }
    current = next;
    if (empties.contains(exit)) {
      exit = current.isEmpty ? '' : current.first.name;
    }
  }
  return (groups: current, exitGroup: exit);
}

// A group that takes every proxy or provider by itself (`include-all*`,
// usually with a `filter`) is never empty for lack of listed members.
bool groupIncludesAll(SmartGroup g) => const [
  'include-all',
  'include-all-proxies',
  'include-all-providers',
].any((k) => g.extra[k] == true);

// includeUse also strips the `use:` provider list (a removed server can back a
// group); a removed group only ever appears in members/proxies, never in `use:`.
List<ServerGroup> _dropGroupRef(
  List<ServerGroup> groups,
  String name, {
  required bool includeUse,
}) {
  List<String> drop(List<String> xs) => [
    for (final x in xs)
      if (x != name) x,
  ];
  return [
    for (final g in groups)
      switch (g) {
        SmartGroup() => g.copyWith(
          members: drop(g.members),
          use: includeUse ? drop(g.use) : g.use,
        ),
        RawGroup(:final spec) => RawGroup(
          spec.copyWith(
            proxies: drop(spec.proxies),
            use: includeUse ? drop(spec.use) : spec.use,
          ),
        ),
      },
  ];
}

String _write(RoutingModel m, String base) {
  final was = _read(base);
  final gone = _linesGone(m, was, ProfileRulesDocument(base).rules);
  if (gone == null) {
    final out = _writeSections(m, base, was);
    return _writeRulesBlock(m, _writeTunnelPackages(m, out));
  }
  // What else did not change stays as it is written.
  final others = _writeNamed(m, base);
  var out = others == _writeNamed(was, base) ? base : others;
  if (m.apps.length != was.apps.length) out = _writeTunnelPackages(m, out);
  for (final MapEntry(key: list, value: lines) in gone.entries) {
    out = ProfileRulesDocument(out).withoutRuleLines(lines, scenario: list);
  }
  return out;
}

// All but the rules and the apps of the tunnel, onto [base], which reads as
// [was]. Scenarios that did not change stay as they are written.
String _writeSections(RoutingModel m, String base, RoutingModel was) {
  final out = _writeNamed(m, base);
  if (m.exitGroup == was.exitGroup &&
      const ListEquality<Scenario>(
        _SameScenario(),
      ).equals(m.scenarios, was.scenarios)) {
    return out;
  }
  return ProfileRulesDocument(
    out,
  ).withSubRules({for (final s in m.scenarios) s.name: _scenarioToRules(m, s)});
}

class _SameScenario extends DefaultEquality<Scenario> {
  const _SameScenario();

  @override
  bool equals(Object? a, Object? b) =>
      a is Scenario &&
      b is Scenario &&
      a.name == b.name &&
      a.defaultDest == b.defaultDest &&
      const ListEquality<ScenarioRule>().equals(a.rules, b.rules);
}

// The servers, the groups and the lists.
String _writeNamed(RoutingModel m, String base) {
  final out = _writeServers(m, base);

  final baseProviders = ProfileRulesDocument(out).ruleProviders;
  final providers = <String, ProviderSpec>{
    for (final l in m.lists)
      if (l.kind != ListKind.country)
        l.id: _listToProvider(l, baseProviders[l.id]),
  };

  return ProfileRulesDocument(out).withRuleProviders(providers);
}

// Whitelist fail-closed sentinel: kept in `include-package` when no app is routed
// via VPN, because an absent key makes Android VpnService capture ALL apps. It is
// the running app's own package (force-added natively anyway), so a canary or dev
// build never routes or excludes the stable app beside it.
String get routingOwnPackageSentinel => runningPackageName;

// On read every Flint package is a sentinel, so a profile written by another
// Flint build (stable, canary, dev) never shows that build as a user app.
bool _isFlintSentinel(String pkg) =>
    pkg == runningPackageName || flintPackageNames.contains(pkg);

// Each branch clears the unused package key, so a mode switch never leaves a stale list.
String _writeTunnelPackages(RoutingModel m, String base) {
  if (m.tunnelMode == TunnelMode.all) {
    // Drop both keys so Android VpnService captures every app (absent key = capture all).
    final out = ProfileRulesDocument(base).withIncludedPackages(const []);
    return ProfileRulesDocument(out).withExcludedPackages(const []);
  }
  if (m.tunnelMode == TunnelMode.blacklist) {
    final exclude = [
      for (final a in m.apps)
        if (a.dest is ToBypass) a.packageName,
    ];
    // Keep the key (via the sentinel) even with no exceptions, so the mode is
    // durable: an absent key would read back as whitelist and flip the default.
    final out = ProfileRulesDocument(base).withIncludedPackages(const []);
    return ProfileRulesDocument(out).withExcludedPackages(
      exclude.isEmpty ? [routingOwnPackageSentinel] : exclude,
    );
  }
  final include = [
    for (final a in m.apps)
      if (a.dest is! ToBypass) a.packageName,
  ];
  final out = ProfileRulesDocument(base).withExcludedPackages(const []);
  return ProfileRulesDocument(out).withIncludedPackages(
    include.isEmpty ? [routingOwnPackageSentinel] : include,
  );
}

// Materializes the server layer only when the model owns it (servers/groups
// non-empty). A routing-only or paste-and-go model leaves proxies/providers/
// groups untouched, so those paths never wipe an existing exit.
String _writeServers(RoutingModel m, String base) {
  if (m.servers.isEmpty && m.groups.isEmpty) return base;
  final doc = ProfileRulesDocument(base);
  final baseProviders = doc.proxyProviders;
  final baseGroups = {for (final g in doc.proxyGroups) g.name: g};

  var out = base;
  if (m.servers.isNotEmpty) {
    out = ProfileRulesDocument(out).withProxies([
      for (final s in m.servers)
        if (s is NodeSource) s.proxy,
    ]);
    out = ProfileRulesDocument(out).withProxyProviders({
      for (final s in m.servers)
        if (s is SubscriptionSource)
          s.name: _subToProvider(s, baseProviders[s.name]),
    });
  }
  if (m.groups.isNotEmpty) {
    out = ProfileRulesDocument(
      out,
    ).withProxyGroups([for (final g in m.groups) _groupToSpec(g, baseGroups)]);
  }
  return out;
}

ProviderSpec _subToProvider(SubscriptionSource s, ProviderSpec? existing) {
  final base = (existing ?? ProviderSpec.create(type: 'http')).copyWith(
    type: 'http',
    url: s.url,
  );
  // A non-clash subscription carries the materialize marker so setup fetches and
  // converts it; a clash subscription has none and the core fetches it natively.
  // Rebuild from the probed marker so a stale one never lingers.
  final raw = {...base.raw}..remove('xray');
  return s.xray == null
      ? ProviderSpec(raw)
      : ProviderSpec({...raw, 'xray': s.xray});
}

GroupSpec _groupToSpec(ServerGroup g, Map<String, GroupSpec> baseGroups) =>
    switch (g) {
      RawGroup(:final spec) => spec,
      SmartGroup() => _smartToSpec(g, baseGroups[g.name]),
    };

GroupSpec _smartToSpec(SmartGroup g, GroupSpec? base) {
  final spec =
      (base ?? GroupSpec.create(name: g.name, type: _groupType(g.behavior)))
          .copyWith(
            name: g.name,
            type: _groupType(g.behavior),
            // A pure provider-backed group drops `proxies` below rather than
            // gaining an empty key.
            proxies:
                (g.use.isNotEmpty || groupIncludesAll(g)) && g.members.isEmpty
                ? null
                : g.members,
            use: g.use,
            filter: g.filter,
            interval: g.interval,
            lazy: g.lazy,
            url: g.url,
            hidden: g.hidden,
            tolerance: g.tolerance,
          );
  // A group fed by providers or `include-all*` alone lists no proxies: drop
  // any it had, e.g. after the form switched it to a subscription or the
  // last picked node was removed from a dynamic group.
  final noListed =
      g.members.isEmpty && (g.use.isNotEmpty || groupIncludesAll(g));
  if (g.extra.isEmpty && !noListed) return spec;
  final m = Map<String, dynamic>.of(spec.raw);
  if (noListed) m.remove('proxies');
  g.extra.forEach((k, v) => m[k] = v);
  return GroupSpec(m);
}

String _groupType(GroupBehavior b) => switch (b) {
  GroupBehavior.autoFastest => 'url-test',
  GroupBehavior.failover => 'fallback',
  GroupBehavior.manual => 'select',
};

// Never called with ToScenario; _ruleFor intercepts those into a SUB-RULE.
String _targetOf(RoutingModel m, Destination d) => switch (d) {
  ToGroup(:final name) => name,
  ToVpn() => m.exitGroup,
  ToBypass() => 'DIRECT',
  ToBlock() => 'REJECT',
  ToScenario() => throw ArgumentError('scenario dest has no plain target'),
};

// A scenario target wraps the condition in a SUB-RULE, folding src/no-resolve into
// the clause params so it round-trips; every other target is a plain typed rule.
RoutingRule _ruleFor(
  RoutingModel m,
  RuleAction action,
  String value,
  Destination dest, {
  bool noResolve = false,
  bool src = false,
}) {
  if (dest case ToScenario(:final name)) {
    final params = [
      value,
      if (src) 'src',
      if (noResolve) 'no-resolve',
    ].where((e) => e.isNotEmpty).join(',');
    return SubRuleRoute(action: action, params: params, subRuleName: name);
  }
  return TypedRule(
    action: action,
    value: value,
    target: _targetOf(m, dest),
    noResolve: noResolve,
    src: src,
  );
}

ProviderSpec _listToProvider(RoutingList l, ProviderSpec? existing) {
  final base = existing ?? ProviderSpec.create(type: 'http');
  if (l.kind == ListKind.paste) {
    // An inline list has no file or download: drop what a link list had.
    final m = Map<String, dynamic>.of(base.raw)
      ..['type'] = 'inline'
      ..['payload'] = List<String>.of(l.payload)
      ..remove('url')
      ..remove('path')
      ..remove('interval')
      ..remove('format');
    if (l.behavior != null) m['behavior'] = l.behavior;
    return ProviderSpec(m);
  }
  // A provider without a URL (type: file) is not a link list; keep its type.
  if (l.url == null && existing != null) {
    return existing.copyWith(behavior: l.behavior, format: l.format);
  }
  // A link list downloads its entries: drop the ones an inline list had. Its
  // own `payload` is what the core uses until a download works.
  final raw = Map.of(base.raw);
  if (base.type == 'inline') raw.remove('payload');
  return ProviderSpec(
    raw,
  ).copyWith(type: 'http', url: l.url, behavior: l.behavior, format: l.format);
}

List<RoutingRule> _rowsToRules(RoutingModel m, List<ScenarioRule> rows) => [
  for (final row in rows)
    switch (row) {
      ListRule(:final listId, :final dest, :final noResolve, :final src) =>
        _ruleFor(
          m,
          RuleAction.RULE_SET,
          listId,
          dest,
          noResolve: noResolve,
          src: src,
        ),
      CountryRule(
        :final countryCode,
        :final dest,
        :final noResolve,
        :final src,
      ) =>
        _ruleFor(
          m,
          RuleAction.GEOIP,
          countryCode,
          dest,
          noResolve: noResolve,
          src: src,
        ),
      MatchRule(
        :final action,
        :final value,
        :final dest,
        :final noResolve,
        :final src,
      ) =>
        _ruleFor(m, action, value, dest, noResolve: noResolve, src: src),
      LogicRule(
        :final op,
        :final clauses,
        :final dest,
        :final noResolve,
        :final src,
      ) =>
        LogicalRule(
          op: op,
          clauses: clauses,
          target: _targetOf(m, dest),
          noResolve: noResolve,
          src: src,
        ),
      RawScenarioRule(:final raw) => raw,
    },
];

List<RoutingRule> _scenarioToRules(RoutingModel m, Scenario s) {
  final out = _rowsToRules(m, s.rules);
  final def = s.defaultDest;
  if (def == null) return out;
  return [
    ...out,
    TypedRule(action: RuleAction.MATCH, value: '', target: _targetOf(m, def)),
  ];
}

// Order is load-bearing (mihomo first-match): safety carve-outs, then priority
// addresses, then per-app, then policy, then the terminal MATCH. Per-app
// overrides policy but never the safety rules (LAN/loopback/anti-leak) nor a
// rule for one address put above it, and MATCH can only ever be last.
String _writeRulesBlock(RoutingModel m, String yaml) {
  final doc = ProfileRulesDocument(yaml);
  return doc.withRules([
    ..._linesByTier(m, doc.rules),
    if (m.defaultRoute case final def?)
      TypedRule(action: RuleAction.MATCH, value: '', target: _targetOf(m, def)),
    if (m.terminalRaw case final t?) t,
    ...m.afterMatch,
  ]);
}

List<RoutingRule> _linesByTier(RoutingModel m, List<RoutingRule> file) {
  final safety = <ScenarioRule>[];
  final priority = <ScenarioRule>[];
  final policy = <ScenarioRule>[];
  // A safety rule the file has keeps its place among the app routes and
  // the rules that may take its addresses, whatever its target now
  // ([tiersInFile]); a new one goes up.
  final placed = tiersInFile(file, [
    for (final r in m.globalRules)
      _rowsToRules(m, [r]).firstOrNull ?? const PassthroughRule(''),
  ]);
  for (final (i, r) in m.globalRules.indexed) {
    final tier = ruleTier(r);
    final kept = tier == RuleTier.safety ? r.origin?.tier ?? placed[i] : null;
    (switch (kept ?? tier) {
      RuleTier.safety => safety,
      RuleTier.priority => priority,
      RuleTier.policy => policy,
    }).add(r);
  }
  return [
    ..._rowsToRules(m, safety),
    ..._rowsToRules(m, priority),
    for (final a in m.apps) ?_appRule(m, a),
    ..._rowsToRules(m, policy),
  ];
}

// The lines [m] deleted of the file that reads as [was], its rules being
// [file]: by the scenario they were in, or null for the rules themselves. A
// deletion moves no other line, so which of them wins stays the same. Null
// when the rules or the scenarios changed in any other way, or not at all.
Map<String?, Set<int>>? _linesGone(
  RoutingModel m,
  RoutingModel was,
  List<RoutingRule> file,
) {
  final routes = {for (final a in was.apps) a.packageName: a.dest};
  if (m.exitGroup != was.exitGroup ||
      m.tunnelMode != was.tunnelMode ||
      m.degenerateBoth != was.degenerateBoth ||
      m.defaultRoute != was.defaultRoute ||
      m.terminalRaw != was.terminalRaw ||
      m.scenarios.length != was.scenarios.length ||
      !const ListEquality<RoutingRule>().equals(m.afterMatch, was.afterMatch) ||
      m.apps.any((a) => routes.remove(a.packageName) != a.dest)) {
    return null;
  }
  final rules = _rowsGone(m.globalRules, was.globalRules);
  if (rules == null) return null;
  final gone = <String?, Set<int>>{
    null: {
      ...rules,
      // What [routes] still holds are the apps deleted. Below the MATCH an app
      // has no route to delete, only what its UDP may come to.
      for (final (i, line) in liveRules(file).indexed)
        if (routes.containsKey(_packageOf(line))) i,
    },
  };
  for (final (i, s) in m.scenarios.indexed) {
    final old = was.scenarios[i];
    final rows = _rowsGone(s.rules, old.rules);
    if (s.name != old.name || s.defaultDest != old.defaultDest) return null;
    if (rows == null) return null;
    gone[s.name] = rows;
  }
  return routes.isEmpty && gone.values.every((lines) => lines.isEmpty)
      ? null
      : gone;
}

// The lines of the rows [was] has and [now] does not; null when [now] is not
// what is left of [was].
Set<int>? _rowsGone(List<ScenarioRule> now, List<ScenarioRule> was) {
  final gone = <int>{};
  var next = 0;
  for (final r in was) {
    final line = r.origin!.line;
    if (next < now.length &&
        now[next].origin?.line == line &&
        now[next] == r &&
        _hasPriority(now[next]) == _hasPriority(r)) {
      next++;
    } else {
      gone.add(line);
    }
  }
  return next == now.length ? gone : null;
}

// The app a line of the chain routes; null for any other line.
String? _packageOf(RoutingRule r) => switch (r) {
  AppToSubRuleRoute(:final packageName) => packageName,
  TypedRule(action: RuleAction.PROCESS_NAME, :final value) => value,
  _ => null,
};

/// A rule line without its target: the same rule sent elsewhere.
String ruleKey(RoutingRule r) => switch (r) {
  TypedRule(:final action, :final value, :final src, :final noResolve) => [
    action.value,
    value,
    if (src) 'src',
    if (noResolve) 'no-resolve',
  ].join(','),
  _ => r.canonical,
};

/// Where each of [lines] that is a safety rule, or becomes one with another
/// target, stands in [file] (a `rules:` list): on top ([RuleTier.safety]),
/// below a rule that may take its addresses but above the app routes
/// ([RuleTier.priority]), or below an app route or such a rule after them
/// ([RuleTier.policy]); null for a line the file does not have. A save keeps
/// it there: lifting it over a wider route or an app's would take their
/// traffic. A line is found by its whole text first, so a deletion moves no
/// other line into its place; only one sent elsewhere is found without its
/// target ([ruleKey]).
List<RuleTier?> tiersInFile(List<RoutingRule> file, List<RoutingRule> lines) {
  final entries = <({String whole, String loose, RuleTier tier})>[];
  // The rules above it that may take its addresses: rules for one address
  // in the top block stay above the app routes, any other goes below them.
  var belowAddress = false;
  var belowPolicy = false;
  for (final line in file) {
    if (isMatchRule(line)) break;
    if (line is AppToSubRuleRoute || (line is TypedRule && line.isAppRouting)) {
      belowPolicy = true;
      continue;
    }
    // Recorded also for a line that becomes a safety rule with «Мимо VPN».
    final asBypass = _modelRow(line, (_) => toBypass) ?? RawScenarioRule(line);
    if (isSafetyRule(asBypass)) {
      entries.add((
        whole: line.canonical,
        loose: ruleKey(line),
        tier: belowPolicy
            ? RuleTier.policy
            : belowAddress
            ? RuleTier.priority
            : RuleTier.safety,
      ));
    }
    if (isSafetyLine(line) || !_mayTakeAddresses(asBypass)) continue;
    if (isAddressLine(line) && !belowPolicy) {
      belowAddress = true;
    } else {
      belowPolicy = true;
    }
  }
  final used = List.filled(entries.length, false);
  final out = List<RuleTier?>.filled(lines.length, null);
  RuleTier? take(
    bool Function(({String whole, String loose, RuleTier tier})) ok,
  ) {
    for (final (j, e) in entries.indexed) {
      if (!used[j] && ok(e)) {
        used[j] = true;
        return e.tier;
      }
    }
    return null;
  }

  for (final (i, line) in lines.indexed) {
    out[i] = take((e) => e.whole == line.canonical);
  }
  for (final (i, line) in lines.indexed) {
    out[i] ??= take((e) => e.loose == ruleKey(line));
  }
  return out;
}

// Whether a rule may match a connection to an address: anything but a rule
// on domains or on the app.
bool _mayTakeAddresses(ScenarioRule r) => switch (r) {
  MatchRule(:final action) => !const {
    RuleAction.DOMAIN,
    RuleAction.DOMAIN_SUFFIX,
    RuleAction.DOMAIN_KEYWORD,
    RuleAction.DOMAIN_WILDCARD,
    RuleAction.DOMAIN_REGEX,
    RuleAction.GEOSITE,
    RuleAction.PROCESS_NAME,
    RuleAction.PROCESS_NAME_WILDCARD,
    RuleAction.PROCESS_NAME_REGEX,
    RuleAction.PROCESS_PATH,
    RuleAction.PROCESS_PATH_WILDCARD,
    RuleAction.PROCESS_PATH_REGEX,
  }.contains(action),
  _ => true,
};

// [isSafetyRule] and [isAddressRule] for a line as it is in the file.
bool isSafetyLine(RoutingRule r) => isSafetyRule(
  _modelRow(r, (target) => target == 'DIRECT' ? toBypass : null) ??
      RawScenarioRule(r),
);

bool isAddressLine(RoutingRule r) =>
    isAddressRule(_modelRow(r, (_) => toVpn) ?? RawScenarioRule(r));

bool isMatchRule(RoutingRule r) =>
    r is TypedRule && r.action == RuleAction.MATCH;

/// The lines of [file] above its MATCH.
List<RoutingRule> liveRules(List<RoutingRule> file) =>
    file.takeWhile((r) => !isMatchRule(r)).toList();

// The order the file keeps the chain's rules in; app routes come between
// priority and policy.
enum RuleTier { safety, priority, policy }

RuleTier ruleTier(ScenarioRule r) => isSafetyRule(r)
    ? RuleTier.safety
    : _hasPriority(r)
    ? RuleTier.priority
    : RuleTier.policy;

bool _hasPriority(ScenarioRule r) => switch (r) {
  MatchRule(:final priority) || RawScenarioRule(:final priority) => priority,
  _ => false,
};

// [r] above the app routes or not; for a rule [isAddressRule] is true of.
ScenarioRule ruleWithPriority(ScenarioRule r, bool priority) => switch (r) {
  MatchRule() => r.withPriority(priority),
  RawScenarioRule(:final raw, :final origin) => RawScenarioRule(
    raw,
    priority: priority,
    origin: origin,
  ),
  _ => r,
};

// Whether a rule is for one address only: an exact domain or a single host.
bool isAddressRule(ScenarioRule r) {
  final row = readableRule(r);
  return row is MatchRule &&
      !row.src &&
      switch (row.action) {
        RuleAction.DOMAIN => true,
        RuleAction.IP_CIDR => row.value.endsWith('/32'),
        RuleAction.IP_CIDR6 => row.value.endsWith('/128'),
        _ => false,
      };
}

// A safety carve-out is a DIRECT network rule for a reserved/private/loopback
// range or a single host: an app routed "via VPN" above it would pull LAN /
// loopback / the proxy server into the tunnel (broken net or an anti-leak loop).
bool isSafetyRule(ScenarioRule r) {
  if (ruleDestination(r) is! ToBypass) return false;
  return switch (r) {
    CountryRule(:final countryCode) => const {
      'private',
      'lan',
    }.contains(countryCode.toLowerCase()),
    MatchRule(:final action, :final value) =>
      (action == RuleAction.IP_CIDR || action == RuleAction.IP_CIDR6) &&
          _isReservedOrHostCidr(value),
    _ => false,
  };
}

/// [_isSafetyRule] for a `rules:` line as written in the profile: a DIRECT
/// carve-out for a private country or a reserved or single-host CIDR.
bool isSafetyRoutingRule(RoutingRule rule) {
  if (rule is! TypedRule || rule.target != 'DIRECT') return false;
  return switch (rule.action) {
    RuleAction.GEOIP => const {
      'private',
      'lan',
    }.contains(rule.value.toLowerCase()),
    RuleAction.IP_CIDR ||
    RuleAction.IP_CIDR6 => _isReservedOrHostCidr(rule.value),
    _ => false,
  };
}

// True for a single-host route (/32, /128 — the anti-leak shape) or a CIDR whose
// base is reserved/private/loopback/link-local/CGNAT/multicast.
bool _isReservedOrHostCidr(String cidr) {
  final slash = cidr.indexOf('/');
  final addr = slash == -1 ? cidr : cidr.substring(0, slash);
  final prefix = slash == -1 ? null : int.tryParse(cidr.substring(slash + 1));
  final ip = InternetAddress.tryParse(addr);
  if (ip == null) return false;
  final b = ip.rawAddress;
  if (ip.type == InternetAddressType.IPv4) {
    if (prefix == 32) return true;
    return b[0] == 0 ||
        b[0] == 10 ||
        b[0] == 127 ||
        (b[0] == 100 && b[1] >= 64 && b[1] <= 127) ||
        (b[0] == 169 && b[1] == 254) ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
        (b[0] == 192 && b[1] == 168) ||
        (b[0] == 198 && (b[1] == 18 || b[1] == 19)) ||
        b[0] >= 224;
  }
  if (prefix == 128) return true;
  return b[0] == 0xff ||
      (b[0] & 0xfe) == 0xfc ||
      (b[0] == 0xfe && (b[1] & 0xc0) == 0x80) ||
      b.every((x) => x == 0);
}

// A bypassed app leaves the tunnel at the OS level in whitelist and blacklist
// mode (tun include/exclude-package), so it needs no rule there. All mode has no
// per-app OS exception, so the bypass is an in-tunnel PROCESS-NAME,DIRECT rule;
// without it the route was dropped on every save.
RoutingRule? _appRule(RoutingModel m, AppAssignment a) => switch (a.dest) {
  ToScenario(:final name) => AppToSubRuleRoute(
    packageName: a.packageName,
    subRuleName: name,
  ),
  ToVpn() => TypedRule(
    action: RuleAction.PROCESS_NAME,
    value: a.packageName,
    target: _targetOf(m, a.dest),
  ),
  ToBlock() => TypedRule(
    action: RuleAction.PROCESS_NAME,
    value: a.packageName,
    target: 'REJECT',
  ),
  ToBypass() when m.tunnelMode == TunnelMode.all => TypedRule(
    action: RuleAction.PROCESS_NAME,
    value: a.packageName,
    target: 'DIRECT',
  ),
  ToBypass() => null,
};

RoutingModel _read(String raw) {
  final doc = ProfileRulesDocument(raw);
  final groupNames = doc.proxyGroups.map((g) => g.name).toSet();
  final exit = _detectExit(doc, groupNames);

  Destination? destOf(String target) {
    if (target == exit) return toVpn;
    if (target == 'REJECT') return toBlock;
    if (target == 'DIRECT') return toBypass;
    return null;
  }

  final lists = <RoutingList>[
    for (final e in doc.ruleProviders.entries)
      RoutingList(
        id: e.key,
        name: e.key,
        kind: e.value.type == 'inline' ? ListKind.paste : ListKind.url,
        url: e.value.url,
        behavior: e.value.behavior,
        format: e.value.format,
        payload: [
          for (final item in e.value.raw['payload'] as List? ?? const [])
            item.toString(),
        ],
      ),
  ];

  final scenarios = <Scenario>[];
  for (final entry in doc.subRules.entries) {
    final body = entry.value;
    final rows = <ScenarioRule>[];
    Destination? defaultDest;
    for (var i = 0; i < body.length; i++) {
      final r = body[i];
      final isLast = i == body.length - 1;
      if (isLast &&
          r is TypedRule &&
          r.action == RuleAction.MATCH &&
          destOf(r.target) != null) {
        defaultDest = destOf(r.target);
        continue;
      }
      rows.add(
        _withOrigin(_modelRow(r, destOf) ?? RawScenarioRule(r), (
          line: i,
          tier: null,
        )),
      );
    }
    scenarios.add(
      Scenario(name: entry.key, rules: rows, defaultDest: defaultDest),
    );
  }

  final servers = <ServerSource>[
    for (final p in doc.proxies)
      if (p['name'] != null)
        ServerSource.node(name: p['name'].toString(), proxy: p),
    for (final e in doc.proxyProviders.entries)
      ServerSource.subscription(
        name: e.key,
        url: e.value.url,
        xray: e.value.raw['xray'] is Map
            ? (e.value.raw['xray'] as Map).cast<String, dynamic>()
            : null,
      ),
  ];
  final groups = [for (final g in doc.proxyGroups) _readGroup(g)];

  // The first MATCH is the terminal: what is below it is only for UDP that one
  // cannot carry.
  final lines = doc.ruleLines;
  final allRules = parseRoutingRules(lines);
  final match = allRules.indexWhere(isMatchRule);
  final terminal = match == -1 ? null : allRules[match] as TypedRule;
  final topRules = match == -1 ? allRules : allRules.sublist(0, match);
  final afterMatch = [
    if (match != -1)
      for (final line in lines.skip(match + 1)) PassthroughRule(line),
  ];
  // Only a terminal MATCH to a base policy (exit/DIRECT/REJECT) is the modeled
  // default route; a non-policy MATCH,<group> is kept verbatim (terminalRaw) and
  // re-emitted last, so it is not folded into globalRules and hoisted above the
  // per-app rules it would otherwise shadow.
  final defaultRoute = terminal != null ? destOf(terminal.target) : null;
  final terminalRaw = terminal != null && defaultRoute == null
      ? terminal
      : null;

  // One destination per package (dedup); a LinkedHashMap keeps first-seen order.
  final appByPkg = <String, Destination>{};
  final globalRules = <ScenarioRule>[];
  // Still among the rules at the top that outrank app routes: the safety
  // rules and the single addresses right below them.
  var top = true;
  final placedTiers = tiersInFile(topRules, topRules);
  for (var i = 0; i < topRules.length; i++) {
    final r = topRules[i];
    if (r is AppToSubRuleRoute) {
      top = false;
      appByPkg[r.packageName] = ToScenario(r.subRuleName);
    } else if (r is TypedRule && r.action == RuleAction.PROCESS_NAME) {
      top = false;
      appByPkg[r.value] = destOf(r.target) ?? ToGroup(r.target);
    } else {
      final row = _withOrigin(_modelRow(r, destOf) ?? RawScenarioRule(r), (
        line: i,
        tier: placedTiers[i],
      ));
      final address = isAddressRule(row);
      top = top && (address || isSafetyRule(row));
      globalRules.add(top && address ? ruleWithPriority(row, true) : row);
    }
  }

  // Mode from the tun keys: neither -> all, exclude-only -> blacklist, else whitelist.
  // Both present is unrepresentable, so it reads as whitelist (include - exclude) and
  // raises degenerateBoth. The sentinel keeps an empty whitelist non-absent, not `all`.
  final hasInclude = doc.includedPackages.isNotEmpty;
  final hasExclude = doc.excludedPackages.isNotEmpty;
  final degenerateBoth = hasInclude && hasExclude;
  final tunnelMode = !hasInclude && !hasExclude
      ? TunnelMode.all
      : hasExclude && !hasInclude
      ? TunnelMode.blacklist
      : TunnelMode.whitelist;

  // A tunnel member with no rule is still via VPN; keep its membership so a
  // rewrite never strips include-package and fails open. The sentinel is not a
  // user app.
  for (final pkg in doc.includedPackages) {
    if (_isFlintSentinel(pkg)) continue;
    appByPkg.putIfAbsent(pkg, () => toVpn);
  }

  // OS-level exclusion is authoritative: an excluded package bypasses the VPN
  // even if a stray rule targets it, so an OS-excluded app is never upgraded.
  for (final pkg in doc.excludedPackages) {
    if (_isFlintSentinel(pkg)) continue;
    appByPkg[pkg] = toBypass;
  }

  final apps = [
    for (final e in appByPkg.entries)
      AppAssignment(packageName: e.key, dest: e.value),
  ];

  return RoutingModel(
    exitGroup: exit,
    lists: lists,
    scenarios: scenarios,
    apps: apps,
    globalRules: globalRules,
    defaultRoute: defaultRoute,
    terminalRaw: terminalRaw,
    afterMatch: afterMatch,
    servers: servers,
    groups: groups,
    tunnelMode: tunnelMode,
    degenerateBoth: degenerateBoth,
  );
}

ServerGroup _readGroup(GroupSpec g) {
  final behavior = switch (g.type) {
    'url-test' => GroupBehavior.autoFastest,
    'fallback' => GroupBehavior.failover,
    'select' => GroupBehavior.manual,
    _ => null,
  };
  if (behavior == null) return RawGroup(g);
  return SmartGroup(
    name: g.name,
    behavior: behavior,
    members: g.proxies,
    use: g.use,
    filter: g.filter,
    interval: g.interval,
    lazy: g.lazy,
    url: g.url,
    hidden: g.hidden,
    tolerance: g.tolerance,
    extra: g.extra,
  );
}

ScenarioRule? _modelRow(RoutingRule r, Destination? Function(String) destOf) {
  if (r is LogicalRule) {
    final d = destOf(r.target);
    return d == null
        ? null
        : LogicRule(
            op: r.op,
            clauses: r.clauses,
            dest: d,
            noResolve: r.noResolve,
            src: r.src,
          );
  }
  // A single-clause SUB-RULE routes an ordinary matcher to a scenario. Its
  // `src` and `no-resolve` are the row's own flags: left in the value, they
  // would end up as the target once the row is sent elsewhere.
  if (r is SubRuleRoute) {
    final dest = ToScenario(r.subRuleName);
    final fields = r.params.split(',');
    var src = false, noResolve = false;
    while (fields.length > 1 && {'src', 'no-resolve'}.contains(fields.last)) {
      fields.removeLast() == 'src' ? src = true : noResolve = true;
    }
    return _matcherRow(
      r.action,
      fields.join(','),
      dest,
      noResolve: noResolve,
      src: src,
    );
  }
  if (r is! TypedRule || r.action == RuleAction.MATCH) return null;
  final d = destOf(r.target);
  if (d == null) return null; // target is some other group -> keep raw
  return _matcherRow(r.action, r.value, d, noResolve: r.noResolve, src: r.src);
}

ScenarioRule _matcherRow(
  RuleAction action,
  String value,
  Destination dest, {
  bool noResolve = false,
  bool src = false,
}) => switch (action) {
  RuleAction.RULE_SET => ListRule(
    listId: value,
    dest: dest,
    noResolve: noResolve,
    src: src,
  ),
  RuleAction.GEOIP => CountryRule(
    countryCode: value,
    dest: dest,
    noResolve: noResolve,
    src: src,
  ),
  _ => MatchRule(
    action: action,
    value: value,
    dest: dest,
    noResolve: noResolve,
    src: src,
  ),
};

// Where a rule row sends traffic; null for a raw rule, which names its own
// policy.
Destination? ruleDestination(ScenarioRule r) => switch (r) {
  ListRule(:final dest) => dest,
  CountryRule(:final dest) => dest,
  MatchRule(:final dest) => dest,
  LogicRule(:final dest) => dest,
  RawScenarioRule() => null,
};

// A rule kept raw because it goes to another group or a node, as the row it
// is but for that; any other rule as it is.
ScenarioRule readableRule(ScenarioRule r) => switch (r) {
  RawScenarioRule(:final raw, :final priority) => switch (_modelRow(
    raw,
    ToGroup.new,
  )) {
    final row? => _withOrigin(ruleWithPriority(row, priority), r.origin),
    null => r,
  },
  _ => r,
};

// [r] sent to [dest] instead; a raw rule that is not understood comes back
// unchanged. A rule to a group comes out as the file reads it, raw: an undo
// finds it there. Either way it stays above the app routes if it was.
ScenarioRule ruleWithDestination(ScenarioRule r, Destination dest) {
  final row = readableRule(r);
  if (row is RawScenarioRule) return r;
  final routed = _withDestination(row, dest);
  return _withOrigin(
    dest is ToGroup
        ? RawScenarioRule(
            _rowsToRules(_noGroups, [routed]).single,
            priority: _hasPriority(routed),
          )
        : routed,
    r.origin,
  );
}

ScenarioRule _withOrigin(ScenarioRule r, RuleOrigin? origin) => switch (r) {
  ListRule(:final listId, :final dest, :final noResolve, :final src) =>
    ListRule(
      listId: listId,
      dest: dest,
      noResolve: noResolve,
      src: src,
      origin: origin,
    ),
  CountryRule(:final countryCode, :final dest, :final noResolve, :final src) =>
    CountryRule(
      countryCode: countryCode,
      dest: dest,
      noResolve: noResolve,
      src: src,
      origin: origin,
    ),
  MatchRule(
    :final action,
    :final value,
    :final dest,
    :final noResolve,
    :final src,
    :final priority,
  ) =>
    MatchRule(
      action: action,
      value: value,
      dest: dest,
      noResolve: noResolve,
      src: src,
      priority: priority,
      origin: origin,
    ),
  LogicRule(
    :final op,
    :final clauses,
    :final dest,
    :final noResolve,
    :final src,
  ) =>
    LogicRule(
      op: op,
      clauses: clauses,
      dest: dest,
      noResolve: noResolve,
      src: src,
      origin: origin,
    ),
  RawScenarioRule(:final raw, :final priority) => RawScenarioRule(
    raw,
    priority: priority,
    origin: origin,
  ),
};

// For writing rows that name their group themselves.
const _noGroups = RoutingModel(
  exitGroup: '',
  lists: [],
  scenarios: [],
  apps: [],
);

ScenarioRule _withDestination(ScenarioRule r, Destination dest) => switch (r) {
  ListRule(:final listId, :final noResolve, :final src) => ListRule(
    listId: listId,
    dest: dest,
    noResolve: noResolve,
    src: src,
  ),
  CountryRule(:final countryCode, :final noResolve, :final src) => CountryRule(
    countryCode: countryCode,
    dest: dest,
    noResolve: noResolve,
    src: src,
  ),
  MatchRule(
    :final action,
    :final value,
    :final noResolve,
    :final src,
    :final priority,
  ) =>
    MatchRule(
      action: action,
      value: value,
      dest: dest,
      noResolve: noResolve,
      src: src,
      priority: priority,
    ),
  LogicRule(:final op, :final clauses, :final noResolve, :final src) =>
    LogicRule(
      op: op,
      clauses: clauses,
      dest: dest,
      noResolve: noResolve,
      src: src,
    ),
  RawScenarioRule() => r,
};

ScenarioRule _renameDestScenario(ScenarioRule r, String from, String to) {
  if (ruleDestination(r) case ToScenario(:final name) when name == from) {
    return ruleWithDestination(r, ToScenario(to));
  }
  return r;
}

// The exit group, read the one way the config builder reads it too
// ([exitGroupOf]); 'PROXY' (Part I default) without groups.
String _detectExit(ProfileRulesDocument doc, Set<String> groupNames) {
  // The first MATCH ends the rules; lines below it are spares (UDP).
  // Read as the config builder reads it ([exitGroupOfConfig]).
  final matchTarget = serializeRoutingRules(
    doc.rules,
  ).map(matchTargetOf).nonNulls.firstOrNull;
  return exitGroupOf(
        groups: [
          for (final g in doc.proxyGroups)
            (name: g.name, type: g.type, hidden: g.hidden),
        ],
        matchTarget: matchTarget,
        scenarioTargets: [
          for (final body in doc.subRules.values)
            if (body.length == 1 &&
                body.first is TypedRule &&
                (body.first as TypedRule).action == RuleAction.MATCH)
              (body.first as TypedRule).target,
        ],
      ) ??
      'PROXY';
}

// The routing-model row for a rule of [type] on [input] to [dest], with the
// value normalized as [normalizeRuleValue] does; null when the input does not
// fit the type. IP matchers default to `no-resolve`, as country rows do, so a
// new IP rule never triggers a DNS lookup of its own.
ScenarioRule? buildRuleRow(
  RuleAction type,
  String input,
  Destination dest, {
  bool? noResolve,
}) {
  final value = normalizeRuleValue(type, input);
  if (value == null) return null;
  final skipDns = ipMatchTypes.contains(type) ? (noResolve ?? true) : false;
  return switch (type) {
    RuleAction.GEOIP => CountryRule(
      countryCode: value,
      dest: dest,
      noResolve: skipDns,
    ),
    RuleAction.RULE_SET => ListRule(listId: value, dest: dest),
    _ => MatchRule(action: type, value: value, dest: dest, noResolve: skipDns),
  };
}
