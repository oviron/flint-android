part of 'routing_model.dart';

// Reading a routing model out of a profile, and the rows it is made of.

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
  // user app. With both lists, the members are those the VPN lets in.
  final excluded = doc.excludedPackages;
  for (final pkg in tunnelAcceptList(doc.includedPackages, excluded)) {
    if (_isFlintSentinel(pkg)) continue;
    appByPkg.putIfAbsent(pkg, () => toVpn);
  }

  // OS-level exclusion is authoritative: an excluded package bypasses the VPN
  // even if a stray rule targets it, so an OS-excluded app is never upgraded.
  for (final pkg in excluded) {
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
  final routed = _withOrigin(row, null, dest: dest);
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

// [r] at [origin] and, when given, sent to [dest]; a raw rule names its own
// policy and keeps it.
ScenarioRule _withOrigin(
  ScenarioRule r,
  RuleOrigin? origin, {
  Destination? dest,
}) => switch (r) {
  ListRule() => ListRule(
    listId: r.listId,
    dest: dest ?? r.dest,
    noResolve: r.noResolve,
    src: r.src,
    origin: origin,
  ),
  CountryRule() => CountryRule(
    countryCode: r.countryCode,
    dest: dest ?? r.dest,
    noResolve: r.noResolve,
    src: r.src,
    origin: origin,
  ),
  MatchRule() => MatchRule(
    action: r.action,
    value: r.value,
    dest: dest ?? r.dest,
    noResolve: r.noResolve,
    src: r.src,
    priority: r.priority,
    origin: origin,
  ),
  LogicRule() => LogicRule(
    op: r.op,
    clauses: r.clauses,
    dest: dest ?? r.dest,
    noResolve: r.noResolve,
    src: r.src,
    origin: origin,
  ),
  RawScenarioRule() => RawScenarioRule(
    r.raw,
    priority: r.priority,
    origin: origin,
  ),
};

// [r] taken from where the file has it: a moved rule is the line its edit is
// about, written where it lands.
ScenarioRule movedRule(ScenarioRule r) => _withOrigin(r, null);

// For writing rows that name their group themselves.
const _noGroups = RoutingModel(
  exitGroup: '',
  lists: [],
  scenarios: [],
  apps: [],
);

ScenarioRule _renameDestScenario(ScenarioRule r, String from, String to) {
  if (ruleDestination(r) case ToScenario(:final name) when name == from) {
    return ruleWithDestination(r, ToScenario(to));
  }
  if (r case RawScenarioRule(:final raw, :final priority, :final origin)) {
    if (renamedScenarioLine(raw.serialize(), from, to) case final line?) {
      return RawScenarioRule(
        RoutingRule.parse(line),
        priority: priority,
        origin: origin,
      );
    }
  }
  return r;
}

/// [line] sending to scenario [to] where it sent to [from] (`SUB-RULE`'s
/// last field), the rest as it is written; null when it does not send to
/// [from].
String? renamedScenarioLine(String line, String from, String to) {
  if (!line.trimLeft().toUpperCase().startsWith('SUB-RULE')) return null;
  final at = line.lastIndexOf(',');
  if (at == -1 || line.substring(at + 1).trim() != from) return null;
  return line.substring(0, at + 1) +
      line.substring(at + 1).replaceFirst(from, to);
}

// The exit group, read the one way the config builder reads it too
// ([exitGroupOf]); 'PROXY' without groups.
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
