import 'package:flint/models/models.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for the service channel: the app marks the tunnel started at
/// once, Android answers later.
class _Channel {
  final listeners = <ServiceListener>[];
  bool isStart = false;
  bool requested = false;
  bool consent = false;
  int stops = 0;
  int requests = 0;
  int restarts = 0;
  bool coreFailed = false;
  // What a restart of the core does before its start reaches the service.
  Future<void> Function()? onRestart;
  int confirmed = 0;

  void push(DateTime? startTime) {
    for (final l in [...listeners]) {
      l.onRunStateChanged(startTime);
    }
  }

  AppTunnelControl control({bool android = true}) => AppTunnelControl.using(
    isStart: () => isStart,
    startRequested: () => requested,
    requestStart: () async {
      requests++;
      requested = true;
      isStart = true;
    },
    coreFailed: () => coreFailed,
    requestRestart: () async {
      restarts++;
      await onRestart?.call();
      requested = isStart = !coreFailed;
    },
    requestStop: () async {
      stops++;
      isStart = false;
    },
    listen: android ? listeners.add : null,
    unlisten: android ? listeners.remove : null,
    onConfirmed: () => confirmed++,
    waitingForConsent: () => consent,
    answerWait: const Duration(milliseconds: 20),
  );
}

void main() {
  group('a start waits for Android', () {
    test('the optimistic start is not taken as consent', () async {
      final channel = _Channel();
      var settled = false;
      final start = channel.control().start().then((up) {
        settled = true;
        return up;
      });
      await Future<void>.delayed(Duration.zero);
      expect(settled, isFalse, reason: 'the consent dialog is still open');
      channel.push(null);
      expect(await start, isFalse);
      expect(channel.listeners, isEmpty);
    });

    test('the service reporting a start time means the tunnel is up', () async {
      final channel = _Channel();
      final start = channel.control().start();
      await Future<void>.delayed(Duration.zero);
      channel.push(DateTime.now());
      expect(await start, isTrue);
    });

    test('a start that never reached the service fails at once', () async {
      final channel = _Channel();
      final control = AppTunnelControl.using(
        isStart: () => false,
        startRequested: () => false,
        requestStart: () async {},
        requestStop: () async {},
        listen: channel.listeners.add,
        unlisten: channel.listeners.remove,
      );
      expect(
        await control.start().timeout(const Duration(seconds: 1)),
        isFalse,
      );
    });

    test('an open consent dialog is waited for past the limit', () async {
      final channel = _Channel()..consent = true;
      final start = channel.control().start();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      channel.push(DateTime.now());
      expect(await start, isTrue);
      expect(channel.stops, 0);
    });

    test(
      'no answer and no dialog: the attempt is cancelled, not left',
      () async {
        final channel = _Channel();
        expect(await channel.control().start(), isFalse);
        expect(channel.stops, 1);
      },
    );

    test('a tunnel that is already up is up at once', () async {
      final channel = _Channel()..isStart = true;
      expect(
        await channel.control().start().timeout(const Duration(seconds: 1)),
        isTrue,
      );
      expect(channel.requests, 0);
    });

    test('a cancel ends a start that will get no answer of its own', () async {
      final channel = _Channel();
      final control = channel.control();
      final start = control.start();
      await Future<void>.delayed(Duration.zero);
      await control.stop();
      expect(await start.timeout(const Duration(seconds: 1)), isFalse);
    });

    test('a confirmed start has the IP checked again', () async {
      final channel = _Channel();
      final start = channel.control().start();
      await Future<void>.delayed(Duration.zero);
      channel.push(DateTime.now());
      await start;
      expect(channel.confirmed, 1);
    });

    group('after the core failed', () {
      test('it restarts the core and starts the tunnel', () async {
        final channel = _Channel()..coreFailed = true;
        channel.onRestart = () async {
          channel.coreFailed = false;
          // The core connected anew repeats that nothing runs yet.
          channel.push(null);
        };
        var settled = false;
        final start = channel.control().start().whenComplete(
          () => settled = true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(settled, isFalse);
        channel.push(DateTime.now());
        expect(await start, isTrue);
        expect((channel.restarts, channel.requests), (1, 0));
      });

      test('a core that fails again ends it, and it can be retried', () async {
        final channel = _Channel()..coreFailed = true;
        final control = channel.control();
        expect(await control.start(), isFalse);
        expect(await control.start(), isFalse);
        expect((channel.restarts, channel.stops), (2, 0));
        expect(channel.listeners, isEmpty);
      });

      test('a refused consent ends it', () async {
        final channel = _Channel()..coreFailed = true;
        channel.onRestart = () async => channel.coreFailed = false;
        final start = channel.control().start();
        await Future<void>.delayed(Duration.zero);
        channel.push(null);
        expect(await start, isFalse);
      });
    });

    test('without the service the app state is the answer', () async {
      final channel = _Channel();
      expect(await channel.control(android: false).start(), isTrue);
    });
  });

  test('the end of a wait for consent or a restore drops the IP', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final detection = container.read(networkDetectionProvider.notifier);
    container.read(tunnelPhaseProvider.notifier).set(TunnelPhase.consent);
    detection.value = const NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '203.0.113.5', countryCode: 'NL'),
    );
    container.read(tunnelPhaseProvider.notifier).set(TunnelPhase.none);
    expect(container.read(networkDetectionProvider).ipInfo, isNull);
  });

  test('a tunnel change drops the IP of the last check at once', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final detection = container.read(networkDetectionProvider.notifier);
    detection.value = const NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '203.0.113.5', countryCode: 'NL'),
    );
    container.read(runStateProvider.notifier).report(DateTime.now());
    expect(container.read(networkDetectionProvider).ipInfo, isNull);
    expect(container.read(networkDetectionProvider).isLoading, isTrue);
  });
}
