// The order network rules are checked in and the decision they come to. The
// resident Kotlin engine (NetworkRulesEngine.kt) alone evaluates and orders
// them; before the service reports, and for the order, the app asks that
// engine through NetworkRulesPlugin.preview rather than keeping a copy of it.

import 'model.dart';

export 'model.dart';

/// Final outcome the actuator applies: start the VPN, stop it, or do nothing.
enum NetworkDecision { start, stop, leaveAsIs }

/// A rule's place as the engine ranks it: the more specific [tier] first,
/// so an exact SSID beats a generic network; within a tier, the priority.
typedef NetworkRuleRank = ({int id, int tier});

/// A rule as the list shows it, with its [tier]; null while the engine has
/// not ranked it.
typedef RankedNetworkRule = ({NetworkRule rule, int? tier});

/// [rules] in the order the engine checks them ([order], from its preview):
/// the app keeps no order of its own. Until the engine has answered, and for
/// a rule added since, the rest follow in the order they are stored,
/// unranked.
List<RankedNetworkRule> rankNetworkRules(
  List<NetworkRule> rules,
  List<NetworkRuleRank>? order,
) {
  final unranked = {for (final rule in rules) rule.id: rule};
  return [
    for (final (:id, :tier) in order ?? const <NetworkRuleRank>[])
      if (unranked.remove(id) case final rule?) (rule: rule, tier: tier),
    for (final rule in rules)
      if (unranked.containsKey(rule.id)) (rule: rule, tier: null),
  ];
}
