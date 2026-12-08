import 'package:collection/collection.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

const _eq = DeepCollectionEquality();

/// Patches [yaml] with only the objects an edit changed, so every other
/// byte of the profile stays as it was.
///
/// [before] and [after] are the profile as the routing model writes it
/// before and after the edit; comparing the two (not the file with the
/// model's output) finds what the edit touched, so the model's own
/// normalisation of untouched objects never reaches the file. Only the
/// nodes (`proxies`), subscriptions (`proxy-providers`), groups
/// (`proxy-groups`) and lists (`rule-providers`) are taken from [after].
/// Rules are never rewritten from the model: a renamed node, group
/// ([renamed]) or list ([renamedLists]) is renamed in the rule lines that
/// name it, and the lines that use a deleted list ([removedLists]) go.
String patchProfile(
  String yaml, {
  required String before,
  required String after,
  Map<String, String> renamed = const {},
  Map<String, String> renamedLists = const {},
  Set<String> removedLists = const {},
}) {
  final was = _root(before);
  final now = _root(after);
  if (_root(yaml) == null || was == null || now == null) return after;
  final text = renamed.isEmpty && renamedLists.isEmpty && removedLists.isEmpty
      ? yaml
      : _patchRules(yaml, renamed, renamedLists, removedLists);
  final file = _root(text)!;
  final editor = YamlEditor(text);
  for (final section in const ['proxies', 'proxy-groups']) {
    _syncList(editor, file, section, was, now, renamed);
  }
  _syncMap(editor, file, 'proxy-providers', was, now, renamed);
  _syncMap(editor, file, 'rule-providers', was, now, renamedLists);
  return editor.toString();
}

YamlMap? _root(String text) {
  try {
    final doc = loadYaml(text);
    return doc is YamlMap ? doc : null;
  } on YamlException {
    return null;
  }
}

Map<String, Object?> _named(YamlMap root, String section) => {
  if (root[section] case final YamlList list)
    for (final item in list)
      if (item is YamlMap && item['name'] != null)
        '${item['name']}': yamlToDart(item),
};

Map<String, Object?> _keyed(YamlMap root, String section) => {
  if (root[section] case final YamlMap map)
    for (final e in map.entries) '${e.key}': yamlToDart(e.value),
};

// A list of named maps: removes, rewrites and inserts the entries whose
// value changed between [was] and [now]; the rest of the list is untouched.
void _syncList(
  YamlEditor editor,
  YamlMap file,
  String section,
  YamlMap was,
  YamlMap now,
  Map<String, String> renamed,
) {
  final before = {
    for (final e in _named(was, section).entries)
      renamed[e.key] ?? e.key: (from: e.key, value: e.value),
  };
  final after = _named(now, section);
  final order = after.keys.toList();
  // Names in the file, mirrored while editing so indices stay right.
  final names = [
    if (file[section] case final YamlList list)
      for (final item in list) item is YamlMap ? '${item['name']}' : null,
  ];
  if (file[section] is! YamlList) {
    if (after.isNotEmpty) editor.update([section], after.values.toList());
    return;
  }
  for (final e in before.entries) {
    if (after.containsKey(e.key)) continue;
    final at = names.indexOf(e.value.from);
    if (at == -1) continue;
    editor.remove([section, at]);
    names.removeAt(at);
  }
  for (var j = 0; j < order.length; j++) {
    final key = order[j];
    final was = before[key];
    if (was != null) {
      if (_eq.equals(was.value, after[key])) continue;
      final at = names.indexOf(was.from);
      if (at == -1) continue;
      editor.update([section, at], after[key]);
      names[at] = key;
      continue;
    }
    // New: after the entry that precedes it in [after], else first.
    final previous = j == 0 ? -1 : names.indexOf(order[j - 1]);
    final at = previous + 1;
    editor.insertIntoList([section], at, after[key]);
    names.insert(at, key);
  }
}

// A map of named values (providers): the same, by key.
void _syncMap(
  YamlEditor editor,
  YamlMap file,
  String section,
  YamlMap was,
  YamlMap now,
  Map<String, String> renamed,
) {
  final before = {
    for (final e in _keyed(was, section).entries)
      renamed[e.key] ?? e.key: (from: e.key, value: e.value),
  };
  final after = _keyed(now, section);
  if (file[section] is! YamlMap) {
    if (after.isNotEmpty) editor.update([section], after);
    return;
  }
  final present = {for (final k in (file[section] as YamlMap).keys) '$k'};
  for (final e in before.entries) {
    final from = e.value.from;
    if (after.containsKey(e.key) && from == e.key) continue;
    if (present.remove(from)) editor.remove([section, from]);
  }
  if (present.isEmpty && after.isEmpty) {
    editor.remove([section]);
    return;
  }
  for (final e in after.entries) {
    final was = before[e.key];
    if (was != null && was.from == e.key && _eq.equals(was.value, e.value)) {
      continue;
    }
    editor.update([section, e.key], e.value);
  }
}

