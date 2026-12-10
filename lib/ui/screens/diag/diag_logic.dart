import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/own_probe.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';

/// The four parts of Diagnostics.
enum DiagSegment { connections, history, dns, logs }

/// Where a connection went, read from its outbound: the first chain link is
/// the node the core finally used.
RouteKind? routeKindOf(TrackerInfo info) => _chainRoute(info.chains);

RouteKind? _chainRoute(List<String> chains) {
  if (chains.isEmpty) return null;
  final outbound = chains.first.toUpperCase();
  if (outbound == 'DIRECT') return RouteKind.direct;
  if (outbound.startsWith('REJECT')) return RouteKind.block;
  return RouteKind.vpn;
}

/// The hosts the core's own probe asks.
const _probeHosts = {
  'ipinfo.io',
  'ipwho.is',
  'api.myip.com',
  'ipapi.co',
  'ident.me',
  'api.ip.sb',
};

/// The core's own probe connections among [connections], by id: those to a
/// probe host with a special proxy, which only Flint's probe sets (the
/// native probe's URL is fixed, so it carries no marker of its own).
Map<String, TrackerInfo> probeConnections(List<TrackerInfo> connections) => {
  for (final c in connections)
    if (_probeHosts.contains(c.metadata.host.toLowerCase()) &&
        c.metadata.specialProxy.isNotEmpty &&
        c.chains.isNotEmpty)
      c.id: c,
};

/// Runs [check] and gathers the core's own probe connections
/// ([probeConnections]) seen while it runs, by id. Checks take turns
/// ([Request.checkRoute]): the list is read only from [check]'s turn on
/// (the callback it is handed), so a probe of another check, such as Home's
/// automatic one, is never taken for this one's; nor is a list that comes
/// back after [check] has ended, when the next check may have begun.
Future<(T, Map<String, TrackerInfo>)> probesOfOwnTurn<T>({
  required Future<T> Function(void Function() onTurn) check,
  required Future<List<TrackerInfo>> Function() connections,
  Duration every = const Duration(milliseconds: 40),
}) async {
  final turn = Completer<void>();
  final running = check(() {
    if (!turn.isCompleted) turn.complete();
  });
  var done = false;
  final ended = running.then<void>((_) {}, onError: (_) {});
  unawaited(ended.whenComplete(() => done = true));
  await Future.any([turn.future, ended]);
  final seen = <String, TrackerInfo>{};
  while (!done) {
    try {
      final listed = await connections();
      // Read after the check ended, the list may hold the next check's.
      if (done) break;
      seen.addAll(probeConnections(listed));
    } on Exception catch (e) {
      // The probes seen so far still stand; the route then reads as unknown.
      commonPrint.log('probe polling stopped: $e', logLevel: LogLevel.warning);
      break;
    }
    if (!done) await Future<void>.delayed(every);
  }
  return (await running, seen);
}

/// Where the check's answer went, by what the shared IP check
/// ([Request.checkRoute], as on Home) found of [route]: the core's record of
/// the app's own request, routed by the person's rules. One around the
/// tunnel went out directly. Without the tunnel («Только порт») only the
/// core's own probe answers ([answered]), and where it left ([coreProbe],
/// one exit per connection of it seen while the check ran) is told when
/// exactly one was seen. An answer whose route was not confirmed, or a
/// tunnel that passed nothing, is unknown. «Без прокси» ([directMode]) sends
/// everything out directly.
RouteKind? probeRoute(
  List<ChainExit?> coreProbe, {
  required CheckRoute route,
  required bool answered,
  required bool directMode,
}) {
  if (directMode) return RouteKind.direct;
  return switch (route) {
    CheckRoute.viaCore => RouteKind.vpn,
    CheckRoute.direct || CheckRoute.around => RouteKind.direct,
    CheckRoute.none when answered && coreProbe.length == 1 =>
      switch (coreProbe.single) {
        ChainExit.proxy => RouteKind.vpn,
        ChainExit.direct => RouteKind.direct,
        ChainExit.block => RouteKind.block,
        null => null,
      },
    CheckRoute.none ||
    CheckRoute.unconfirmed ||
    CheckRoute.tunnelBroken => null,
  };
}

