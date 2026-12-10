import 'dart:async';

import 'package:flint/models/models.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/run_state.dart';
import 'package:flint/providers/tunnel_run.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  TunnelRunNotifier tunnel() => container.read(tunnelRunProvider.notifier);
  TunnelRun state() => container.read(tunnelRunProvider);

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  final first = DateTime(2026, 12, 10, 12);
  final second = first.add(const Duration(minutes: 1));
  const apps = AccessControlProps(enable: true, acceptList: ['org.example']);

  test('a new tunnel has no app set until it is read for it', () {
    expect(tunnel().up(first), isTrue);
    expect(state().apps, isNull);
    expect(tunnel().appsRead(first, apps), isTrue);
    expect(state().apps, apps);
  });

  test('the same tunnel reported again keeps its app set', () {
    tunnel().up(first);
    tunnel().appsRead(first, apps);
    expect(tunnel().up(first), isFalse);
    expect(state().apps, apps);
  });

  test('an app set read for an older tunnel is dropped', () {
    tunnel().up(first);
    tunnel().up(second);
    expect(tunnel().appsRead(first, apps), isFalse);
    expect(state().apps, isNull);
  });

  test('a tunnel down has no app set, and the next one is new', () {
    tunnel().up(first);
    tunnel().appsRead(first, apps);
    tunnel().down();
    expect(state().apps, isNull);
    expect(tunnel().appsRead(first, apps), isFalse);
    expect(tunnel().up(first), isTrue);
  });

  test('a tunnel up again is no longer one lost to a crash', () {
    tunnel().lost(true);
    expect(state().lostToCrash, isTrue);
    tunnel().up(first);
    expect(state().lostToCrash, isFalse);
  });

  test('the baseline stays over a down', () {
    const stats = HealthStats(realtimeBatteryMs: 1000, cpuUserMs: 3);
    tunnel().baseline(stats);
    tunnel().down();
    expect(state().healthBaseline, stats);
  });

  test('the counters read for a tunnel that is gone are dropped', () async {
    const stats = HealthStats(realtimeBatteryMs: 1000);
    tunnel().up(first);
    final answer = Completer<HealthStats?>();
    final read = tunnel().readBaseline(first, answer.future);

    // The tunnel goes down and another comes up before the system answers.
    tunnel().down();
    tunnel().up(second);
    answer.complete(stats);
    await read;
    expect(state().healthBaseline, isNull);
  });

  test('the counters read for the tunnel that runs are kept', () async {
    const stats = HealthStats(realtimeBatteryMs: 1000);
    tunnel().up(first);
    await tunnel().readBaseline(first, Future.value(stats));
    expect(state().healthBaseline, stats);
  });

  test('a core that dies while a stop is under way is not restored', () async {
    final run = container.read(runStateProvider.notifier);
    run.report(first);
    tunnel().up(first);

    // The stop: the app marks it, then waits for the listeners and the
    // service to close.
    final closed = Completer<void>();
    final stop = () async {
      tunnel().lost(false);
      run.stop();
      await closed.future;
      run.report(null);
    }();
    await pumpEventQueue();

    expect(tunnel().coreDied(), isFalse);
    closed.complete();
    await stop;
    expect(state().lostToCrash, isFalse);
    expect(
      restartStartsTunnel(asked: null, lostToCrash: state().lostToCrash),
      isFalse,
    );
  });

  test('a core that dies under a running tunnel is restored', () {
    container.read(runStateProvider.notifier).report(first);
    tunnel().up(first);
    expect(tunnel().coreDied(), isTrue);
    expect(
      restartStartsTunnel(asked: null, lostToCrash: state().lostToCrash),
      isTrue,
    );
  });
}