// Renames what the edit renamed in the rule lines that name it, and drops
// the lines that use a deleted list. Works on the text, a line at a time:
// other lines, comments and quoting stay byte for byte.
String _patchRules(
  String yaml,
  Map<String, String> renamed,
  Map<String, String> renamedLists,
  Set<String> removedLists,
) {
  final root = _root(yaml)!;
  final edits = <({int start, int end, String text})>[];
  void patch(YamlList lines) {
    for (final node in lines.nodes) {
      if (node is! YamlScalar) continue;
      final rule = RoutingRule.parse('${node.value}');
      if (_usesList(rule, removedLists)) {
        edits.add(
          _removal(yaml, node, block: lines.style != CollectionStyle.FLOW),
        );
        continue;
      }
      final next = _rename(rule, renamed, renamedLists);
      if (next == null) continue;
      final start = node.span.start.offset;
      final end = node.span.end.offset;
      // Keeps the line's quoting (a flow list needs it for the commas).
      final quote = switch (yaml[start]) {
        '"' => '"',
        "'" => "'",
        _ => '',
      };
      edits.add((
        start: start,
        end: end,
        text: '$quote${next.serialize()}$quote',
      ));
    }
  }

  if (root['rules'] case final YamlList rules) patch(rules);
  if (root['sub-rules'] case final YamlMap subRules) {
    for (final body in subRules.values) {
      if (body case final YamlList lines) patch(lines);
    }
  }
  edits.sort((a, b) => b.start - a.start);
  var out = yaml;
  for (final e in edits) {
    out = out.replaceRange(e.start, e.end, e.text);
  }
  return out;
}

// The text to cut for a list item: its whole line in a block list, the
// item and one neighbouring comma in a flow list.
({int start, int end, String text}) _removal(
  String yaml,
  YamlScalar node, {
  required bool block,
}) {
  final from = node.span.start.offset;
  final to = node.span.end.offset;
  if (block) {
    final newline = yaml.indexOf('\n', to);
    return (
      start: yaml.lastIndexOf('\n', from) + 1,
      end: newline == -1 ? yaml.length : newline + 1,
      text: '',
    );
  }
  final after = RegExp(r'^\s*,\s*').firstMatch(yaml.substring(to));
  if (after != null) return (start: from, end: to + after.end, text: '');
  final before = RegExp(r',\s*$').firstMatch(yaml.substring(0, from));
  return (start: before?.start ?? from, end: to, text: '');
}

bool _usesList(RoutingRule rule, Set<String> lists) => switch (rule) {
  _ when lists.isEmpty => false,
  TypedRule(:final action, :final value) =>
    action == RuleAction.RULE_SET && lists.contains(value),
  SubRuleRoute(:final action, :final params) =>
    action == RuleAction.RULE_SET &&
        lists.contains(params.split(',').first.trim()),
  _ => false,
};

// The rule with renamed targets and lists, or null when nothing in it was
// renamed.
RoutingRule? _rename(
  RoutingRule rule,
  Map<String, String> renamed,
  Map<String, String> lists,
) {
  String? list(RuleAction action, String value) =>
      action == RuleAction.RULE_SET ? lists[value] : null;
  List<LogicalClause>? clauses(List<LogicalClause> cs) {
    var changed = false;
    final out = [
      for (final c in cs)
        if (list(c.action, c.params.split(',').first.trim()) case final to?)
          () {
            changed = true;
            return LogicalClause(
              action: c.action,
              params: [to, ...c.params.split(',').skip(1)].join(','),
            );
          }()
        else
          c,
    ];
    return changed ? out : null;
  }

  switch (rule) {
    case TypedRule():
      final value = list(rule.action, rule.value);
      final target = renamed[rule.target];
      if (value == null && target == null) return null;
      return rule.copyWith(value: value, target: target);
    case LogicalRule():
      final cs = clauses(rule.clauses);
      final target = renamed[rule.target];
      if (cs == null && target == null) return null;
      return rule.copyWith(clauses: cs, target: target);
    case SubRuleRoute():
      final head = rule.params.split(',').first.trim();
      final to = list(rule.action, head);
      if (to == null) return null;
      return SubRuleRoute(
        action: rule.action,
        params: [to, ...rule.params.split(',').skip(1)].join(','),
        subRuleName: rule.subRuleName,
      );
    default:
      return null;
  }
}
