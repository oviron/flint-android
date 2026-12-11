import 'dart:async';

import 'package:flint/common/future.dart';
import 'package:flint/common/print.dart';
import 'package:flint/providers/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// When what runs (the tunnel, or "Port only") started, as the app knows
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

  /// Which run [runningSince] shows. The service confirming a start the app
  /// marked keeps it, though its time replaces the app's; a down or a
  /// reconnect moves it.
  final int run;

  const RunState({this.startTime, this.runningSince, this.run = 0});
}

class RunStateNotifier extends Notifier<RunState> {
  var _runs = 0;

  // A start the app showed on its own mark, until the service gives its time.
  var _unconfirmed = false;

  @override
  RunState build() => const RunState();

  /// Marks a start asked for, keeping a start already known. Returns what
  /// was there, for [revert].
  DateTime? request() {
    final before = state.startTime;
    state = RunState(
      startTime: before ?? DateTime.now(),
      runningSince: state.runningSince,
      run: state.run,
    );
    commonPrint.log('start requested: before=$before after=${state.startTime}');
    return before;
  }

  /// The start [request] marked did not go through.
  void revert(DateTime? before) => state = RunState(
    startTime: before,
    runningSince: state.runningSince,
    run: state.run,
  );

  /// The start asked for is through: it shows as running.
  void publish() {
    final since = state.startTime;
    final changed = since != state.runningSince;
    if (changed) _unconfirmed = since != null;
    state = RunState(
      startTime: since,
      runningSince: since,
      run: changed ? ++_runs : state.run,
    );
  }

  /// A stop asked for. What runs shows until the stop is done ([report]) or
  /// a start replaces it ([publish]).
  void stop() {
    commonPrint.log('stop requested: startTime=${state.startTime}');
    state = RunState(runningSince: state.runningSince, run: state.run);
  }

  /// What runs as the service says, or as a stop that is done leaves it: the
  /// time it started, null when nothing runs.
  void report(DateTime? startTime) {
    final confirms =
        _unconfirmed && startTime != null && state.runningSince != null;
    _unconfirmed = false;
    final changed = startTime != state.runningSince && !confirms;
    state = RunState(
      startTime: startTime,
      runningSince: startTime,
      run: changed ? ++_runs : state.run,
    );
  }
}

/// The lane start and stop requests run in, in call order: a stop's awaits
/// overlapping the next start's could otherwise reach the service after it.
class StatusQueue extends SerialQueue {
  // The last start (true) or stop asked for, as it came; null before any.
  bool? _asked;

  // The number of the last wish recorded; each one gets the next.
  int _wishes = 0;

  /// The number of the last wish recorded, for one recorded later on its
  /// behalf ([askFor]).
  int get lastWish => _wishes;

  /// Records a start or stop asked for now, before it runs in turn: the
  /// last word on what runs, whatever order the lane then runs them in.
  void ask(bool isStart) {
    _asked = isStart;
    _wishes++;
  }

  /// Records [isStart] on behalf of the wish numbered [since] (a rebuild's
  /// final stop, for what was asked when it began): only when nothing was
  /// asked since, which is the newer word. True when it was recorded.
  bool askFor(bool isStart, {required int since}) {
    if (_wishes != since) {
      commonPrint.log('wish kept: a newer one was asked for meanwhile');
      return false;
    }
    ask(isStart);
    return true;
  }

  /// Whether a restore may run: it brings back a tunnel that died, so one
  /// that comes after a stop was asked for (the core died while the stop
  /// waited for it) brings nothing back.
  bool mayRestore() {
    if (_asked != false) return true;
    commonPrint.log('restore dropped: a stop was asked for');
    return false;
  }
}

final statusQueueProvider = Provider<StatusQueue>((_) => StatusQueue());

final _request = Object();

/// Runs [body] for the request the service handed over as [request]: a
/// tile's start or stop, a network rule's profile switch. A start or stop it
/// brings about, however deep (a restart of the core that starts again, the
/// rebuild a switch needs), echoes that number, so the service tells it from
/// the person's. With no [request], [body] runs for the one it runs within.
Future<T> forRequest<T>(int? request, Future<T> Function() body) =>
    request == null ? body() : runZoned(body, zoneValues: {_request: request});

/// The request this runs for, if any ([forRequest]).
int? get requestInScope => Zone.current[_request] as int?;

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
