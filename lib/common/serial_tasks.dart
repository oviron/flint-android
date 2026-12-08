import 'dart:async';

/// Runs tasks one after another; a failed task does not block the next.
class SerialTasks {
  Future<void> _tail = Future.value();
  final _zoneKey = Object();

  /// Queues [task]. A [reentrant] task asked for by a running one (whose own
  /// work awaits it) runs at once instead of waiting for itself; any other
  /// task waits until the running one is done.
  Future<T> run<T>(Future<T> Function() task, {bool reentrant = false}) {
    if (reentrant && Zone.current[_zoneKey] == true) return task();
    final result = _tail.then(
      (_) => runZoned(task, zoneValues: {_zoneKey: true}),
    );
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

/// Every read or write of a profile file that may race an edit: a
/// subscription update, the Network Rules bake and an edit that reads,
/// checks, writes and applies it. A refused edit then never puts back a
/// file over one saved while it ran, and the bake never reads a file the
/// core has not accepted yet.
final profileEdits = SerialTasks();
