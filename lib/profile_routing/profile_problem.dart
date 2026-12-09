import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/core_regex.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/profile_routing/profile_references.dart';

/// What keeps a config from starting, with the rule, name, node or list that
/// does. The core's quick check of a file sees none of it, only a start does.
sealed class ProfileProblem {
  const ProfileProblem();
}

class BadRule extends ProfileProblem {
  final String line;

  const BadRule(this.line);
}

class MissingName extends ProfileProblem {
  final String name;

  const MissingName(this.name);
}

class BadNode extends ProfileProblem {
  final String name;

  /// The key in the node, `reality-opts.public-key` for a nested one.
  final String key;
  final NodeProblem problem;

  const BadNode(this.name, this.key, this.problem);
}

class BadListKind extends ProfileProblem {
  final String list;
  final String section;

  const BadListKind(this.list, this.section);
}

class BadFilter extends ProfileProblem {
  /// The group or subscription.
  final String name;
  final String key;

  const BadFilter(this.name, this.key);
}

class Cycle extends ProfileProblem {
  /// The names around the circle, the first one again at the end.
  final List<String> names;

  const Cycle(this.names);
}

/// The first thing that keeps [config] from starting, or null.
ProfileProblem? firstProfileProblem(Map<dynamic, dynamic> config) {
  if (firstBadRule(config) case final line?) return BadRule(line);
  if (config['proxies'] case final List<Object?> proxies) {
    for (final p in proxies.whereType<Map<dynamic, dynamic>>()) {
      final found = storedNodeProblem(deepCopyMap(p));
      if (found != null) {
        return BadNode('${p['name'] ?? ''}', found.key, found.problem);
      }
    }
  }
  if (config['rule-providers'] case final Map<Object?, Object?> lists) {
    for (final MapEntry(:key, :value) in lists.entries) {
      if (value is! Map) continue;
      final kind = value['behavior']?.toString().toLowerCase();
      final section = listKindBlocker(config, '$key', kind);
      if (section != null) return BadListKind('$key', section);
    }
  }
  if (_badFilter(config) case final bad?) return bad;
  final missing = missingReferences(config);
  if (missing.isNotEmpty) return MissingName(missing.first);
  final cycle = firstCycle(config);
  return cycle == null ? null : Cycle(cycle);
}

BadFilter? _badFilter(Map<dynamic, dynamic> config) {
  final groups = config['proxy-groups'];
  final subscriptions = config['proxy-providers'];
  final owners = [
    if (groups is List)
      for (final g in groups)
        if (g is Map) (name: '${g['name']}', entry: g),
    if (subscriptions is Map)
      for (final MapEntry(:key, :value) in subscriptions.entries)
        if (value is Map) (name: '$key', entry: value),
  ];
  for (final (:name, :entry) in owners) {
    for (final key in const ['filter', 'exclude-filter']) {
      if (!isCoreFilter('${entry[key] ?? ''}')) return BadFilter(name, key);
    }
  }
  return null;
}

String profileProblemText(AppLocalizations l10n, ProfileProblem problem) =>
    switch (problem) {
      BadRule(:final line) => l10n.edBBadRule(line),
      MissingName(:final name) => l10n.edBMissingReference(name),
      BadNode(:final name, :final key, :final problem) => l10n.edBBadNode(
        key,
        name,
        nodeProblemText(l10n, problem),
      ),
      BadListKind(:final list, :final section) => l10n.edBBadListKind(
        list,
        sectionLabel(section),
      ),
      BadFilter(:final name, :final key) => l10n.edBBadFilter(key, name),
      Cycle(:final names) => l10n.edBCycle(names.join(' → ')),
    };

String nodeProblemText(AppLocalizations l10n, NodeProblem problem) =>
    switch (problem) {
      NodeProblem.required => l10n.edBErrRequired,
      NodeProblem.unsupported => l10n.edBErrUnsupported,
      NodeProblem.key => l10n.edBErrSsKey,
      NodeProblem.realityKey => l10n.edBErrRealityKey,
      NodeProblem.shortId => l10n.edBErrShortId,
    };

/// A top-level profile section as people know it: «DNS», «sniffer».
String sectionLabel(String section) => section == 'dns' ? 'DNS' : section;
