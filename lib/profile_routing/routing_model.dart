import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/exit_group.dart';
import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/profile_routing/tunnel_apps.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

part 'routing_model_patch.dart';
part 'routing_model_read.dart';
part 'routing_model_tiers.dart';
part 'routing_model_types.dart';
part 'routing_model_write.dart';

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

  /// [yaml] with this model in place of the one it reads as, written as
  /// [patchModel] writes every edit: only what differs is written.
  String patchOnto(String yaml) => patchModel(yaml, (_) => this)!;

  /// The servers, groups and lists of this model on [base]: what
  /// [patchProfile] compares.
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

  // «Everything else»: the terminal MATCH. [defaultRoute] is its modeled
  // destination, null when it targets another group or is absent;
  // [fallbackTarget] is the policy name it routes to in either case.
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
    // Below the MATCH too: what UDP the MATCH cannot carry goes there.
    final below = [
      for (final r in afterMatch)
        PassthroughRule(renamedScenarioLine(r.raw, from, to) ?? r.raw),
    ];
    return RoutingModel(
      exitGroup: exitGroup,
      lists: lists,
      scenarios: scenarios,
      apps: apps,
      globalRules: globalRules,
      defaultRoute: defaultRoute,
      terminalRaw: terminalRaw,
      afterMatch: below,
      servers: servers,
      groups: groups,
      tunnelMode: tunnelMode,
      degenerateBoth: degenerateBoth,
    ).copyWith(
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
        // Every app is in the tunnel now; their own routes stay.
        for (final a in current.apps)
          if (a.dest is! ToBypass) a,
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
