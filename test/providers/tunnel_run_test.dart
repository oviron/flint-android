import 'package:flint/models/models.dart';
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
}
