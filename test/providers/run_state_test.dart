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

  test('a reconnect never shows as stopped', () {
    final first = _now.subtract(const Duration(seconds: 30));
    run().report(first);
    final seen = <bool>[];
    container.listen(isStartProvider, (_, next) => seen.add(next));

    run().stop();
    run().request();
    run().publish();
    expect(seen, isEmpty);
    expect(state().runningSince, isNot(first));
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
