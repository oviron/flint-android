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

/// Who asked for a [RunWish].
enum WishSource {
  /// The person, in the app.
  user,

  /// A request the service handed over: the tile, a network rule.
  service,

  /// The launch, for a tunnel that runs or starts with the app.
  launch,

  /// A start that did not run, on behalf of the wish it carried out.
  failure,
}

/// Whether what runs should run: the last word, by [seq], whatever order
/// the lane then carries the wishes out in.
@immutable
class RunWish {
  final bool on;

  /// Numbered when asked for; a higher one is newer.
  final int seq;
  final WishSource source;

  /// The number the service handed over with it, which the start or stop
  /// carrying it out echoes; none for the app's own.
  final int? request;

  /// Asked until the wish is carried out: false when what asked for it
  /// has changed its mind since (a network rule's start a later decision
  /// does not want), and the word goes back to the wish before it.
  final bool Function()? stands;

  const RunWish({
    required this.on,
    required this.seq,
    required this.source,
    this.request,
    this.stands,
  });

  @override
  String toString() =>
      'wish #$seq ${on ? 'on' : 'off'} (${source.name}'
      '${request == null ? '' : ', request $request'})';
}

/// The lane start and stop requests run in, in call order: a stop's awaits
/// overlapping the next start's could otherwise reach the service after it.
class StatusQueue extends SerialQueue {
  // The newest wish without a guard, then the guarded ones asked since,
  // oldest first: one whose guard fails gives the word back to the one
  // before it.
  final _wishes = <RunWish>[];
  int _seq = 0;

  /// What runs should do: the newest wish that still stands; null before
  /// anything was asked. A guarded wish that no longer stands is dropped
  /// for good.
  RunWish? get wish {
    while (_wishes.isNotEmpty) {
      final last = _wishes.last;
      if (last.stands?.call() != false) return last;
      commonPrint.log('$last no longer stands');
      _wishes.removeLast();
    }
    return null;
  }

  /// Records what is asked for now, before its turn: the newest wish.
  RunWish want(
    bool on, {
    WishSource source = WishSource.user,
    int? request,
    bool Function()? stands,
  }) {
    final wish = RunWish(
      on: on,
      seq: ++_seq,
      source: source,
      request: request,
      stands: stands,
    );
    commonPrint.log('$wish');
    if (stands == null) _wishes.clear();
    _wishes.add(wish);
    return wish;
  }

  /// The wish numbered [seq] was carried out: it holds from now on, its
  /// guard asked no more, and the wishes before it are done with.
  void carriedOut(int seq) {
    final i = _wishes.indexWhere((w) => w.seq == seq);
    if (i < 0) return;
    final done = _wishes[i];
    _wishes
      ..removeRange(0, i + 1)
      ..insert(
        0,
        RunWish(
          on: done.on,
          seq: done.seq,
          source: done.source,
          request: done.request,
        ),
      );
  }

  /// The start carried out for the wish numbered [seq] did not run: off on
  /// its behalf, unless a newer one was asked for meanwhile, which stays
  /// the last word. True when it was turned off.
  bool failed(int? seq) {
    final last = wish;
    if (last?.seq != seq) {
      commonPrint.log('a failed start leaves the newer $last');
      return false;
    }
    want(false, source: WishSource.failure);
    return true;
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
