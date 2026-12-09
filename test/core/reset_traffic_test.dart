import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

class _GatedCore extends CoreHandlerInterface {
  final gate = Completer<void>();
  final invoked = <ActionMethod>[];

  @override
  final Completer<dynamic> completer = Completer()..complete();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    invoked.add(method);
    await gate.future;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('resetTraffic completes only once the core has handled it', () async {
    final core = _GatedCore();
    var done = false;

    final reset = core.resetTraffic().then((_) => done = true);
    await pumpEventQueue();

    expect(core.invoked, [ActionMethod.resetTraffic]);
    expect(done, isFalse);

    core.gate.complete();
    await reset;
    expect(done, isTrue);
  });

  test('resetTraffic gives up on a core that never answers', () {
    fakeAsync((async) {
      final core = _GatedCore();
      var done = false;
      core.resetTraffic().then((_) => done = true);

      async.elapse(const Duration(seconds: 4));
      expect(done, isFalse);
      async.elapse(const Duration(seconds: 2));
      expect(done, isTrue);
    });
  });

  test('pendingTrafficReset holds until the last reset is handled', () async {
    final core = _GatedCore();
    var idle = false;
    await core.pendingTrafficReset.then((_) => idle = true);
    expect(idle, isTrue);

    unawaited(core.resetTraffic());
    var settled = false;
    final pending = core.pendingTrafficReset.then((_) => settled = true);
    await pumpEventQueue();
    expect(settled, isFalse);

    core.gate.complete();
    await pending;
    expect(settled, isTrue);
  });

  test('a restart closes every connection before the core stops', () async {
    final core = _StoppingCore();
    expect(await core.shutdownClosingConnections(true), isTrue);
    expect(core.invoked, [ActionMethod.closeAllConnections, 'shutdown']);
  });
}

class _StoppingCore extends CoreHandlerInterface {
  final invoked = <Object>[];

  @override
  final Completer<dynamic> completer = Completer()..complete();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    invoked.add(method);
    return true as T;
  }

  @override
  Future<bool> shutdown(bool isUser) async {
    invoked.add('shutdown');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