/// «host:port», or the IP when the core saw no host name.
String connectionAddress(TrackerInfo info) {
  final m = info.metadata;
  var address = m.host.isNotEmpty ? m.host : m.destinationIP;
  if (address.contains(':')) address = '[$address]';
  if (m.destinationPort.isEmpty) return address;
  return '$address:${m.destinationPort}';
}

/// The chain from the first group to the node: «Proxy → auto → node».
String chainText(TrackerInfo info) => info.chains.reversed.join(' → ');

/// The rule that matched, with its payload, or null when the core named none.
String? ruleText(TrackerInfo info) {
  if (info.rule.isEmpty) return null;
  if (info.rulePayload.isEmpty) return info.rule;
  return '${info.rule},${info.rulePayload}';
}

/// Newest first for «по времени»; the model's own order for the others.
List<TrackerInfo> sortedConnections(TrackerInfosState state) {
  final list = state.list;
  if (state.sortType != ConnectionsSortType.none) return list;
  return list..sort((a, b) => b.start.compareTo(a.start));
}

/// A rule for exactly the address a connection went to.
final class AddressRule {
  final RuleAction type;
  final String input;

  const AddressRule(this.type, this.input);

  /// The value as it is written into the profile.
  String get value => normalizeRuleValue(type, input) ?? input;
}

/// The host as an exact domain rule, else the destination IP as a /32 or
/// /128; null when the connection has neither.
AddressRule? addressRuleFor(TrackerInfo info) {
  final host = info.metadata.host.trim();
  if (host.isNotEmpty &&
      normalizeRuleValue(RuleAction.DOMAIN, host) != null &&
      InternetAddress.tryParse(host) == null) {
    return AddressRule(RuleAction.DOMAIN, host);
  }
  final ip = host.isNotEmpty ? host : info.metadata.destinationIP.trim();
  final guess = classifyRuleInput(ip);
  final type = guess.type;
  if (type != RuleAction.IP_CIDR && type != RuleAction.IP_CIDR6) return null;
  return AddressRule(type!, ip);
}

/// The `rules:` line for [rule] to [dest]; «через VPN» is the profile's exit
/// group, as the editors write it. IP rules skip DNS, as new rules do.
TypedRule addressRoutingRule(
  AddressRule rule,
  Destination dest,
  String exitGroup,
) => TypedRule(
  action: rule.type,
  value: rule.value,
  target: switch (dest) {
    ToBypass() => 'DIRECT',
    ToBlock() => 'REJECT',
    ToVpn() || ToScenario() => exitGroup,
  },
  noResolve: rule.type != RuleAction.DOMAIN,
);

/// A rule for one address: an exact domain, a single IPv4 or IPv6 host.
bool isAddressRoutingRule(RoutingRule rule) =>
    rule is TypedRule &&
    !rule.src &&
    switch (rule.action) {
      RuleAction.DOMAIN => true,
      RuleAction.IP_CIDR => rule.value.endsWith('/32'),
      RuleAction.IP_CIDR6 => rule.value.endsWith('/128'),
      _ => false,
    };

/// «User rules above app routes»: the run at the top of `rules:` of safety
/// carve-outs and rules for one address. It outranks every app route and
/// broader rule below it; the profile editor's reader keeps the address
/// rules of this run there (`RuleTier.priority`), so an edit elsewhere in
/// the profile does not move them under the app routes.
bool isAboveAppRoutes(RoutingRule rule) =>
    isSafetyLine(rule) || isAddressRoutingRule(rule);

/// What [placeAddressRule] did: the new rules, where [line] stands, and the
/// line it replaced there.
typedef AddressPlacement = ({
  List<RoutingRule> rules,
  int index,
  RoutingRule? replaced,
});

/// [line] in the run above app routes: in place of the rule there for the
/// same address (what the person changes, even one written in an earlier
/// visit), else at the end of the run.
AddressPlacement placeAddressRule(List<RoutingRule> rules, TypedRule line) {
  var end = 0;
  while (end < rules.length && isAboveAppRoutes(rules[end])) {
    end++;
  }
  for (var i = 0; i < end; i++) {
    final r = rules[i];
    if (r is TypedRule &&
        !r.src &&
        r.action == line.action &&
        r.value.toLowerCase() == line.value.toLowerCase()) {
      return (rules: List.of(rules)..[i] = line, index: i, replaced: r);
    }
  }
  return (rules: List.of(rules)..insert(end, line), index: end, replaced: null);
}

