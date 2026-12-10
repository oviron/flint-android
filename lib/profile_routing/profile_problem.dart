import 'package:flint/core/interface.dart';
import 'package:flint/l10n/l10n.dart';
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

/// The core did not answer whether it compiles a filter: it is not taken as
/// one it does.
class UncheckedFilter extends ProfileProblem {
  final String name;
  final String key;

  const UncheckedFilter(this.name, this.key);
}

class Cycle extends ProfileProblem {
  /// The names around the circle, the first one again at the end.
  final List<String> names;

  const Cycle(this.names);
}

/// The core's verdict on a group or subscription filter: '' when it
/// compiles it, else why not ([CoreController.validateFilter]).
typedef FilterCheck = Future<String> Function(String filter);

/// Everything that keeps [config] from starting, in the order a start
/// would meet it: rules, nodes, list kinds, filters ([checkFilter]), missing
/// names, a cycle. A save compares the whole set before and after, so a
/// problem the file had already neither blocks a fix nor hides a new one.
Future<List<ProfileProblem>> allProfileProblems(
  Map<dynamic, dynamic> config,
  FilterCheck checkFilter,
) async => [
  for (final line in badRules(config)) BadRule(line),
  if (config['proxies'] case final List<Object?> proxies)
    for (final p in proxies.whereType<Map<dynamic, dynamic>>())
      if (storedNodeProblem(deepCopyMap(p)) case final found?)
        BadNode('${p['name'] ?? ''}', found.key, found.problem),
  if (config['rule-providers'] case final Map<Object?, Object?> lists)
    for (final MapEntry(:key, :value) in lists.entries)
      if (value is Map)
        if (listKindBlocker(
              config,
              '$key',
              value['behavior']?.toString().toLowerCase(),
            )
            case final section?)
          BadListKind('$key', section),
  ...await _badFilters(config, checkFilter),
  for (final name in missingReferences(config)) MissingName(name),
  for (final cycle in allCycles(config)) Cycle(cycle),
];

/// The first thing that keeps [config] from starting, or null.
Future<ProfileProblem?> firstProfileProblem(
  Map<dynamic, dynamic> config,
  FilterCheck checkFilter,
) async => (await allProfileProblems(config, checkFilter)).firstOrNull;

// A bad filter of a group ends the core with a panic on start; only the
// core's own regexp2 tells which compile.
Future<List<ProfileProblem>> _badFilters(
  Map<dynamic, dynamic> config,
  FilterCheck checkFilter,
) async {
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
  final verdicts = <String, String>{};
  final out = <ProfileProblem>[];
  for (final (:name, :entry) in owners) {
    for (final key in const ['filter', 'exclude-filter']) {
      final filter = '${entry[key] ?? ''}';
      if (filter.isEmpty) continue;
      final verdict = verdicts[filter] ??= await checkFilter(filter);
      if (verdict == coreNoReply) {
        out.add(UncheckedFilter(name, key));
      } else if (verdict.isNotEmpty) {
        out.add(BadFilter(name, key));
      }
    }
  }
  return out;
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
      UncheckedFilter(:final name, :final key) => l10n.edBFilterUnchecked(
        key,
        name,
      ),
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
