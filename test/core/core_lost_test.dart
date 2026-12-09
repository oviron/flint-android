import 'dart:async';

import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

// A core as CoreLib keeps it: connected once its completer completes.
class _Core extends CoreHandlerInterface {
  Completer<dynamic> _connected = Completer()..complete();
  final asked = <Object>[];

  @override
  Completer<dynamic> get completer => _connected;

  @override
  void markLost() {
    if (_connected.isCompleted) _connected = Completer();
  }

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    asked.add(method);
    return null;
  }

  @override
  Future<bool> shutdown(bool isUser) async {
    asked.add('shutdown');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a profile the core did not answer for is no profile, not an empty '
      'one: a config without routes would send traffic direct', () async {
    expect(() => _Core().getConfig('/p.yaml'), throwsA(isA<CoreNoAnswer>()));
  });

  test('a core whose process died is forgotten at once, the dead service '
      'left alone, so the recovery start connects the new one', () async {
    final core = _Core();
    expect(core.completer.isCompleted, isTrue);
    core.markLost();
    // The recovery start's tryStartCore sees no core and restarts it.
    expect(core.completer.isCompleted, isFalse);
    // Its restart asks nothing of the dead process before connecting.
    await core.shutdownClosingConnections(true);
    expect(core.asked, ['shutdown']);
  });
}