/// Undoes [placeAddressRule]: where [line] still stands at its [index], what
/// it [replaced] goes back there exactly (a copy of it elsewhere does not
/// count); otherwise the first [line] found is undone the same way.
List<RoutingRule> unplaceAddressRule(
  List<RoutingRule> rules,
  TypedRule line,
  RoutingRule? replaced,
  int index,
) {
  final at = index < rules.length && rules[index] == line
      ? index
      : rules.indexOf(line);
  if (at == -1) return rules;
  final next = List.of(rules);
  if (replaced == null) {
    next.removeAt(at);
  } else {
    next[at] = replaced;
  }
  return next;
}

/// Whether an address rule for [profile] goes into its Override: a
/// subscription (an update replaces its file) whose Override is the standard
/// one (a script override leaves that layer out of the config).
bool usesOverride(Profile? profile) =>
    profile != null &&
    profile.type == ProfileType.url &&
    profile.overwriteType == OverwriteType.standard;

/// Whether an address rule for [profile] lasts only until the next
/// subscription update: a subscription built by an override script, which
/// leaves every Override layer (its own and the global one) out of the
/// config, so the rule can only live in the file an update replaces.
bool lastsUntilUpdate(Profile? profile) =>
    profile != null &&
    profile.type == ProfileType.url &&
    profile.overwriteType == OverwriteType.script;

/// The Override rule for the same address as [line], to replace; null when
/// there is none.
Rule? overrideFor(List<Rule> rules, TypedRule line) {
  for (final r in rules) {
    final parsed = RoutingRule.parse(r.value);
    if (parsed is TypedRule &&
        !parsed.src &&
        parsed.action == line.action &&
        parsed.value.toLowerCase() == line.value.toLowerCase()) {
      return r;
    }
  }
  return null;
}

/// What the rules before [line] mean for a connection: one that surely
/// matches it first with another target ([shadow]), or one that may and
/// cannot be judged here ([maybe]: GEOIP by country, RULE-SET, logical
/// rules and the like); [missing] when [line] is not in the config at all
/// (a script took it out).
typedef RuleVerdict = ({String? shadow, String? maybe, bool missing});

/// Reads [lines], the rules of the config the core runs, in its order up to
/// [line] (the first copy) for a connection to [host] or [ip] on [port]
/// from [process], taken in through [inbound] («Tun», «HTTP», …).
RuleVerdict judgeRule(
  List<String> lines,
  TypedRule line, {
  required String host,
  required String ip,
  required String port,
  required String process,
  required String inbound,
  String sourceIP = '',
  String sourcePort = '',
}) {
  final own = line.serialize();
  if (!lines.contains(own)) return (shadow: null, maybe: null, missing: true);
  String? maybe;
  for (final text in lines) {
    if (text == own) break;
    final r = RoutingRule.parse(text);
    if (r is TypedRule && r.target == line.target) continue;
    final hit = _matches(
      r,
      host: host,
      ip: ip,
      port: port,
      process: process,
      inbound: inbound,
      sourceIP: sourceIP,
      sourcePort: sourcePort,
    );
    if (hit == true) return (shadow: text, maybe: null, missing: false);
    if (hit == null) maybe ??= text;
  }
  return (shadow: null, maybe: maybe, missing: false);
}

