// The order network rules are checked in and the decision they come to. The
// resident Kotlin engine (NetworkRulesEngine.kt) alone evaluates them; before
// the service reports, the app asks that engine through
// NetworkRulesPlugin.preview rather than keeping a copy of it.

import 'model.dart';

export 'model.dart';

/// Final outcome the actuator applies: start the VPN, stop it, or do nothing.
enum NetworkDecision { start, stop, leaveAsIs }

/// The rules in the order the engine evaluates them ([compareNetworkRules]):
/// the more specific rule first, so an exact SSID beats a generic network.
List<NetworkRule> orderNetworkRules(List<NetworkRule> rules) =>
    [...rules]..sort(compareNetworkRules);
