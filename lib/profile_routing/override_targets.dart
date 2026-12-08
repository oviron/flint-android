/// The target an override rule stores for «Через VPN». It is resolved to the
/// profile's exit group each time the config is built, so the rule follows
/// a subscription that renames or replaces its groups.
const overrideVpnTarget = '@VPN';

/// The exit group of a built config: the group a single-`MATCH` scenario
/// sends everything to, else the first visible group, else the first group;
/// null when the config has no groups. Mirrors the routing model's reading.
String? exitGroupOfConfig(Map<dynamic, dynamic> config) {
  final groups = [
    for (final g in config['proxy-groups'] as List? ?? const [])
      if (g is Map && g['name'] is String) g,
  ];
  if (groups.isEmpty) return null;
  final names = {for (final g in groups) g['name'] as String};
  final subRules = config['sub-rules'];
  if (subRules is Map) {
    for (final body in subRules.values) {
      if (body is! List || body.length != 1) continue;
      final parts = body.single.toString().split(',');
      if (parts.length == 2 &&
          parts.first.trim() == 'MATCH' &&
          names.contains(parts.last.trim())) {
        return parts.last.trim();
      }
    }
  }
  final visible = groups.where((g) => g['hidden'] != true);
  return (visible.isNotEmpty ? visible.first : groups.first)['name'] as String;
}
