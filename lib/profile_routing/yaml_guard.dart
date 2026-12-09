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
T writingSection<T>(String yaml, String section, T Function() write) {
  try {
    return write();
  } on ProfileRulesWriteException {
    rethrow;
  } catch (_) {
    final anchored = _anchoredSections(yaml);
    throw YamlSectionException(
      anchored.isEmpty || anchored.contains(section) ? section : anchored.first,
      anchors: anchored.isNotEmpty,
    );
  }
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
/// one of those with no value after it ([empty]); null when there is none. A value typed without quotes after a `!` is read as a
/// tag: `password: !abc` and `password: !!abc` come to an empty password, in
/// the core too, and what was typed is lost without a word.
({int line, bool empty})? yamlTagProblem(String text) {
  final YamlNode root;
  try {
    // This parser knows the long forms of the core tags only short.
    root = loadYamlNode(
      text.replaceAllMapped(_longCoreTag, (tag) => '!!${tag[1]}'),
    );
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
  }
  ({int line, bool empty})? find(YamlNode node) {
    final line = node.span.start.line + 1;
    switch (_tagOf(node.span.text)) {
      case (core: false, value: _):
        return (line: line, empty: false);
      // `password: !!str` is an empty password: as lost as `!abc`.
      case (core: true, value: false):
        return (line: line, empty: true);
      default:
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

final _tag = RegExp(r'^!(?:!([\w-]*))?');

const _coreTags = {'str', 'int', 'float', 'bool', 'null', 'seq', 'map'};

final _longCoreTag = RegExp('!<tag:yaml\\.org,2002:(${_coreTags.join('|')})>');

// The tag the node written as [source] starts with: whether it is one of the
// core schema, and whether a value follows it; null without a tag. `!!null`
// needs none.
({bool core, bool value})? _tagOf(String source) {
  final tag = _tag.matchAsPrefix(source);
  if (tag == null) return null;
  final name = tag[1];
  return (
    core: _coreTags.contains(name),
    value: name == 'null' || source.substring(tag.end).trim().isNotEmpty,
  );
}
