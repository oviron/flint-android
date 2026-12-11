import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/manager/traffic_manager.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The core's counters, answering when the test says.
class _Core implements TrafficSource {
  final reads = <Completer<Traffic>>[];
  var totals = 0;

  /// Answers every read at once once set.
  bool prompt = false;

  @override
  Future<Traffic> traffic() {
    final read = Completer<Traffic>();
    reads.add(read);
    if (prompt) read.complete(const Traffic(up: 1, down: 1));
    return read.future;
  }

  @override
  Future<Traffic> total() async {
    totals++;
    return const Traffic(up: 100, down: 100);
  }
}

// The traffic Home draws is read every second while something runs and the
// app is in front. An answer belongs to the run it was asked in: one that
// comes after that run ended is not the next one's.
void main() {
  late _Core core;
  late ProviderContainer container;

  setUp(() {
    core = _Core();
    container = ProviderContainer(
      overrides: [
        trafficsProvider.overrideWithBuild((_, _) => FixedList<Traffic>(30)),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TrafficManager(source: core, child: const SizedBox()),
    ),
  );

  Future<void> seconds(WidgetTester tester, double count) =>
      tester.binding.delayed(Duration(milliseconds: (count * 1000).round()));

  // The service's word: the start flag is derived, so its listeners hear of
  // it a microtask later.
  Future<void> serviceSays(WidgetTester tester, DateTime? startTime) async {
    container.read(runStateProvider.notifier).report(startTime);
    await tester.pump();
  }

  Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  List<Traffic> chart() => container.read(trafficsProvider).list;

  testWidgets('reads nothing while nothing runs', (tester) async {
    await pump(tester);
    await seconds(tester, 3);
    expect(core.reads, isEmpty);
  });

  testWidgets('reads at once on a start, then every second', (tester) async {
    core.prompt = true;
    await pump(tester);
    await serviceSays(tester, DateTime.now());
    expect(core.reads, hasLength(1));
    await seconds(tester, 2.5);
    expect(core.reads, hasLength(3));
    expect(chart(), hasLength(3));
    expect(core.totals, 3);
  });

  testWidgets('an answer that comes after a stop draws nothing', (
    tester,
  ) async {
    await pump(tester);
    await serviceSays(tester, DateTime.now());
    expect(core.reads, hasLength(1));

    await serviceSays(tester, null);
    container.read(trafficsProvider.notifier).clear();
    core.reads.single.complete(const Traffic(up: 9, down: 9));
    await tester.pump();
    await seconds(tester, 3);

    expect(chart(), isEmpty);
    expect(core.totals, 0);
    expect(core.reads, hasLength(1));
  });

  testWidgets('a reconnect reads at once, and the old answer is dropped', (
    tester,
  ) async {
    await pump(tester);
    final first = DateTime.now().subtract(const Duration(minutes: 1));
    await serviceSays(tester, first);
    final old = core.reads.single;

    // The old read is still out when the tunnel goes down and up again.
    await serviceSays(tester, null);
    await serviceSays(tester, DateTime.now());
    expect(core.reads, hasLength(2));

    core.reads.last.complete(const Traffic(up: 2, down: 2));
    await tester.pump();
    old.complete(const Traffic(up: 9, down: 9));
    await tester.pump();

    expect(chart().map((t) => t.up), [2]);
    expect(core.totals, 1);
  });

  testWidgets('the service confirming the app\'s start asks nothing while '
      'the first read is out', (tester) async {
    await pump(tester);
    container.read(runStateProvider.notifier)
      ..request()
      ..publish();
    await tester.pump();
    expect(core.reads, hasLength(1));

    // Android's word on the same start, with its own time.
    await serviceSays(
      tester,
      DateTime.now().subtract(const Duration(milliseconds: 300)),
    );
    expect(core.reads, hasLength(1));

    core.reads.single.complete(const Traffic(up: 2, down: 2));
    await tester.pump();
    expect(chart().map((t) => t.up), [2]);
    expect(core.totals, 1);
  });

  testWidgets('paused, it stops; resumed, it reads at once and goes on', (
    tester,
  ) async {
    core.prompt = true;
    await pump(tester);
    await serviceSays(tester, DateTime.now());
    await lifecycle(tester, AppLifecycleState.paused);
    await seconds(tester, 3);
    expect(core.reads, hasLength(1));

    await lifecycle(tester, AppLifecycleState.resumed);
    expect(core.reads, hasLength(2));
    await seconds(tester, 1.5);
    expect(core.reads, hasLength(3));
  });

  testWidgets('started while in the background, it reads once back', (
    tester,
  ) async {
    core.prompt = true;
    await pump(tester);
    await lifecycle(tester, AppLifecycleState.paused);
    await serviceSays(tester, DateTime.now());
    await seconds(tester, 2);
    expect(core.reads, isEmpty);

    await lifecycle(tester, AppLifecycleState.resumed);
    expect(core.reads, hasLength(1));
  });
}
