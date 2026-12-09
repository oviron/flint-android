import 'dart:convert';
import 'dart:io';

import 'package:flint/common/error_text.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

const _secret = 's3cr3t-k3y';

/// What [run] throws.
Object _thrownBy(void Function() run) {
  try {
    run();
  } catch (e) {
    return e;
  }
  throw StateError('nothing was thrown');
}

void main() {
  final errors = <String, Object>{
    'YAML that does not parse': _thrownBy(
      () => loadYaml('proxies:\n  - {password: $_secret, name: "a}\n'),
    ),
    'YAML with an unknown alias': _thrownBy(
      () => loadYaml('password: $_secret\nname: *$_secret\n'),
    ),
    'an edit yaml_edit cannot make': _thrownBy(
      () => YamlEditor(
        'a: &a {password: $_secret}\nb: *a\n',
      ).update(['a'], {'password': 1}),
    ),
    'a path that is not there': _thrownBy(
      () =>
          YamlEditor('a: {password: $_secret}\n').update(['a', 'b', 'c'], 'd'),
    ),
    'an edit inside an alias': _thrownBy(
      () => YamlEditor(
        'a: &a {password: $_secret}\nb: *a\n',
      ).update(['b', 'password'], 1),
    ),
    'JSON that does not parse': _thrownBy(
      () => jsonDecode('{"password": "$_secret", }'),
    ),
    'a value JSON cannot hold': _thrownBy(
      () => jsonEncode({'a': _Holder('password: $_secret')}),
    ),
    'a link that is not one': _thrownBy(
      () => Uri.parse('vless://$_secret@example.com:port'),
    ),
    'a bad argument': ArgumentError.value(_secret, 'password'),
    'an answer of a server': HttpException(
      'Connection closed',
      uri: Uri.parse('https://example.com/$_secret'),
    ),
    'a method that is not there': _thrownBy(
      () => (jsonDecode('{"password": "$_secret"}') as dynamic).missing(),
    ),
  };
  for (final MapEntry(key: name, value: error) in errors.entries) {
    test('$name tells nothing of what it was', () {
      final text = errorText(error);
      expect(text, isNotEmpty);
      expect(text, isNot(contains(_secret)), reason: '${error.runtimeType}');
    });
  }

  test('what the app itself says is told', () {
    expect(errorText('No servers'), 'No servers');
    expect(errorText(const ProfileRulesWriteException('why')), 'why');
    expect(errorText(Exception('why')), 'Exception: why');
    expect(
      errorText(_thrownBy(() => loadYaml('a: 1\nb: "'))),
      startsWith('YAML, line '),
    );
  });

  test('a refusal to write a section is read back from its text', () {
    for (final anchors in [true, false]) {
      final text = errorText(YamlSectionException('proxies', anchors: anchors));
      final read = YamlSectionException.of(text)!;
      expect((read.section, read.anchors), ('proxies', anchors));
    }
    expect(YamlSectionException.of('yaml: line 3: bad'), isNull);
    expect(YamlSectionException.of(null), isNull);
  });
}

class _Holder {
  final String text;

  _Holder(this.text);

  @override
  String toString() => text;
}
