import 'dart:async';

import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

// A core that never answers a call.
class _SilentCore extends CoreHandler {
  @override
  final Completer<dynamic> completer = Completer()..complete();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('no reply to a check of the config is no success', () async {
    expect(await _SilentCore().validateConfig('/tmp/config.yaml'), coreNoReply);
  });
}
