part of 'routing_model.dart';

// Writing a routing model onto the profile it was read from.

/// [file], which reads as [was] but for its servers, groups and lists, with
/// the rules, the scenarios and the tunnel's apps of [now]: the routing half
/// of [patchModel]. An edit that changes none of what routes traffic writes
/// none of it, even when the exit group it reads moves: a group or node edit
/// never reroutes. Lines an edit only took out go and every other line stays
/// where it is, so which rule wins stays the same. Otherwise each section is
/// written from [now] where it does not say what the file says, the rules by
/// [RuleTier].
String patchRouting(
  String file, {
  required RoutingModel was,
  required RoutingModel now,
}) {
  if (_sameRouting(now, was)) return file;
  final rules = ProfileRulesDocument(file).rules;
  final gone = _linesGone(now, was, rules);
  if (gone != null) {
    var out = _samePackages(now, was) ? file : _writeTunnelPackages(now, file);
    for (final MapEntry(key: list, value: lines) in gone.entries) {
      out = ProfileRulesDocument(out).withoutRuleLines(lines, scenario: list);
    }
    return out;
  }
  var out = file;
  if (now.exitGroup != was.exitGroup ||
      !const ListEquality<Scenario>(
        _SameScenario(),
      ).equals(now.scenarios, was.scenarios)) {
    out = ProfileRulesDocument(out).withSubRules({
      for (final s in now.scenarios) s.name: _scenarioToRules(now, s),
    });
  }
  out = _writeTunnelPackages(now, out);
  // Written where it says other than the file, which may lack a route the
  // model has: an app only in include-package gets its line.
  return ProfileRulesDocument(out).withRules(_rulesBlock(now, rules));
}

// Whether [a] routes as [b] does, whatever group is the exit.
bool _sameRouting(RoutingModel a, RoutingModel b) =>
    _samePackages(a, b) &&
    a.defaultRoute == b.defaultRoute &&
    a.terminalRaw == b.terminalRaw &&
    const ListEquality<RoutingRule>().equals(a.afterMatch, b.afterMatch) &&
    const ListEquality<(ScenarioRule, bool)>().equals(
      [for (final r in a.globalRules) (r, _hasPriority(r))],
      [for (final r in b.globalRules) (r, _hasPriority(r))],
    ) &&
    const ListEquality<Scenario>(
      _SameScenario(),
    ).equals(a.scenarios, b.scenarios);

// Whether the tunnel's apps of [a] are written as those of [b].
bool _samePackages(RoutingModel a, RoutingModel b) =>
    a.tunnelMode == b.tunnelMode &&
    a.degenerateBoth == b.degenerateBoth &&
    const ListEquality<(String, Destination)>().equals(
      [for (final x in a.apps) (x.packageName, x.dest)],
      [for (final x in b.apps) (x.packageName, x.dest)],
    );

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

// The tunnel's app lists of [m] onto [base]; lists the file has already
// stay as they are written. One list is always empty, so a mode switch
// never leaves a stale one.
String _writeTunnelPackages(RoutingModel m, String base) {
  final doc = ProfileRulesDocument(base);
  final (:include, :exclude) = _tunnelPackages(m);
  const same = ListEquality<String>();
  if (same.equals(doc.includedPackages, include) &&
      same.equals(doc.excludedPackages, exclude)) {
    return base;
  }
  final out = doc.withIncludedPackages(include);
  return ProfileRulesDocument(out).withExcludedPackages(exclude);
}

({List<String> include, List<String> exclude}) _tunnelPackages(
  RoutingModel m,
) => switch (m.tunnelMode) {
  // Neither key: Android VpnService captures every app.
  TunnelMode.all => (include: const [], exclude: const []),
  // The key stays (via the sentinel) even with no exceptions, so the mode is
  // durable: an absent key would read back as whitelist and flip the default.
  TunnelMode.blacklist => (
    include: const [],
    exclude: [
      for (final a in m.apps)
        if (a.dest is ToBypass) a.packageName,
    ].orIfEmpty(routingOwnPackageSentinel),
  ),
  TunnelMode.whitelist => (
    include: [
      for (final a in m.apps)
        if (a.dest is! ToBypass) a.packageName,
    ].orIfEmpty(routingOwnPackageSentinel),
    exclude: const [],
  ),
};

extension on List<String> {
  List<String> orIfEmpty(String sentinel) => isEmpty ? [sentinel] : this;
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
// [file] is the file's rules, which keep their safety rules in place.
List<RoutingRule> _rulesBlock(RoutingModel m, List<RoutingRule> file) => [
  ..._linesByTier(m, file),
  if (m.defaultRoute case final def?)
    TypedRule(action: RuleAction.MATCH, value: '', target: _targetOf(m, def)),
  ?m.terminalRaw,
  ...m.afterMatch,
];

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
        if (routes.containsKey(appRoutePackage(line))) i,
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

// A bypassed app leaves the tunnel at the OS level in whitelist and blacklist
// mode (tun include/exclude-package), so it needs no rule there. All mode has no
// per-app OS exception, so the bypass is an in-tunnel PROCESS-NAME,DIRECT rule.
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
