import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

// A core that never connects.
class _AbsentCore extends CoreHandler {
  @override
  final Completer<dynamic> completer = Completer();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async => throw StateError('a core not connected is never asked');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a lookup on a core that never connected says so, rather than '
      'answer as a core with no value', () {
    fakeAsync((async) {
      Object? error;
      _AbsentCore().getCountryCode('192.0.2.1').catchError((Object e) {
        error = e;
        return '';
      });
      async.elapse(const Duration(seconds: 11));
      expect(error, isA<CoreNotConnected>());
      // Still no answer, for those who take every missing one alike.
      expect(error, isA<CoreNoAnswer>());
    });
  });

  test('a check on a core not connected is no verdict, as before', () {
    fakeAsync((async) {
      String? verdict;
      _AbsentCore().validateConfig('/p.yaml').then((v) => verdict = v);
      async.elapse(const Duration(seconds: 11));
      expect(verdict, coreNoReply);
    });
  });

  test('a call nobody awaits fails quietly on a core not connected', () {
    fakeAsync((async) {
      final core = _AbsentCore()
        ..startLog()
        ..setLogcatLevel(LogLevel.info);
      async.elapse(const Duration(seconds: 11));
      expect(core.completer.isCompleted, isFalse);
    });
  });
}
