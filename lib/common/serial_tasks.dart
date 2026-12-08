import 'dart:async';

/// Runs tasks one after another; a failed task does not block the next.
class SerialTasks {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() task) {
    final result = _tail.then((_) => task());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

/// Every write of a profile file that may race another: a subscription
/// update and an edit that reads, checks and writes it. A refused edit then
/// never puts back a file over one saved while it ran.
final profileEdits = SerialTasks();
