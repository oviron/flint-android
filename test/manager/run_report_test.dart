import 'package:flint/manager/android_manager.dart';
import 'package:flutter_test/flutter_test.dart';

// What a run state the service reports tells the usage statistics.
void main() {
  final now = DateTime(2026, 12, 11, 12);

  RunReport? report(
    DateTime? startTime, {
    DateTime? since,
    bool crashed = false,
  }) => runReportFor(
    startTime: startTime,
    runningSince: since,
    crashed: crashed,
    now: now,
  );

  test('a tunnel that just came up is a start', () {
    expect(report(now.subtract(const Duration(seconds: 3))), isA<RunStarted>());
  });

  test('one found running when the app opens is not', () {
    expect(report(now.subtract(const Duration(minutes: 5))), isNull);
  });

  test('a stop says how long it ran and whether the core crashed', () {
    final stop = report(
      null,
      since: now.subtract(const Duration(minutes: 42)),
      crashed: true,
    );
    expect(stop, isA<RunStopped>());
    stop as RunStopped;
    expect((stop.minutes, stop.crashed), (42, true));
  });

  test('a state said again reports nothing', () {
    final since = now.subtract(const Duration(minutes: 1));
    expect(report(since, since: since), isNull);
    expect(report(null), isNull);
  });
}
