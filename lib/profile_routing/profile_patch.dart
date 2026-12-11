import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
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
/// name it. Throws [YamlSectionException] for a section it cannot write.
String patchProfile(
  String yaml, {
  required String before,
  required String after,
  Map<String, String> renamed = const {},
  Map<String, String> renamedLists = const {},
}) {
  // An empty file has nothing to keep.
  if (_blank(yaml)) return after;
  final was = _root(before);
  final now = _root(after);
  // A file that does not read as a map is not replaced with what the model
  // made of it: the person's text would be lost.
  if (_root(yaml) == null || was == null || now == null) {
    throw YamlSectionException(_touched(was, now), anchors: false);
  }
  var text = renamed.isEmpty && renamedLists.isEmpty
      ? yaml
      : _patchRules(yaml, renamed, renamedLists);
  // A renamed provider is renamed where it stands, its value, comments and
  // the others around it as written; its value is then synced as any.
  final keyed = <String, bool>{};
  for (final (section, renames) in [
    ('proxy-providers', renamed),
    ('rule-providers', renamedLists),
  ]) {
    final next = _renameKeys(text, section, renames);
    keyed[section] = next != null;
    text = next ?? text;
  }
  // A rename inside quotes may leave text that does not parse.
  final file = _root(text);
  if (file == null) throw YamlSectionException('rules', anchors: false);
  final editor = YamlEditor(text);
  void write(String section, void Function() sync) =>
      writingSection(text, section, sync);
  for (final section in const ['proxies', 'proxy-groups']) {
    write(section, () => _syncList(editor, file, section, was, now, renamed));
  }
  for (final (section, renames) in [
    ('proxy-providers', renamed),
    ('rule-providers', renamedLists),
  ]) {
    write(
      section,
      () => _syncMap(
        editor,
        file,
        section,
        was,
        now,
        renames,
        renamedInFile: keyed[section]!,
      ),
    );
  }
  return unescapeNewSlashes(text, editor.toString());
}

// [yaml] with the keys of [section] that [renames] names renamed in place,
// or null when there is nothing to rename or a key is not plainly there.
String? _renameKeys(String yaml, String section, Map<String, String> renames) {
  if (renames.isEmpty) return null;
  final map = _root(yaml)?.nodes[section];
  if (map is! YamlMap) return null;
  final spans = <({int start, int end, String to})>[];
  for (final key in map.nodes.keys) {
    if (key is! YamlScalar) return null;
    final to = renames['${key.value}'];
    if (to == null) continue;
    spans.add((start: key.span.start.offset, end: key.span.end.offset, to: to));
  }
  if (spans.length != renames.keys.where(map.containsKey).length) return null;
  if (spans.isEmpty) return null;
  var out = yaml;
  for (final s in spans..sort((a, b) => b.start - a.start)) {
    out = out.replaceRange(s.start, s.end, _yamlKey(s.to));
  }
  final read = _root(out)?[section];
  return read is YamlMap && spans.every((s) => read.containsKey(s.to))
      ? out
      : null;
}

// [name] as a key: plain when YAML reads it back as written, else quoted.
String _yamlKey(String name) {
  try {
    final read = loadYaml('$name: 0');
    if (read is YamlMap && read.length == 1 && read.keys.single == name) {
      return name;
    }
  } on YamlException {
    // Quoted below.
  }
  return jsonEncode(name);
}

const _sections = [
  'proxies',
  'proxy-groups',
  'proxy-providers',
  'rule-providers',
];

bool _blank(String text) {
  try {
    return loadYaml(text) == null;
  } on YamlException {
    return false;
  }
}

// The first section the edit changes, to name in a refusal.
String _touched(YamlMap? was, YamlMap? now) => _sections.firstWhere(
  (s) => !_eq.equals(yamlToDart(was?[s]), yamlToDart(now?[s])),
  orElse: () => _sections.first,
);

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

// A map of named values (providers): the same, by key; of a value that
// changed, only the keys that did are written. [renamedInFile]: the file has
// the new keys already ([_renameKeys]).
void _syncMap(
  YamlEditor editor,
  YamlMap file,
  String section,
  YamlMap was,
  YamlMap now,
  Map<String, String> renamed, {
  required bool renamedInFile,
}) {
  final before = {
    for (final e in _keyed(was, section).entries)
      renamed[e.key] ?? e.key: (
        from: renamedInFile ? renamed[e.key] ?? e.key : e.key,
        value: e.value,
      ),
  };
  final after = _keyed(now, section);
  if (file[section] is! YamlMap) {
    if (after.isNotEmpty) editor.update([section], after);
    return;
  }
  final present = {for (final k in (file[section] as YamlMap).keys) '$k'};
  var removed = false;
  for (final e in before.entries) {
    final from = e.value.from;
    if (after.containsKey(e.key) && from == e.key) continue;
    if (present.remove(from)) {
      editor.remove([section, from]);
      removed = true;
    }
  }
  // A section goes only when this edit removed its last entry.
  if (removed && present.isEmpty && after.isEmpty) {
    editor.remove([section]);
    return;
  }
  for (final e in after.entries) {
    final was = before[e.key];
    if (was != null && was.from == e.key && _eq.equals(was.value, e.value)) {
      continue;
    }
    final entry = (file[section] as YamlMap)[e.key];
    if ((was?.value, e.value) case (
      final Map<dynamic, dynamic> from,
      final Map<dynamic, dynamic> to,
    ) when was!.from == e.key && entry is YamlMap) {
      for (final k in from.keys) {
        if (!to.containsKey(k) && entry.containsKey(k)) {
          editor.remove([section, e.key, k]);
        }
      }
      for (final k in to.keys) {
        if (from.containsKey(k) && _eq.equals(from[k], to[k])) continue;
        editor.update([section, e.key, k], to[k]);
      }
      continue;
    }
    editor.update([section, e.key], e.value);
  }
}

