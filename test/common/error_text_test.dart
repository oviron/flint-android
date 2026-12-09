import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/common/redact.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flutter/foundation.dart';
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
    'a value taken for a tag': _thrownBy(
      () => loadYaml('name: a\npassword: !!$_secret\n'),
    ),
    'a header with a token': const FormatException(
      'Invalid HTTP header field value: "$_secret\\"$_secret"',
    ),
    'a request that broke off': DioException(
      requestOptions: RequestOptions(path: 'https://example.com/$_secret'),
      error: HttpException(
        'Connection closed',
        uri: Uri.parse('https://example.com/sub/$_secret'),
      ),
      message: 'https://example.com/$_secret',
    ),
    'a request with a bad address': DioException(
      requestOptions: RequestOptions(path: 'https://example.com/$_secret'),
      error: _thrownBy(() => Uri.parse('https://[$_secret')),
    ),
    'a request the core made': 'Get "https://u:$_secret@example.com": EOF',
    'another kind of error': Exception(
      'no answer from https://example.com/a,b)$_secret?token=$_secret',
    ),
    'a socket': const SocketException(
      'refused https://example.com?token=$_secret',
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

  test('the place of a YAML error is told, and what kind it is', () {
    expect(
      errorText(_thrownBy(() => loadYaml('name: a\npassword: !!$_secret\n'))),
      'YAML unknown tag, line 2, column 11',
    );
  });

  test('a request says how it failed', () {
    final request = RequestOptions(path: 'https://example.com/$_secret');
    expect(
      errorText(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: request, statusCode: 404),
        ),
      ),
      'HTTP badResponse: 404',
    );
    expect(
      errorText(
        DioException(
          requestOptions: request,
          error: const HttpException('Connection closed'),
        ),
      ),
      'HTTP unknown: Connection closed',
    );
  });

  test('a link is cut down to its host or its kind', () {
    for (final (link, left) in [
      ('https://example.com', 'https://example.com/…'),
      ('https://example.com/sub/$_secret', 'https://example.com/…'),
      ('HTTP://example.com:8080?t=$_secret', 'HTTP://example.com/…'),
      ('https://u:$_secret@example.com/', 'https://example.com/…'),
      ('https://[2001:db8::1]/$_secret', 'https://[2001:db8::1]/…'),
      ('vless://$_secret@example.com:443', 'vless://…'),
      ('ss://$_secret', 'ss://…'),
      ('flint://install-config?url=https://e.x/$_secret', 'flint://…'),
    ]) {
      expect(redactLinks('a $link b'), 'a $left b');
    }
    expect(redactLinks('example.com: no answer'), 'example.com: no answer');
  });

  test('nor does the log get one', () {
    final logged = <String>[];
    final print = debugPrint;
    debugPrint = (text, {wrapWidth}) => logged.add(text ?? '');
    addTearDown(() => debugPrint = print);
    commonPrint.log('update of https://example.com/sub/$_secret failed');
    expect(logged, ['[APP] update of https://example.com/… failed']);
  });

  test('what the app itself says is told', () {
    expect(errorText('No servers'), 'No servers');
    expect(errorText(const ProfileRulesWriteException('why')), 'why');
    expect(errorText(Exception('why')), 'Exception: why');
    expect(
      errorText(_thrownBy(() => loadYaml('a: 1\nb: "'))),
      startsWith('YAML syntax error, line '),
    );
  });

  // Release builds obfuscate type names, so none is shown.
  test('an error of the code is told by a fixed name', () {
    expect(errorText(ArgumentError.value(_secret, 'p')), 'Invalid argument');
    expect(errorText(RangeError.index(3, [1])), 'Invalid argument');
    expect(
      errorText(_thrownBy(() => jsonEncode({'a': _Holder(_secret)}))),
      'Value not encodable as JSON',
    );
    expect(
      errorText(_thrownBy(() => (Object() as dynamic).missing())),
      'Missing method',
    );
    expect(errorText(AssertionError(_secret)), 'Internal error');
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
