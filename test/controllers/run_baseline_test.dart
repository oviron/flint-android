import 'package:flint/controllers/run_controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late int reads;
  TunnelRunNotifier tunnel() => container.read(tunnelRunProvider.notifier);
  HealthStats? baseline() => container.read(tunnelRunProvider).healthBaseline;

  const stats = HealthStats(realtimeBatteryMs: 1000, cpuUserMs: 3);
  final start = DateTime(2026, 12, 11, 9);

  setUp(() {
    container = ProviderContainer();
    reads = 0;
  });
  tearDown(() => container.dispose());

  Future<HealthStats?> read() async {
    reads++;
    return stats;
  }

  bool report(DateTime startTime, {Duration after = Duration.zero}) =>
      reportRunUp(
        tunnel(),
        startTime,
        now: startTime.add(after),
        readStats: read,
      );

  test(
    'a tunnel that just came up reads its counters as the baseline',
    () async {
      expect(report(start), isTrue);
      await pumpEventQueue();
      expect(reads, 1);
      expect(baseline(), stats);
    },
  );

  test('a tunnel joined long after it came up has no baseline', () async {
    tunnel().baseline(stats);
    expect(report(start, after: const Duration(minutes: 5)), isTrue);
    await pumpEventQueue();
    expect(reads, 0);
    expect(baseline(), isNull);
  });

  test('the same run reported again does not read again', () async {
    report(start);
    await pumpEventQueue();
    expect(report(start, after: const Duration(seconds: 2)), isFalse);
    await pumpEventQueue();
    expect(reads, 1);
  });

  test('a run the app showed as running before Android confirmed it still '
      'gets its baseline', () async {
    // The app's own start publishes the run before the service reports it.
    final run = container.read(runStateProvider.notifier)..request();
    run.publish();
    expect(container.read(isStartProvider), isTrue);

    expect(report(start), isTrue);
    await pumpEventQueue();
    expect(reads, 1);
    expect(baseline(), stats);
  });

  test('each new run gets a baseline of its own', () async {
    report(start);
    await pumpEventQueue();
    final next = start.add(const Duration(minutes: 1));
    expect(report(next), isTrue);
    await pumpEventQueue();
    expect(reads, 2);
  });
}
