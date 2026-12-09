// Pure rule engine: no IO, no platform calls, no logging. Mirrors the
// authoritative Kotlin engine; kept for in-app preview and unit tests.

import 'package:flint/enum/enum.dart';

import 'model.dart';

export 'model.dart';

/// Final outcome the actuator applies: start the VPN, stop it, or do nothing.
enum NetworkDecision { start, stop, leaveAsIs }

/// The rules in the order the engine evaluates them ([compareNetworkRules]):
/// the more specific rule first, so an exact SSID beats a generic network.
List<NetworkRule> orderNetworkRules(List<NetworkRule> rules) =>
    [...rules]..sort(compareNetworkRules);

// Empty conditions => no match (not "match everything"), so a half-edited rule
// cannot hijack the engine. Disabled rules are skipped. The first enabled rule
// in [orderNetworkRules] whose conditions hold (all of them, or any of them
// for [NetworkMatchMode.any]) wins.
NetworkRule? matchNetworkRule({
  required List<NetworkRule> rules,
  required NetworkSnapshot snapshot,
  int? activeProfileId,
}) {
  final ctx = NetworkMatchContext(
    snapshot: snapshot,
    activeProfileId: activeProfileId,
  );
  for (final rule in orderNetworkRules(rules)) {
    if (!rule.enabled) continue;
    if (rule.conditions.isEmpty) continue;
    final ok = rule.matchMode == NetworkMatchMode.any
        ? rule.conditions.any((c) => c.matches(ctx))
        : rule.conditions.every((c) => c.matches(ctx));
    if (ok) return rule;
  }
  return null;
}

NetworkAction? evaluate({
  required List<NetworkRule> rules,
  required NetworkSnapshot snapshot,
  int? activeProfileId,
}) => matchNetworkRule(
  rules: rules,
  snapshot: snapshot,
  activeProfileId: activeProfileId,
)?.action;

/// Resolve the snapshot to a final decision: with the master switch off
/// nothing is done; otherwise a matching rule wins, else [defaultAction] is the
/// baseline (leaveAsIs => do nothing, the sticky-safe default). Manual override
/// is layered on by the resident runtime.
NetworkDecision resolveNetworkDecision({
  bool enabled = true,
  required List<NetworkRule> rules,
  required NetworkSnapshot snapshot,
  required DefaultNetworkAction defaultAction,
  int? activeProfileId,
}) {
  if (!enabled) return NetworkDecision.leaveAsIs;
  return networkDecisionFor(
    evaluate(
      rules: rules,
      snapshot: snapshot,
      activeProfileId: activeProfileId,
    ),
    defaultAction,
  );
}

/// A rule's VPN action, or the default when no rule matched or the rule
/// leaves the VPN alone.
NetworkDecision networkDecisionFor(
  NetworkAction? matched,
  DefaultNetworkAction defaultAction,
) {
  switch (matched?.vpn) {
    case NetworkVpnMode.turnOn:
      return NetworkDecision.start;
    case NetworkVpnMode.turnOff:
      return NetworkDecision.stop;
    case NetworkVpnMode.leave:
    case null:
      switch (defaultAction) {
        case DefaultNetworkAction.turnOn:
          return NetworkDecision.start;
        case DefaultNetworkAction.turnOff:
          return NetworkDecision.stop;
        case DefaultNetworkAction.leaveAsIs:
          return NetworkDecision.leaveAsIs;
      }
  }
}
