import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/redact.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

/// What [error] says, safe to show and to log. The text of a parser's, an
/// editor's or a request's error quotes what it was given: a profile with the
/// keys of its servers, a subscription's address. Only what went wrong is
/// told.
String errorText(Object error) => redactLinks(switch (error) {
  ProfileRulesWriteException(:final message) => message,
  YamlException() => yamlErrorText(error),
  AliasException() => 'YAML alias',
  // Such as `Invalid HTTP header field value: "…"`.
  FormatException(:final message) => message.replaceAll(_quoted, '"…"'),
  HttpException(:final message) => message,
  DioException(:final type, :final response, error: final inner) => [
    'HTTP ${type.name}',
    if (response?.statusCode case final code?) '$code',
    if (inner != null) errorText(inner),
  ].join(': '),
  StateError() || TypeError() || UnsupportedError() => '$error',
  // Others may quote a value; type names are obfuscated in release.
  ArgumentError() => 'Invalid argument',
  NoSuchMethodError() => 'Missing method',
  JsonUnsupportedObjectError() => 'Value not encodable as JSON',
  ConcurrentModificationError() => 'Concurrent modification',
  Error() => 'Internal error',
  _ => '$error',
});

final _quoted = RegExp('"[^\\n]*"|\'[^\\n]*\'');
