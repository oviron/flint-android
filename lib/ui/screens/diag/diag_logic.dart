import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';

/// The four parts of Diagnostics.
enum DiagSegment { connections, history, dns, logs }

/// Where a connection went, read from its outbound: the first chain link is
/// the node the core finally used.
RouteKind? routeKindOf(TrackerInfo info) {
  if (info.chains.isEmpty) return null;
  final outbound = info.chains.first.toUpperCase();
  if (outbound == 'DIRECT') return RouteKind.direct;
  if (outbound.startsWith('REJECT')) return RouteKind.block;
  return RouteKind.vpn;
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

/// [rule] right below the leading safety carve-outs (LAN, loopback, the
/// server's own address), above app routes and every broader rule, so the
/// core, matching the first line that fits, takes it for this address.
List<RoutingRule> withRuleAfterSafety(
  List<RoutingRule> rules,
  RoutingRule rule,
) {
  var at = 0;
  while (at < rules.length && isSafetyRoutingRule(rules[at])) {
    at++;
  }
  return List.of(rules)..insert(at, rule);
}

/// Undoes [withRuleAfterSafety]: drops that one line, every other stays.
List<RoutingRule> withoutRule(List<RoutingRule> rules, RoutingRule rule) {
  final i = rules.indexOf(rule);
  return i == -1 ? rules : (List.of(rules)..removeAt(i));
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
String bytesText(num bytes) {
  final t = bytes.traffic;
  return '${t.value} ${t.unit}';
}
