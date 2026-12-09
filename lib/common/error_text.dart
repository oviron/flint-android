import 'dart:io';

import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

/// What [error] says, safe to show and to log. The text of a parser's or an
/// editor's error quotes what it was given: a profile with the keys of its
/// servers, a subscription's address. Only what went wrong is told.
String errorText(Object error) => switch (error) {
  ProfileRulesWriteException(:final message) => message,
  YamlException(:final message, :final span) =>
    span == null ? message : 'YAML, line ${span.start.line + 1}: $message',
  AliasException() => 'YAML alias',
  FormatException(:final message) => message,
  HttpException(:final message) => message,
  StateError() || TypeError() || UnsupportedError() => '$error',
  Error() => '${error.runtimeType}',
  _ => '$error',
};
