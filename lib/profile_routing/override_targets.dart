import 'package:flint/profile_routing/exit_group.dart';

/// The target an override rule stores for «Через VPN». It is resolved to the
/// profile's exit group each time the config is built, so the rule follows
/// a subscription that renames or replaces its groups.
const overrideVpnTarget = '@VPN';

/// Why a config is not built: Override rules send [rules] connections via
/// VPN and the config has no proxy group to send them to. Left out, they
/// would let that traffic fall to the rules below them, often straight past
/// the VPN.
class NoExitGroupException implements Exception {
  final int rules;

  const NoExitGroupException(this.rules);

  @override
  String toString() =>
      '$rules Override rule(s) send traffic via VPN, '
      'but the profile has no proxy group to send it to';
}

/// The exit group of a built config, read as the routing model reads a
/// profile ([exitGroupOf]); null when the config has no groups.
String? exitGroupOfConfig(Map<dynamic, dynamic> config) {
  final rules = [for (final r in config['rules'] as List? ?? const []) '$r'];
  final subRules = config['sub-rules'];
  return exitGroupOf(
    groups: [
      for (final g in config['proxy-groups'] as List? ?? const [])
        if (g is Map && g['name'] is String)
          (
            name: g['name'] as String,
            type: '${g['type'] ?? 'select'}',
            hidden: g['hidden'] == true,
          ),
    ],
    // The first MATCH ends the rules; lines below it are spares (UDP).
    matchTarget: rules.map(matchTargetOf).nonNulls.firstOrNull,
    scenarioTargets: [
      if (subRules is Map)
        for (final body in subRules.values)
          if (body is List && body.length == 1)
            ?matchTargetOf('${body.single}'),
    ],
  );
}
