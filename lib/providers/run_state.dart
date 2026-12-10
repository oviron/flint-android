import 'dart:async';

import 'package:flint/common/future.dart';
import 'package:flint/common/print.dart';
import 'package:flint/providers/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// When what runs (the tunnel, or «Только порт») started, as the app knows
/// it. The one source of the start time: the start flag and the timer are
/// read from it.
@immutable
class RunState {
  /// The start the app asked for (marked before the service answers) or the
  /// service reported; null once a stop is asked for.
  final DateTime? startTime;

  /// The start shown as running. It takes [startTime] once a start is through
  /// or the service reports one, and is cleared once a stop is done: a start
  /// refused at the port never shows, and a reconnect (a stop, then a start)
  /// never shows as stopped.
  final DateTime? runningSince;

  const RunState({this.startTime, this.runningSince});
}

class RunStateNotifier extends Notifier<RunState> {
  @override
  RunState build() => const RunState();

  /// Marks a start asked for, keeping a start already known. Returns what
  /// was there, for [revert].
  DateTime? request() {
    final before = state.startTime;
    state = RunState(
      startTime: before ?? DateTime.now(),
      runningSince: state.runningSince,
    );
    commonPrint.log('start requested: before=$before after=${state.startTime}');
    return before;
  }

  /// The start [request] marked did not go through.
  void revert(DateTime? before) =>
      state = RunState(startTime: before, runningSince: state.runningSince);

  /// The start asked for is through: it shows as running.
  void publish() => state = RunState(
    startTime: state.startTime,
    runningSince: state.startTime,
  );

  /// A stop asked for. What runs shows until the stop is done ([report]) or
  /// a start replaces it ([publish]).
  void stop() {
    commonPrint.log('stop requested: startTime=${state.startTime}');
    state = RunState(runningSince: state.runningSince);
  }

  /// What runs as the service says, or as a stop that is done leaves it: the
  /// time it started, null when nothing runs.
  void report(DateTime? startTime) =>
      state = RunState(startTime: startTime, runningSince: startTime);
}

/// The lane start and stop requests run in, in call order: a stop's awaits
/// overlapping the next start's could otherwise reach the service after it.
final statusQueueProvider = Provider<SerialQueue>((_) => SerialQueue());

final _ruleSwitch = Object();

/// Runs [body] as the network rule's profile switch the service handed over
/// as [request]: the stop and start it brings about echo that number, so the
/// service tells them from the person's.
Future<T> asRuleSwitch<T>(int request, Future<T> Function() body) =>
    runZoned(body, zoneValues: {_ruleSwitch: request});

/// The network rule's switch this runs for, if any ([asRuleSwitch]).
int? get ruleSwitchRequest => Zone.current[_ruleSwitch] as int?;

final runStateProvider = NotifierProvider<RunStateNotifier, RunState>(
  RunStateNotifier.new,
);

/// How long what runs has been running, in milliseconds; null while nothing
/// runs. The clock moves only while this is watched and something runs.
final runTimeProvider = Provider.autoDispose<int?>((ref) {
  final since = ref.watch(runStateProvider.select((s) => s.runningSince));
  if (since == null) return null;
  final elapsed = ref.watch(runClockProvider).difference(since);
  // A start marked after the clock's last tick has not begun to count.
  return elapsed.isNegative ? 0 : elapsed.inMilliseconds;
});
