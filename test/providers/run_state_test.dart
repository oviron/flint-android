import 'dart:async';

import 'package:flint/providers/clock.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 10, 12);

class _FixedClock extends Clock {
  _FixedClock() : super(const Duration(seconds: 1));

  @override
  DateTime build() => _now;

  void set(DateTime time) => state = time;
}

void main() {
  late ProviderContainer container;
  RunStateNotifier run() => container.read(runStateProvider.notifier);
  RunState state() => container.read(runStateProvider);

  setUp(() {
    container = ProviderContainer(
      overrides: [runClockProvider.overrideWith(_FixedClock.new)],
    );
    // Kept alive as Home keeps them while it shows.
    container.listen(isStartProvider, (_, _) {});
    container.listen(runTimeProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  test('a start shows as running once it is through, not when asked', () {
    run().request();
    expect(state().startTime, isNotNull);
    expect(container.read(isStartProvider), isFalse);
    expect(container.read(runTimeProvider), isNull);

    run().publish();
    expect(container.read(isStartProvider), isTrue);
    expect(state().runningSince, state().startTime);
  });

  test('a start refused at the port leaves nothing behind', () {
    final before = run().request();
    expect(before, isNull);
    run().revert(before);
    expect(state().startTime, isNull);
    expect(container.read(isStartProvider), isFalse);
  });

  test('a start asked for again keeps the one already known', () {
    final since = _now.subtract(const Duration(minutes: 5));
    run().report(since);
    expect(run().request(), since);
    run().publish();
    expect(state().startTime, since);
    expect(container.read(runTimeProvider), 5 * 60 * 1000);
  });

  test('a stop asked for shows as running until it is done', () {
    run().report(_now);
    run().stop();
    expect(state().startTime, isNull);
    expect(container.read(isStartProvider), isTrue);

    run().report(null);
    expect(container.read(isStartProvider), isFalse);
    expect(container.read(runTimeProvider), isNull);
  });

  group('a reconnect, with the service saying down and up', () {
    final first = _now.subtract(const Duration(seconds: 30));
    final second = _now.subtract(const Duration(seconds: 2));
    late Completer<void> stopped;
    late Completer<void> started;
    late List<bool> seen;

    // The app's side, as the VPN manager runs it: the stop waits for the
    // listeners and the service, the start for the listeners and the
    // service again before it shows.
    Future<void> reconnect() async {
      run().stop();
      await stopped.future;
      run().request();
      await started.future;
      run().publish();
    }

    setUp(() {
      stopped = Completer();
      started = Completer();
      seen = [];
      run().report(first);
      container.listen(isStartProvider, (_, next) => seen.add(next));
    });

    test('down before the start, up before it returns', () async {
      final done = reconnect();
      await pumpEventQueue();
      run().report(null);
      stopped.complete();
      await pumpEventQueue();
      expect(state().startTime, isNotNull, reason: 'the start is marked');
      run().report(second);
      started.complete();
      await done;
      await pumpEventQueue();

      expect(seen, [false, true]);
      expect(state().runningSince, second);
      expect(container.read(runTimeProvider), 2000);
    });

    test('no down, and up after the start returns', () async {
      final done = reconnect();
      await pumpEventQueue();
      stopped.complete();
      await pumpEventQueue();
      started.complete();
      await done;
      // Shown as running from the app's mark until the service's word.
      expect(state().runningSince, isNot(first));
      run().report(second);
      await pumpEventQueue();

      expect(seen, isEmpty);
      expect(state().runningSince, second);
      expect(container.read(runTimeProvider), 2000);
    });
  });

  group('which run is shown', () {
    test('the service confirming the app\'s start is the same run', () {
      run().request();
      run().publish();
      final shown = state().run;
      run().report(_now.subtract(const Duration(milliseconds: 300)));
      expect(state().run, shown);
    });

    test('a reconnect is another run', () {
      run().report(_now.subtract(const Duration(minutes: 1)));
      final first = state().run;
      run().stop();
      run().request();
      run().publish();
      expect(state().run, isNot(first));
    });

    test('a down ends the run, and the next up is another', () {
      run().report(_now.subtract(const Duration(minutes: 1)));
      final first = state().run;
      run().report(null);
      run().report(_now);
      expect(state().run, isNot(first));
    });

    test('a start the app asked for, then stopped before the service '
        'confirmed it, is the run the service confirms', () {
      run().request();
      run().publish();
      final shown = state().run;
      run().stop();
      run().report(_now);
      expect(state().run, shown);
    });
  });

  group('the request a start or stop carries out', () {
    test('reaches a start the lane runs again for it, as after a restart '
        'of the core', () async {
      final lane = container.read(statusQueueProvider);
      int? sent;
      // The recovery's start (request 7) finds the core gone: restarting it
      // asks for the start again through the lane, after real waits.
      await lane.run(
        () => forRequest(7, () async {
          await Future<void>.delayed(Duration.zero);
          await lane.run(
            () => forRequest(null, () async {
              await Future<void>.delayed(Duration.zero);
              sent = requestInScope;
            }),
          );
        }),
      );
      expect(sent, 7);
    });

    test('does not reach what the lane runs after it', () async {
      final lane = container.read(statusQueueProvider);
      int? later = -1;
      final first = lane.run(
        () => forRequest(7, () => Future<void>.delayed(Duration.zero)),
      );
      final second = lane.run(
        () => forRequest(null, () async => later = requestInScope),
      );
      await Future.wait([first, second]);
      expect(later, isNull);
    });

    test('a request named outright wins over the one it runs within', () async {
      int? sent;
      await forRequest(
        7,
        () => forRequest(9, () async => sent = requestInScope),
      );
      expect(sent, 9);
    });
  });

  group('the wish', () {
    late StatusQueue lane;

    setUp(() => lane = container.read(statusQueueProvider));

    test('is the last one recorded, whatever order the lane runs them in', () {
      expect(lane.wish, isNull);
      final start = lane.want(true, source: WishSource.service, request: 7);
      final stop = lane.want(false);

      expect(stop.seq, greaterThan(start.seq));
      expect(lane.wish, same(stop));
      expect(start.request, 7);
      expect(stop.request, isNull);
    });

    test('a start that did not run turns it off on its behalf', () {
      final start = lane.want(true);

      expect(lane.failed(start.seq), isTrue);

      expect(lane.wish?.on, isFalse);
      expect(lane.wish?.source, WishSource.failure);
      expect(lane.wish!.seq, greaterThan(start.seq));
    });

    test('a newer wish outlives the failure of an older one', () {
      final older = lane.want(true);
      final newer = lane.want(true);

      expect(lane.failed(older.seq), isFalse);

      expect(lane.wish, same(newer));
    });

    test('a failure before anything was asked turns it off', () {
      expect(lane.failed(null), isTrue);
      expect(lane.wish?.on, isFalse);
    });
  });

  group('a restore from the service', () {
    late StatusQueue lane;
    late List<String> ran;

    setUp(() {
      lane = container.read(statusQueueProvider);
      ran = [];
    });

    // As the app asks: a start or stop is recorded when it comes, a restore
    // weighed in its turn; each runs in turn.
    Future<void> ask(
      String name,
      bool isStart, {
      bool restoring = false,
    }) async {
      if (!restoring) lane.ask(isStart);
      await lane.run(() async {
        if (restoring && !lane.mayRestore()) return;
        ran.add(name);
      });
    }

    test('queued behind a stop asked for, brings nothing back', () async {
      final stopping = Completer<void>();
      lane.ask(false);
      final stop = lane.run(() async {
        ran.add('stop');
        // The core dies while the stop waits for its listeners.
        await stopping.future;
      });
      await pumpEventQueue();
      final restore = ask('restore', true, restoring: true);
      stopping.complete();
      await Future.wait([stop, restore]);
      expect(ran, ['stop']);
    });

    test('of a tunnel asked to run goes ahead', () async {
      await ask('start', true);
      await ask('restore', true, restoring: true);
      expect(ran, ['start', 'restore']);
    });

    test('before anything was asked for goes ahead', () async {
      await ask('restore', true, restoring: true);
      expect(ran, ['restore']);
    });

    test('after a stop and then a start goes ahead', () async {
      await ask('stop', false);
      await ask('start', true);
      await ask('restore', true, restoring: true);
      expect(ran, ['stop', 'start', 'restore']);
    });

    test('a wish recorded for an earlier one does not cover a newer one', () {
      lane.ask(true);
      final since = lane.lastWish;
      // A start asked for while what began at [since] still runs.
      lane.ask(true);
      expect(lane.askFor(false, since: since), isFalse);
      expect(lane.mayRestore(), isTrue);

      final now = lane.lastWish;
      expect(lane.askFor(false, since: now), isTrue);
      expect(lane.mayRestore(), isFalse);
    });
  });

  test('the timer counts from the start by the run clock', () {
    run().report(_now.subtract(const Duration(seconds: 14)));
    expect(container.read(runTimeProvider), 14000);

    (container.read(runClockProvider.notifier) as _FixedClock).set(
      _now.add(const Duration(seconds: 2)),
    );
    expect(container.read(runTimeProvider), 16000);
  });

  test('a start the clock has not caught up with counts from zero', () {
    run().report(_now.add(const Duration(milliseconds: 400)));
    expect(container.read(runTimeProvider), 0);
  });
}