// True when [r] matches the connection, false when it surely does not, null
// when that cannot be told from the connection alone.
bool? _matches(
  RoutingRule r, {
  required String host,
  required String ip,
  required String port,
  required String process,
  required String inbound,
  required String sourceIP,
  required String sourcePort,
}) {
  if (r is! TypedRule) return null;
  final v0 = r.value.toLowerCase();
  // `,src` turns an IP rule to the connection's source; SRC-IP-CIDR and
  // SRC-PORT read the source too. Other source and inbound matchers
  // (SRC-GEOIP, IN-PORT, IN-NAME, IN-USER, …) cannot be judged here.
  if (r.src) {
    return switch (r.action) {
      RuleAction.IP_CIDR ||
      RuleAction.IP_CIDR6 => sourceIP.isEmpty ? null : _inCidr(sourceIP, v0),
      _ => null,
    };
  }
  if (r.action == RuleAction.SRC_IP_CIDR) {
    return sourceIP.isEmpty ? null : _inCidr(sourceIP, v0);
  }
  if (r.action == RuleAction.SRC_PORT) return _inPorts(sourcePort, v0);
  final h = host.toLowerCase();
  final v = r.value.toLowerCase();
  final address = ip.isNotEmpty ? ip : host;
  return switch (r.action) {
    RuleAction.MATCH => true,
    RuleAction.DOMAIN => h.isNotEmpty && h == v,
    RuleAction.DOMAIN_SUFFIX => h.isNotEmpty && (h == v || h.endsWith('.$v')),
    RuleAction.DOMAIN_KEYWORD => h.isNotEmpty && h.contains(v),
    RuleAction.IP_CIDR || RuleAction.IP_CIDR6 => _inCidr(address, v),
    RuleAction.PROCESS_NAME => process.isNotEmpty && process == r.value,
    RuleAction.DST_PORT => _inPorts(port, v),
    RuleAction.IN_TYPE => _inTypes(inbound, v),
    RuleAction.GEOIP when v == 'private' || v == 'lan' =>
      InternetAddress.tryParse(address) == null
          ? null
          : !shouldLookUpCountryCode(address),
    _ => null,
  };
}

/// Whether [info] is the core's own connection (DNS over HTTPS, a list or
/// a subscription it fetches): no app's, so a rule for its address would
/// only cut the core off.
bool isCoreOwn(TrackerInfo info) =>
    info.metadata.type.toLowerCase() == 'inner' ||
    (info.rule.replaceAll('-', '').toUpperCase() == 'INTYPE' &&
        info.rulePayload.toUpperCase() == 'INNER');

// As the core reads IN-TYPE (rules/common/in_type.go): «/»-separated
// types, case-insensitive, SOCKS meaning both SOCKS4 and SOCKS5 (a mixed
// port hands its SOCKS clients to those). INNER is the core's own traffic
// (rule providers, DoH), never an app's; other inbounds match when the
// connection's is known.
bool? _inTypes(String inbound, String spec) {
  final types = {
    for (final t in spec.split('/'))
      if (t.trim() == 'socks') ...['socks4', 'socks5'] else t.trim(),
  };
  if (types.every((t) => t == 'inner')) return false;
  if (inbound.isEmpty) return null;
  return types.contains(inbound.toLowerCase());
}

bool? _inPorts(String port, String spec) {
  final p = int.tryParse(port);
  if (p == null) return null;
  for (final part in spec.split(RegExp('[/,]'))) {
    final range = part.split('-');
    final lo = int.tryParse(range.first);
    final hi = int.tryParse(range.last);
    if (lo == null || hi == null) return null;
    if (p >= lo && p <= hi) return true;
  }
  return false;
}

bool _inCidr(String address, String cidr) {
  final ip = InternetAddress.tryParse(address);
  final slash = cidr.indexOf('/');
  final net = InternetAddress.tryParse(
    slash == -1 ? cidr : cidr.substring(0, slash),
  );
  if (ip == null || net == null || ip.type != net.type) return false;
  final a = ip.rawAddress, b = net.rawAddress;
  final bits = slash == -1
      ? a.length * 8
      : int.tryParse(cidr.substring(slash + 1)) ?? -1;
  if (bits < 0 || bits > a.length * 8) return false;
  for (var i = 0; i < bits; i++) {
    final mask = 0x80 >> (i % 8);
    if ((a[i ~/ 8] & mask) != (b[i ~/ 8] & mask)) return false;
  }
  return true;
}

/// 198.18.0.0/15: the stand-in addresses mihomo hands out in fake-ip mode.
bool isFakeIp(String address) {
  final parsed = InternetAddress.tryParse(address);
  if (parsed == null || parsed.type != InternetAddressType.IPv4) return false;
  final b = parsed.rawAddress;
  return b[0] == 198 && (b[1] == 18 || b[1] == 19);
}

/// Milliseconds split into hours, minutes and seconds.
({int h, int m, int s}) splitDuration(int ms) {
  final d = Duration(milliseconds: ms);
  return (h: d.inHours, m: d.inMinutes % 60, s: d.inSeconds % 60);
}

/// Bytes as «1.6 KB».
String bytesText(num bytes) => bytes.traffic.show;
