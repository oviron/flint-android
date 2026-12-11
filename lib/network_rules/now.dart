// What network rules are doing right now, in the shape the UI draws: the
// network, the rule that matched, what it wants, and whether a manual change
// holds it off until the network changes.

import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/plugin.dart';

export 'engine.dart';

/// Whether [NetworkRulesNow.decision] is known: the service reported it or
/// its engine previewed it. Until then it is only the leave-as-is default.
enum NetworkRulesAnswer {
  known,

  /// The engine has been asked and has not answered yet.
  waiting,

  /// There was no engine to ask, or it failed.
  unavailable,
}

class NetworkRulesNow {
  /// The master switch.
  final bool enabled;

  final NetworkSnapshot snapshot;

  /// What the rules want on this network. While [manualOverride] is set it is
  /// not applied.
  final NetworkDecision decision;

  /// The rule that matched; null when the default action applies.
  final NetworkRule? rule;

  /// 1-based position of [rule] in [rankNetworkRules], the order the rules
  /// are evaluated and listed in.
  final int? ruleNumber;

  final NetworkManualOverride? manualOverride;

  /// On a Wi-Fi whose name is unknown because location access is missing, so
  /// rules for a named network cannot match.
  final bool needsLocationPermission;

  final NetworkRulesAnswer answer;

  const NetworkRulesNow({
    required this.enabled,
    required this.snapshot,
    required this.decision,
    this.rule,
    this.ruleNumber,
    this.manualOverride,
    this.needsLocationPermission = false,
    this.answer = NetworkRulesAnswer.known,
  });

  /// "Manual until the network changes", with "Resume automation" offered.
  bool get isManual => manualOverride != null;
}

/// Builds [NetworkRulesNow]. The resident service's [reported] status is the
/// truth for the network, the decision, the matched rule and the override;
/// until it reports, its engine's [preview] for [snapshot] stands in, and
/// before that, or when the preview [failed], nothing is decided. The rule's
/// number is its place in the engine's order, which the preview carries.
NetworkRulesNow describeNetworkRulesNow({
  required bool enabled,
  required List<NetworkRule> rules,
  required NetworkSnapshot snapshot,
  NetworkRuleStatus? reported,
  NetworkRulePreview? preview,
  bool failed = false,
  required bool locationGranted,
}) {
  if (!enabled) {
    return NetworkRulesNow(
      enabled: false,
      snapshot: reported?.snapshot ?? snapshot,
      decision: NetworkDecision.leaveAsIs,
    );
  }
  final ordered = [
    for (final (:rule, tier: _) in rankNetworkRules(rules, preview?.order))
      rule,
  ];
  final NetworkSnapshot current;
  final NetworkDecision decision;
  final int? ruleId;
  if (reported != null) {
    current = reported.snapshot;
    decision = reported.decision;
    ruleId = reported.ruleId;
  } else {
    current = snapshot;
    decision = preview?.decision ?? NetworkDecision.leaveAsIs;
    ruleId = preview?.ruleId;
  }
  final index = ordered.indexWhere((r) => r.id == ruleId);
  final rule = index < 0 ? null : ordered[index];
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
    answer: reported != null || preview != null
        ? NetworkRulesAnswer.known
        : failed
        ? NetworkRulesAnswer.unavailable
        : NetworkRulesAnswer.waiting,
  );
}
