part of 'routing_model.dart';

// Where a rule stands in the chain: safety carve-outs, rules for one
// address, then the rest.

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
