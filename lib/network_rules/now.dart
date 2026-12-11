// What network rules are doing right now, in the shape the UI draws: the
// network, the rule that matched, what it wants, and whether a manual change
// holds it off until the network changes.

import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/plugin.dart';

export 'engine.dart';

class NetworkRulesNow {
  /// The master switch.
  final bool enabled;

  final NetworkSnapshot snapshot;

  /// What the rules want on this network. While [manualOverride] is set it is
  /// not applied.
  final NetworkDecision decision;

  /// The rule that matched; null when the default action applies.
  final NetworkRule? rule;

  /// 1-based position of [rule] in [orderNetworkRules], the order the rules
  /// are evaluated and listed in.
  final int? ruleNumber;

  final NetworkManualOverride? manualOverride;

  /// On a Wi-Fi whose name is unknown because location access is missing, so
  /// rules for a named network cannot match.
  final bool needsLocationPermission;

  const NetworkRulesNow({
    required this.enabled,
    required this.snapshot,
    required this.decision,
    this.rule,
    this.ruleNumber,
    this.manualOverride,
    this.needsLocationPermission = false,
  });

  /// "Manual until the network changes", with "Resume automation" offered.
  bool get isManual => manualOverride != null;
}

/// Builds [NetworkRulesNow]. The resident service's [reported] status is the
/// truth for the network, the decision, the matched rule and the override;
/// until it reports, its engine's [preview] for [snapshot] stands in, and
/// before that nothing is decided.
NetworkRulesNow describeNetworkRulesNow({
  required bool enabled,
  required List<NetworkRule> rules,
  required NetworkSnapshot snapshot,
  NetworkRuleStatus? reported,
  NetworkRulePreview? preview,
  required bool locationGranted,
}) {
  if (!enabled) {
    return NetworkRulesNow(
      enabled: false,
      snapshot: reported?.snapshot ?? snapshot,
      decision: NetworkDecision.leaveAsIs,
    );
  }
  final ordered = orderNetworkRules(rules);
  final NetworkSnapshot current;
  final NetworkDecision decision;
  final NetworkRule? rule;
  if (reported != null) {
    current = reported.snapshot;
    decision = reported.decision;
    rule = ordered.where((r) => r.id == reported.ruleId).firstOrNull;
  } else {
    current = snapshot;
    decision = preview?.decision ?? NetworkDecision.leaveAsIs;
    rule = ordered.where((r) => r.id == preview?.ruleId).firstOrNull;
  }
  final index = rule == null ? -1 : ordered.indexOf(rule);
  return NetworkRulesNow(
    enabled: true,
    snapshot: current,
    decision: decision,
    rule: rule,
    ruleNumber: index < 0 ? null : index + 1,
    manualOverride: reported?.manualOverride,
    needsLocationPermission:
        current.type == NetworkType.wifi &&
        current.ssid == null &&
        !locationGranted,
  );
}
