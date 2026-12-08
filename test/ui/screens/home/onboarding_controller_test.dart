import 'dart:async';

import 'package:flint/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/screens/home/onboarding_controller.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTunnel implements TunnelControl {
  bool up = true;
  int starts = 0;
  int stops = 0;
  Completer<bool>? hold;

  @override
  bool isStart = false;

  @override
  Future<bool> start() async {
    starts++;
    final ok = hold != null ? await hold!.future : up;
    isStart = ok;
    return ok;
  }

  @override
  Future<void> stop() async {
    stops++;
    isStart = false;
  }
}

class _FakePort implements OnboardingPort {
  @override
  final _FakeTunnel tunnel = _FakeTunnel();
  Object? importError;
  final List<bool> verdicts = [];
  int verifies = 0;
  Profile? activated;

  @override
  Future<Profile> importText(String text) async {
    if (importError != null) throw importError!;
    return Profile.normal(label: 'Imported');
  }

  @override
  Future<void> activate(Profile profile) async => activated = profile;

  @override
  Future<bool> verify() async {
    verifies++;
    return verdicts.isEmpty ? true : verdicts.removeAt(0);
  }
}

const _link = 'vless://id@host.example:443?type=xhttp#qde-xhttp';

void main() {
  late _FakePort port;
  late ProviderContainer container;

  setUp(() {
    port = _FakePort();
    container = ProviderContainer(
      overrides: [onboardingPortProvider.overrideWithValue(port)],
    );
    addTearDown(container.dispose);
  });

  Onboarding flow() => container.read(onboardingProvider.notifier);
  OnboardingState state() => container.read(onboardingProvider);

  test(
    'a working link goes through every step and hands over to Home',
    () async {
      await flow().submit(_link);
      expect(port.activated, isNotNull);
      expect(port.tunnel.starts, 1);
      expect(port.verifies, 1);
      expect(state().active, isFalse);
    },
  );

  test('the link step shows the protocol and the server name', () async {
    port.verdicts.add(false);
    await flow().submit(_link);
    expect(state().linkValue, 'vless · qde-xhttp');
    expect(state().serverName, 'qde-xhttp');
  });

  test(
    'an unrecognised link fails on the first step and keeps the text',
    () async {
      port.importError = const ProfileImportError('No servers found');
      await flow().submit('hello');
      expect(state().error, OnboardingError.link);
      expect(state().reason, 'No servers found');
      expect(state().step(OnboardingStep.link), OnboardingStepState.failed);
      expect(port.tunnel.starts, 0);
      flow().edit();
      expect(state().active, isFalse);
      expect(state().text, 'hello');
    },
  );

  test(
    'a refused VPN fails on the permission step; Allow starts again',
    () async {
      port.tunnel.up = false;
      await flow().submit(_link);
      expect(state().error, OnboardingError.permission);
      expect(state().step(OnboardingStep.link), OnboardingStepState.ok);
      expect(
        state().step(OnboardingStep.permission),
        OnboardingStepState.failed,
      );
      port.tunnel.up = true;
      await flow().retry();
      expect(port.tunnel.starts, 2);
      expect(state().active, isFalse);
    },
  );

  test('a failed check keeps the tunnel and Retry checks again only', () async {
    port.verdicts.addAll([false, true]);
    await flow().submit(_link);
    expect(state().error, OnboardingError.check);
    expect(state().step(OnboardingStep.tunnel), OnboardingStepState.ok);
    expect(state().step(OnboardingStep.internet), OnboardingStepState.failed);
    await flow().retry();
    expect(port.tunnel.starts, 1);
    expect(port.verifies, 2);
    expect(state().active, isFalse);
  });

  test('cancel stops the start and a late answer changes nothing', () async {
    port.tunnel.hold = Completer<bool>();
    final run = flow().submit(_link);
    await Future<void>.delayed(Duration.zero);
    expect(state().busy, isTrue);
    await flow().cancel();
    expect(port.tunnel.stops, 1);
    port.tunnel.hold!.complete(true);
    await run;
    expect(state().active, isFalse);
    expect(port.verifies, 0);
  });

  test('describes a subscription by its host', () {
    final d = describeImported(
      'https://sub.example.com/x',
      Profile.normal(label: 'sub'),
    );
    expect(d.value, 'https · sub.example.com');
  });

  group('Home power button', () {
    late _FakeTunnel tunnel;

    setUp(() {
      tunnel = _FakeTunnel();
      container = ProviderContainer(
        overrides: [tunnelControlProvider.overrideWithValue(tunnel)],
      );
      addTearDown(container.dispose);
    });

    test('connecting shows until the start settles', () async {
      tunnel.hold = Completer<bool>();
      final starting = container.read(homeStartingProvider.notifier).toggle();
      expect(container.read(homeStartingProvider), isTrue);
      tunnel.hold!.complete(true);
      await starting;
      expect(container.read(homeStartingProvider), isFalse);
    });

    test(
      'a tap while connecting cancels; a tap while on disconnects',
      () async {
        tunnel.hold = Completer<bool>();
        final notifier = container.read(homeStartingProvider.notifier);
        final starting = notifier.toggle();
        await notifier.toggle();
        expect(tunnel.stops, 1);
        tunnel.hold!.complete(false);
        await starting;
        tunnel
          ..hold = null
          ..isStart = true;
        await notifier.toggle();
        expect(tunnel.stops, 2);
        expect(tunnel.starts, 1);
      },
    );
  });
}
