import 'dart:collection';

import 'package:yaml/yaml.dart';

class ProfileRulesWriteException implements Exception {
  final String message;

  const ProfileRulesWriteException(this.message);

  @override
  String toString() => 'ProfileRulesWriteException: $message';
}

/// The profile file could not be changed in [section], a top-level key; with
/// [anchors], for the YAML anchors in it. Its [message] holds nothing of the
/// file, and names the two wherever a refusal is passed on as text: [of]
/// reads them back.
class YamlSectionException extends ProfileRulesWriteException {
  final String section;
  final bool anchors;

  const YamlSectionException._(
    super.message,
    this.section, {
    required this.anchors,
  });

  factory YamlSectionException(String section, {required bool anchors}) =>
      YamlSectionException._(
        '${anchors ? _anchors : _other}$section',
        section,
        anchors: anchors,
      );

  static const _anchors = 'YAML section with anchors: ';
  static const _other = 'YAML section not written: ';

  static YamlSectionException? of(String? error) {
    if (error == null) return null;
    for (final prefix in const [_anchors, _other]) {
      if (!error.startsWith(prefix)) continue;
      return YamlSectionException(
        error.substring(prefix.length),
        anchors: prefix == _anchors,
      );
    }
    return null;
  }
}

/// Runs [write], a change of [section] of the file [yaml]. What yaml_edit
/// throws holds the file, keys and all, in its text: none of it gets out.
/// Only what a file of an unexpected shape raises is turned into a
/// refusal: yaml_edit's parse, path, alias and self-check errors, and a
/// cast of a node that is not what the edit expects. Any other error is a
/// mistake of the app and goes on as it is.
T writingSection<T>(String yaml, String section, T Function() write) {
  Never refuse() {
    final anchored = _anchoredSections(yaml);
    throw YamlSectionException(
      anchored.isEmpty || anchored.contains(section) ? section : anchored.first,
      anchors: anchored.isNotEmpty,
    );
  }

  try {
    return write();
  } on ProfileRulesWriteException {
    rethrow;
  } on FormatException {
    // YamlException and yaml_edit's AliasException among them.
    refuse();
  } on ArgumentError {
    refuse();
  } on UnsupportedError {
    refuse();
  } on AssertionError {
    refuse();
  } on TypeError {
    refuse();
  }
}

/// [patched], which yaml_edit made of [original], with a plain `/` where
/// yaml_edit wrote `\/` in double quotes, which the core's YAML parser
/// refuses; lines [original] already had are left exactly as they were.
String unescapeNewSlashes(String original, String patched) {
  if (!patched.contains(r'\/')) return patched;
  final had = original.split('\n').toSet();
  return [
    for (final line in patched.split('\n'))
      had.contains(line) ? line : line.replaceAll(r'\/', '/'),
  ].join('\n');
}

final _anchor = RegExp(r'(?:[:?-]\s+|[\[{]\s*|,\s+)[&*][^\s,\[\]{}]');

// The top-level keys whose text has an anchor or an alias, in file order.
List<String> _anchoredSections(String yaml) {
  final YamlNode root;
  try {
    root = loadYamlNode(yaml);
  } on YamlException {
    return const [];
  }
  if (root is! YamlMap) return const [];
  final keys = [
    for (final key in root.nodes.keys.cast<YamlNode>())
      (name: '${key.value}', at: key.span.start.offset),
  ]..sort((a, b) => a.at - b.at);
  return [
    for (final (i, key) in keys.indexed)
      if (_anchor.hasMatch(
        yaml.substring(
          key.at,
          i + 1 < keys.length ? keys[i + 1].at : yaml.length,
        ),
      ))
        key.name,
  ];
}

/// Where and how [error] broke, without its message, which may quote a value:
/// a password that begins with `!` is an «undefined tag».
String yamlErrorText(YamlException error) {
  final what = [
    for (final (start, text) in const [
      ('Undefined tag', 'unknown tag'),
      ('Undefined alias', 'unknown alias'),
      ('Duplicate mapping key', 'duplicate key'),
    ])
      if (error.message.startsWith(start)) text,
  ].firstOrNull;
  final at = error.span?.start;
  return [
    'YAML ${what ?? 'syntax error'}',
    if (at != null) 'line ${at.line + 1}, column ${at.column + 1}',
  ].join(', ');
}

