import 'package:flint/manager/traffic_manager.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// The traffic Home draws is read every second while something runs and the
// app is in front; the loop it replaces had to be restarted by hand after a
// resume, or the graph and the totals froze.
void main() {
  late int reads;
  late ProviderContainer container;

  Future<void> read() async => reads++;

  setUp(() {
    reads = 0;
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TrafficManager(update: read, child: const SizedBox()),
    ),
  );

  Future<void> seconds(WidgetTester tester, double count) =>
      tester.binding.delayed(Duration(milliseconds: (count * 1000).round()));

  // The start flag is derived, so its listeners hear of a start a
  // microtask later.
  Future<void> started(WidgetTester tester) async {
    container.read(runStateProvider.notifier).report(DateTime.now());
    await tester.pump();
  }

  Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  testWidgets('reads nothing while nothing runs', (tester) async {
    await pump(tester);
    await seconds(tester, 3);
    expect(reads, 0);
  });

  testWidgets('reads at once on a start, then every second', (tester) async {
    await pump(tester);
    await started(tester);
    expect(reads, 1);
    await seconds(tester, 2.5);
    expect(reads, 3);
  });

  testWidgets('a stop ends the reads', (tester) async {
    await pump(tester);
    await started(tester);
    await seconds(tester, 1.5);
    expect(reads, 2);
    container.read(runStateProvider.notifier).report(null);
    await tester.pump();
    await seconds(tester, 3);
    expect(reads, 2);
  });

  testWidgets('a reconnect does not double the reads', (tester) async {
    await pump(tester);
    await started(tester);
    final run = container.read(runStateProvider.notifier);
    run.stop();
    run.request();
    run.publish();
    await seconds(tester, 1.5);
    expect(reads, 2);
  });

  testWidgets('paused, it stops; resumed, it reads at once and goes on', (
    tester,
  ) async {
    await pump(tester);
    await started(tester);
    await lifecycle(tester, AppLifecycleState.paused);
    await seconds(tester, 3);
    expect(reads, 1);

    await lifecycle(tester, AppLifecycleState.resumed);
    expect(reads, 2);
    await seconds(tester, 1.5);
    expect(reads, 3);
  });

  testWidgets('started while in the background, it reads once back', (
    tester,
  ) async {
    await pump(tester);
    await lifecycle(tester, AppLifecycleState.paused);
    await started(tester);
    await seconds(tester, 2);
    expect(reads, 0);

    await lifecycle(tester, AppLifecycleState.resumed);
    expect(reads, 1);
  });
}
