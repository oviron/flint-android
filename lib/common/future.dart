import 'dart:async';

extension FutureExt<T> on Future<T> {
  Future<T> withTimeout({
    Duration? timeout,
    String? tag,
    FutureOr<T> Function()? onTimeout,
  }) {
    final realTimeout = timeout ?? const Duration(minutes: 3);
    return this.timeout(
      realTimeout,
      onTimeout: () async {
        if (onTimeout != null) {
          return onTimeout();
        } else {
          throw TimeoutException('${tag ?? 'operation'} timeout');
        }
      },
    );
  }
}

extension CompleterExt<T> on Completer<T> {
  void safeCompleter(T value) {
    if (isCompleted) {
      return;
    }
    complete(value);
  }
}

// Runs tasks one at a time in call order, so overlapping awaits cannot reorder them.
// A task queued from inside a running one runs inline instead of waiting for itself;
// a timer it left behind inherits its zone, so the zone names the task, not the queue.
// A task that is not [reentrant] always waits its turn: one set off by the running
// task without being awaited (a listener's bake) must not see its half-done work.
class SerialQueue {
  final Object _zoneKey = Object();
  Future<void> _tail = Future.value();
  Object? _running;
  Object? _halted;

  /// Stops the lane for good: every task waiting and every one asked for
  /// later fails with [reason] instead of running. For work left half done
  /// that no task may build on, until the app starts again.
  void halt(Object reason) => _halted ??= reason;

  /// Whether the caller runs inside this lane's current turn.
  bool get inTurn {
    final caller = Zone.current[_zoneKey];
    return caller != null && identical(caller, _running);
  }

  Future<T> run<T>(Future<T> Function() task, {bool reentrant = true}) {
    final caller = Zone.current[_zoneKey];
    if (reentrant && caller != null && identical(caller, _running)) {
      if (_halted case final reason?) return Future.error(reason);
      return task();
    }
    final result = _tail.then((_) {
      if (_halted case final reason?) throw reason;
      final token = Object();
      _running = token;
      return runZoned(task, zoneValues: {_zoneKey: token}).whenComplete(() {
        if (identical(_running, token)) _running = null;
      });
    });
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

// Closed until opened once; work queued behind it runs after, in call order.
class Gate {
  final _opened = Completer<void>();

  bool get isOpen => _opened.isCompleted;

  Future<T> after<T>(Future<T> Function() task) =>
      _opened.future.then((_) => task());

  void open() => _opened.safeCompleter(null);
}