/// The first node in [text] that carries a tag other than those of the YAML
/// core schema (`!!str`, `!!int` and the like, which the core reads too), or
/// a scalar with one of those and no value of its own ([empty]); null when
/// there is none. A value typed without quotes after a `!` is read as a tag:
/// `password: !abc`, `password: !!abc` and `password: !!str` all come to an
/// empty password, in the core too, and what was typed is lost without a
/// word. Anchors and aliases change nothing of that. [line] is null when the
/// parser itself broke on the text, which then cannot be checked.
({int? line, bool empty})? yamlTagProblem(String text) {
  final YamlNode root;
  try {
    root = loadYamlNode(withShortCoreTags(text));
  } on YamlException catch (e) {
    // A tag the parser does not know, or one that does not fit its value.
    final tag = const [
      'Undefined tag',
      'Invalid tag',
      'Invalid null scalar',
      'Invalid bool scalar',
      'Invalid int scalar',
      'Invalid float scalar',
    ].any(e.message.startsWith);
    return tag ? (line: (e.span?.start.line ?? 0) + 1, empty: false) : null;
  } on Object {
    // package:yaml fails on some tagged empty values (`!!int`) with a
    // RangeError of its own, which tells no place: the first such tag does.
    final lines = text.split('\n');
    final at = lines.indexWhere(_emptyCoreTag.hasMatch);
    return at == -1 ? (line: null, empty: false) : (line: at + 1, empty: true);
  }
  // An alias is the node it names, so a node can be reached more than once;
  // each is looked at once.
  final seen = HashSet<YamlNode>.identity();
  ({int? line, bool empty})? find(YamlNode node) {
    if (!seen.add(node)) return null;
    final line = node.span.start.line + 1;
    final (:tag, :value) = _properties(node.span.text);
    if (tag != null) {
      final name = _coreTag.matchAsPrefix(tag)?[1];
      if (!_coreTags.contains(name)) return (line: line, empty: false);
      // A quoted or block value is there even when it is empty; `!!null`
      // means nothing.
      if (node is YamlScalar &&
          node.style == ScalarStyle.PLAIN &&
          value.isEmpty &&
          name != 'null') {
        return (line: line, empty: true);
      }
    }
    final children = switch (node) {
      YamlMap(:final nodes) => [
        for (final e in nodes.entries) ...[e.key as YamlNode, e.value],
      ],
      YamlList(:final nodes) => nodes,
      _ => const <YamlNode>[],
    };
    for (final child in children) {
      if (find(child) case final problem?) return problem;
    }
    return null;
  }

  return find(root);
}

// A core tag with no value after it on its line: before its end, a comment,
// or the end of a flow collection.
final _emptyCoreTag = RegExp(
  r'(?:^|[\s\[{,])!!(?:int|float|bool|null|str)\s*(?:$|#|[,\]}])',
);

const _coreTags = {'str', 'int', 'float', 'bool', 'null', 'seq', 'map'};

/// [text] with the long forms of the core tags (`!<tag:yaml.org,2002:str>`)
/// written short (`!!str`), as package:yaml reads only those; line by line as
/// it was.
String withShortCoreTags(String text) =>
    text.replaceAllMapped(_longCoreTag, (tag) => '!!${tag[1]}');

final _longCoreTag = RegExp('!<tag:yaml\\.org,2002:(${_coreTags.join('|')})>');

final _coreTag = RegExp(r'!!([\w-]+)$');

// The properties a node written as [source] starts with, as the grammar has
// them: a tag and an anchor, either first, apart by spaces, line breaks or
// comments. What follows them is its [value] as written.
({String? tag, String value}) _properties(String source) {
  var at = 0;
  String? tag;
  bool space(int i) => ' \t\r\n'.contains(source[i]);
  // Where the token from [start] ends: at a space or a flow indicator; a
  // verbatim tag (`!<…>`) at its `>`.
  int end(int start) {
    if (source.startsWith('!<', start)) {
      final close = source.indexOf('>', start);
      return close == -1 ? source.length : close + 1;
    }
    var i = start;
    while (i < source.length && !space(i) && !',[]{}'.contains(source[i])) {
      i++;
    }
    return i;
  }

  while (true) {
    while (at < source.length) {
      if (space(at)) {
        at++;
      } else if (source[at] == '#' && (at == 0 || space(at - 1))) {
        final eol = source.indexOf('\n', at);
        at = eol == -1 ? source.length : eol;
      } else {
        break;
      }
    }
    if (at >= source.length || !'!&'.contains(source[at])) break;
    final next = end(at);
    if (source[at] == '!') tag = source.substring(at, next);
    at = next;
  }
  return (tag: tag, value: source.substring(at).trim());
}
