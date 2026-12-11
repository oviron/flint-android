import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/quickstart_verification.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/tunnel_phase.dart';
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
  bool vpnEnabled = true;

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
  String? activateFailure;
  String? importedLabel;

  @override
  Future<Profile> importText(String text) async {
    if (importError != null) throw importError!;
    return Profile.normal(label: 'Imported');
  }

  @override
  Future<Profile> importFile(Uint8List bytes, String name) async {
    importedLabel = name;
    return Profile.normal(label: name);
  }

  int batteryAsks = 0;

  @override
  int? portTaken;

  @override
  void askBatteryExemption() => batteryAsks++;

  bool activateKept = false;
  bool activateNoServers = false;
  int activations = 0;

  @override
  Future<Activation> activate(Profile profile) async {
    activated = profile;
    activations++;
    final failure = activateFailure;
    activateFailure = null;
    return Activation(
      failure,
      kept: activateKept,
      noServers: activateNoServers,
    );
  }

  // Read before [verdicts]: what the next checks say beyond yes or no.
  final List<QuickStartVerifyStatus> statuses = [];

  @override
  Future<QuickStartVerifyStatus> verify() async {
    verifies++;
    if (statuses.isNotEmpty) return statuses.removeAt(0);
    final ok = verdicts.isEmpty ? true : verdicts.removeAt(0);
    return ok ? QuickStartVerifyStatus.verified : QuickStartVerifyStatus.failed;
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

  test(
    'a tunnel that passes nothing is said so, and Retry checks again',
    () async {
      port.statuses.addAll([
        QuickStartVerifyStatus.tunnelBroken,
        QuickStartVerifyStatus.verified,
      ]);
      await flow().submit(_link);
      expect(state().error, OnboardingError.tunnel);
      expect(state().step(OnboardingStep.internet), OnboardingStepState.failed);
      expect(port.batteryAsks, 0);
      await flow().retry();
      expect(port.tunnel.starts, 1);
      expect(port.verifies, 2);
      expect(state().active, isFalse);
    },
  );

  test(
    'a VPN turned off during the check is said so, and Retry connects again',
    () async {
      port.statuses.addAll([
        QuickStartVerifyStatus.stopped,
        QuickStartVerifyStatus.verified,
      ]);
      await flow().submit(_link);
      expect(state().active, isTrue);
      expect(state().error, OnboardingError.stopped);
      expect(state().step(OnboardingStep.tunnel), OnboardingStepState.failed);
      expect(
        state().step(OnboardingStep.internet),
        OnboardingStepState.waiting,
      );
      expect(port.batteryAsks, 0);
      port.tunnel.isStart = false;
      await flow().retry();
      expect(port.tunnel.starts, 2);
      expect(port.verifies, 2);
      expect(state().active, isFalse);
    },
  );

  for (final vpn in [true, false]) {
    test(
      'the battery is asked after a check that worked '
      '(${vpn ? 'VPN' : '«Только порт»'}), not after one that failed',
      () async {
        port.tunnel.vpnEnabled = vpn;
        port.verdicts.add(false);
        await flow().submit(_link);
        expect(port.batteryAsks, 0);
        await flow().retry();
        expect(state().active, isFalse);
        expect(port.batteryAsks, 1);
      },
    );
  }

  test(
    'a port another program holds is said so, and asks for nothing',
    () async {
      port.tunnel
        ..vpnEnabled = false
        ..up = false;
      port.portTaken = 7890;
      await flow().submit(_link);
      expect(state().error, OnboardingError.port);
      expect(state().reason, '7890');
      expect(port.verifies, 0);
      expect(port.batteryAsks, 0);
    },
  );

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

  test(
    'a profile the core refuses fails on the link step, no tunnel',
    () async {
      port.activateFailure = 'unknown key tun.stack';
      await flow().submit(_link);
      expect(state().error, OnboardingError.link);
      expect(state().reason, 'unknown key tun.stack');
      expect(state().step(OnboardingStep.link), OnboardingStepState.failed);
      expect(port.tunnel.starts, 0);
    },
  );

  test('a clean first run asks for the battery exemption once it is '
      'connected and checked', () async {
    port.verdicts.add(true);
    await flow().submit(_link);
    expect(state().active, isFalse);
    expect(port.batteryAsks, 1);
  });

  test('a check that fails or is cancelled asks nothing', () async {
    port.verdicts.add(false);
    await flow().submit(_link);
    expect(state().error, OnboardingError.check);
    await flow().cancel();
    expect(port.batteryAsks, 0);
  });

  test('a subscription that did not download is a network failure', () async {
    port.importError = const ProfileImportError('Network error', network: true);
    await flow().submit(_link);
    expect(state().error, OnboardingError.network);
    expect(state().reason, 'Network error');
    expect(port.tunnel.starts, 0);
  });

  test('the link step runs until the profile is applied', () async {
    final applied = Completer<String?>();
    final slow = _SlowPort(applied);
    container = ProviderContainer(
      overrides: [onboardingPortProvider.overrideWithValue(slow)],
    );
    addTearDown(container.dispose);
    final run = flow().submit(_link);
    await Future<void>.delayed(Duration.zero);
    expect(state().step(OnboardingStep.link), OnboardingStepState.running);
    applied.complete(null);
    await run;
    expect(state().active, isFalse);
  });

  // A file goes to the core as it is: `"proxies":` with quotes is valid
  // YAML that the link recognisers do not take.
  test('a file goes through the same steps under its own name', () async {
    await flow().submitFile(
      Uint8List.fromList(utf8.encode('"proxies":\n  - {name: a}\n')),
      'home.yaml',
    );
    expect(port.importedLabel, 'home.yaml');
    expect(state().active, isFalse);
    expect(port.tunnel.starts, 1);
  });

  test('«Изменить» keeps the input open with the text', () async {
    port.importError = const ProfileImportError('No servers found');
    await flow().submit('hello');
    flow().edit();
    expect(state().editing, isTrue);
    expect(state().text, 'hello');
    await flow().cancel();
    expect(state().editing, isFalse);
  });

  test(
    'a port-only start never claims the VPN or Android permission',
    () async {
      port.tunnel.vpnEnabled = false;
      port.verdicts.add(false);
      await flow().submit(_link);
      expect(state().portOnly, isTrue);
      expect(state().step(OnboardingStep.permission), OnboardingStepState.ok);
    },
  );

  test('cancelling an import keeps a VPN that was already running', () async {
    port.tunnel.isStart = true;
    final applied = Completer<String?>();
    final slow = _SlowPort(applied)..tunnel.isStart = true;
    container = ProviderContainer(
      overrides: [onboardingPortProvider.overrideWithValue(slow)],
    );
    addTearDown(container.dispose);
    final run = flow().submit(_link);
    await Future<void>.delayed(Duration.zero);
    expect(state().busy, isTrue);
    await flow().cancel();
    applied.complete(null);
    await run;
    expect(slow.tunnel.stops, 0);
  });

  test(
    'a start made by an earlier import is not stopped by a later one',
    () async {
      final applied = Completer<String?>();
      final slow = _GatedPort();
      container = ProviderContainer(
        overrides: [onboardingPortProvider.overrideWithValue(slow)],
      );
      addTearDown(container.dispose);
      await flow().submit(_link);
      expect(slow.tunnel.isStart, isTrue);
      slow.gate = applied;
      final second = flow().submit(_link);
      await Future<void>.delayed(Duration.zero);
      await flow().cancel();
      applied.complete(null);
      await second;
      expect(slow.tunnel.stops, 0);
    },
  );

  test('a profile with no servers is applied, not a failure', () async {
    port.activateNoServers = true;
    await flow().submit(_link);
    expect(state().error, isNull);
    expect(port.tunnel.starts, 1);
    expect(port.verifies, 1);
  });

  test('the link step says the profile has no servers', () async {
    port
      ..activateNoServers = true
      ..verdicts.add(false);
    await flow().submit(_link);
    expect(state().noServers, isTrue);
    expect(state().step(OnboardingStep.link), OnboardingStepState.ok);
  });

  group('waiting for the apply', () {
    test('a refusal removes the imported profile', () async {
      var discarded = 0;
      final result = await settleImported(
        applied: Future.value((
          failure: 'bad key',
          unanswered: false,
          noServers: false,
        )),
        wait: const Duration(seconds: 1),
        discard: () async => discarded++,
        timeoutReason: 'late',
      );
      expect(result.failure, 'bad key');
      expect(result.kept, isFalse);
      expect(discarded, 1);
    });

    test('a timeout keeps the profile the core is still applying', () async {
      var discarded = 0;
      final applied =
          Completer<({String? failure, bool unanswered, bool noServers})>();
      final result = await settleImported(
        applied: applied.future,
        wait: const Duration(milliseconds: 10),
        discard: () async => discarded++,
        timeoutReason: 'late',
      );
      applied.complete((failure: null, unanswered: false, noServers: false));
      expect(result.failure, 'late');
      expect(result.kept, isTrue);
      expect(discarded, 0);
    });

    // The core stopping answering is not the profile's fault: it was saved
    // and validated, and is applied again once the core answers.
    test('no reply from the core keeps the saved profile', () async {
      var discarded = 0;
      final result = await settleImported(
        applied: Future.value((
          failure: 'No reply',
          unanswered: true,
          noServers: false,
        )),
        wait: const Duration(seconds: 1),
        discard: () async => discarded++,
        timeoutReason: 'late',
      );
      expect(result.kept, isTrue);
      expect(discarded, 0);
    });
  });

  test(
    'a core that did not answer offers to apply the kept profile again',
    () async {
      port
        ..activateFailure = 'No reply from the core'
        ..activateKept = true;
      await flow().submit(_link);
      expect(state().error, OnboardingError.noReply);
      expect(port.tunnel.starts, 0);
      await flow().retry();
      expect(port.activations, 2);
      expect(state().active, isFalse);
    },
  );

  test('describes a subscription by its host', () {
    final d = describeImported(
      'https://sub.example.com/x',
      Profile.normal(label: 'sub'),
    );
    expect(d.value, 'https · sub.example.com');
    expect(
      describeImported(
        'http://10.0.2.2:8791/test.yaml',
        Profile.normal(label: 'sub'),
      ).value,
      'http · 10.0.2.2',
    );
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

    test('a tap while restoring or waiting for consent stops', () async {
      for (final phase in [TunnelPhase.restoring, TunnelPhase.consent]) {
        container.read(tunnelPhaseProvider.notifier).set(phase);
        await container.read(homeStartingProvider.notifier).toggle();
      }
      expect(tunnel.stops, 2);
      expect(tunnel.starts, 0);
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

class _SlowPort extends _FakePort {
  final Completer<String?> applied;

  _SlowPort(this.applied);

  @override
  Future<Activation> activate(Profile profile) =>
      applied.future.then(Activation.new);
}

/// Applies at once until [gate] is set, then waits for it.
class _GatedPort extends _FakePort {
  Completer<String?>? gate;

  @override
  Future<Activation> activate(Profile profile) =>
      (gate?.future ?? Future.value(null)).then(Activation.new);
}
