import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';

/// A proxy group as far as choosing the exit goes.
typedef ExitCandidate = ({String name, String type, bool hidden});

/// The exit group: where «Через VPN» sends traffic. One reading for the
/// routing model and the config builder, in this order:
/// 1. the group the first `MATCH` points to (lines below it are spares);
/// 2. the group of the «all via VPN» scenario (a single `MATCH,<group>`);
/// 3. the first selector (`select`) group that is not hidden;
/// 4. the first group.
/// Null when there are no groups.
String? exitGroupOf({
  required List<ExitCandidate> groups,
  String? matchTarget,
  Iterable<String> scenarioTargets = const [],
}) {
  final names = {for (final g in groups) g.name};
  if (matchTarget != null && names.contains(matchTarget)) return matchTarget;
  for (final t in scenarioTargets) {
    if (names.contains(t)) return t;
  }
  for (final g in groups) {
    if (g.type == 'select' && !g.hidden) return g.name;
  }
  return groups.isEmpty ? null : groups.first.name;
}

/// The target of a `MATCH,<target>` rule line, or null for any other line.
String? matchTargetOf(String line) {
  final parts = splitRuleLine(line).fields;
  return parts.length >= 2 && ruleActionOf(parts.first) == RuleAction.MATCH
      ? parts[1]
      : null;
}