// Renames what the edit renamed in the rule lines that name it. Works on
// the text: in a block list a
// line at a time, changing only the renamed name inside it; a flow list
// that changes is written again from its own items. Other lines, comments
// and quoting stay byte for byte.
String _patchRules(
  String yaml,
  Map<String, String> renamed,
  Map<String, String> renamedLists,
) {
  final root = _root(yaml)!;
  // A set: scenarios may share their lines through a YAML anchor.
  final edits = <({int start, int end, String text})>{};

  // The item's new text, or null when it is unchanged.
  String? change(YamlScalar node) {
    final line = '${node.value}';
    final next = _renameLine(line, renamed, renamedLists);
    if (next == null) return null;
    final raw = yaml.substring(node.span.start.offset, node.span.end.offset);
    final quote = raw.startsWith('"')
        ? '"'
        : raw.startsWith("'")
        ? "'"
        : '';
    return '$quote$next$quote';
  }

  void patch(YamlList lines) {
    final items = [for (final n in lines.nodes) n];
    final changes = [for (final n in items) n is YamlScalar ? change(n) : null];
    if (changes.every((c) => c == null)) return;
    if (lines.style == CollectionStyle.FLOW) {
      final all = [
        for (var k = 0; k < items.length; k++)
          changes[k] ??
              yaml.substring(
                items[k].span.start.offset,
                items[k].span.end.offset,
              ),
      ];
      edits.add((
        start: lines.span.start.offset,
        end: lines.span.end.offset,
        text: '[${all.join(', ')}]',
      ));
      return;
    }
    for (var k = 0; k < items.length; k++) {
      final text = changes[k];
      if (text == null) continue;
      edits.add((
        start: items[k].span.start.offset,
        end: items[k].span.end.offset,
        text: text,
      ));
    }
  }

  if (root['rules'] case final YamlList rules) patch(rules);
  if (root['sub-rules'] case final YamlMap subRules) {
    for (final body in subRules.values) {
      if (body case final YamlList lines) patch(lines);
    }
  }
  var out = yaml;
  for (final e in edits.sorted((a, b) => b.start - a.start)) {
    out = out.replaceRange(e.start, e.end, e.text);
  }
  return out;
}

/// [line] as a rename leaves it ([patchProfile]): the node or group in
/// [renamed] and the list in [lists] it names take their new names.
String renamedRuleLine(
  String line,
  Map<String, String> renamed,
  Map<String, String> lists,
) => _renameLine(line, renamed, lists) ?? line;

// [line] with the renamed target or list changed in place (spacing around
// commas kept, as the core trims it), or null when nothing in it is renamed.
// Fields are found with the shared rule parser; a list inside a composite
// or a sub-rule condition is renamed through the rule codec.
String? _renameLine(
  String line,
  Map<String, String> renamed,
  Map<String, String> lists,
) {
  final parsed = ParsedRule.parseString(line);
  final fields = line.split(',');
  var changed = false;

  // The last field equal to [from], options aside, takes [to].
  bool replace(String from, String to, {bool last = true}) {
    final range = [for (var k = 0; k < fields.length; k++) k];
    for (final k in last ? range.reversed : range) {
      if (k == 0) continue;
      final field = fields[k].trim();
      if (field != from) continue;
      fields[k] = fields[k].replaceFirst(from, to);
      return true;
    }
    return false;
  }

  if (renamed[parsed.ruleTarget] case final to?) {
    changed = replace(parsed.ruleTarget!, to) || changed;
  }
  if (parsed.ruleAction == RuleAction.RULE_SET) {
    if (lists[parsed.ruleProvider] case final to?) {
      changed = replace(parsed.ruleProvider!, to, last: false) || changed;
    }
  } else if (lists.isNotEmpty) {
    final rule = RoutingRule.parse(fields.join(','));
    if (_rename(rule, const {}, lists) case final next?) {
      return next.serialize();
    }
  }
  return changed ? fields.join(',') : null;
}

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
