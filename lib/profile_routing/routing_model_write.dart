part of 'routing_model.dart';

// Writing a routing model onto the profile it was read from.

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

// The tunnel's app lists of [m]. One is always empty, so a mode switch never
// leaves a stale one.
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
// [file] is the file's rules, which keep their safety rules in place. Each
// line comes with what it stands for: a row, an app (with no line when it
// needs none), the MATCH ([_match]) or a line below it, by its index.
List<(Object, RoutingRule?)> _rulesBlock(
  RoutingModel m,
  List<RoutingRule> file,
) => [
  ..._linesByTier(m, file),
  if (m.defaultRoute case final def?)
    (
      _match,
      TypedRule(action: RuleAction.MATCH, value: '', target: _targetOf(m, def)),
    )
  else if (m.terminalRaw case final raw?)
    (_match, raw),
  for (final (i, r) in m.afterMatch.indexed) ((#after, i), r),
];

List<(Object, RoutingRule?)> _linesByTier(
  RoutingModel m,
  List<RoutingRule> file,
) {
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
  List<(Object, RoutingRule?)> rows(List<ScenarioRule> rows) => [
    for (final r in rows) (r, _rowsToRules(m, [r]).single),
  ];
  return [
    ...rows(safety),
    ...rows(priority),
    for (final a in m.apps) (a, _appRule(m, a)),
    ...rows(policy),
  ];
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
