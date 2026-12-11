import 'dart:math';

import 'package:flint/enum/enum.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/plugins/service.dart' show TunnelPhase;
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_harness.dart';

// Random interleavings of what is asked of the tunnel (the person's starts
// and stops, the tile's, the service's recoveries, rebuilds, refused
// applies) and of what happens to it (listeners that do not open, a
// service that does not take the start, the core's process dying): whatever
// order the lane carries them out in, what runs ends as the last wish says.
// A start that did not run turns the wish off on its own behalf.
void main() {
  setUpHome();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (var seed = 0; seed < 200; seed++) {
    test('interleaving #$seed ends as the last wish says', () async {
      await _interleaving(seed).timeout(const Duration(seconds: 20));
    });
  }
}

const _autoRun = AppSettingProps(
  disclaimerAccepted: true,
  crashReports: false,
  usageStats: false,
  autoRun: true,
);

Future<void> _interleaving(int seed) async {
  final random = Random(seed);
  final autoRun = random.nextBool();
  final h = autoRun ? harness(settings: _autoRun) : harness();
  final steps = <String>[];
  final pending = <Future<void>>[];
  var request = 100;
  // The service began a start of its own after the last stop asked for:
  // only such a stop ends it (a start, or one that did not run, does not),
  // so what runs is then the service's word, not a wish's.
  var serviceLast = false;
  final decisions = <_Decision>[];

  // A start that throws is the start's own error, told to its caller.
  // Since the service's own start began: whether a stop was asked for,
  // and how many of its starts a stop had cancelled before. Only a stop
  // asked for may cancel it.
  var stopSinceService = false;
  var cancelsBefore = 0;
  void checkServiceStart() => expect(
    h.service.nativeCancels == cancelsBefore || stopSinceService,
    isTrue,
    reason:
        '#$seed: ${steps.join(', ')}: the service\'s own start ended '
        'by no stop asked for',
  );

  void ask(String step, Future<void> Function() run, {bool stop = false}) {
    steps.add(step);
    if (stop) {
      serviceLast = false;
      stopSinceService = true;
    }
    pending.add(run().catchError((Object _) {}));
  }

  // Android's consent answered: the service's own start comes up unless a
  // stop cancelled it.
  Future<void> consent() async {
    h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.none);
    if (!h.service.consent()) return;
    steps.add('(it comes up)');
    h.core.listening = true;
    await h.run.applyRunState(h.service.runTime);
  }

  // Every turn asked for so far is through: a wish's turn joins the lane
  // once the launch's gate lets it.
  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await h.read(statusQueueProvider).run(() async {}).timeout(_wait);
  }

  // The app opens with no wish while the service restores a tunnel it
  // began bringing back before Flutter connected: it is left alone.
  final restoring = !autoRun && random.nextInt(3) == 0;
  // With auto-start on and the rules on, the network's rule keeps the VPN
  // off: the launch's own start does not override it.
  final rulesKeepOff = autoRun && random.nextInt(3) == 0;
  if (rulesKeepOff) {
    steps.add('opens where the rules keep it off');
    h.read(networkRulesSettingsProvider.notifier).setEnabled(true);
    h
        .read(engineDecisionsProvider)
        .heard(
          NetworkRulesPlugin.parseStatus({'decision': 'STOP', 'number': 1}),
        );
  }
  if (restoring) {
    steps.add('opens while the service restores');
    serviceLast = true;
    h.service.nativeStarting = true;
    h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);
  }
  await h.controller.launch();
  if (restoring) {
    expect(h.service.stops, isEmpty, reason: '#$seed: the launch stopped it');
  }
  if (rulesKeepOff) {
    expect(calls, isNot(contains('service.start')), reason: '#$seed: rules');
  }
  for (var i = 4 + random.nextInt(9); i > 0; i--) {
    // What the next start meets.
    switch (random.nextInt(8)) {
      case 0:
        steps.add('(listeners refuse)');
        h.core.listenerAnswers.add(false);
      case 1:
        steps.add('(service throws)');
        h.service.startThrows = StateError('binder gone');
    }
    switch (random.nextInt(13)) {
      case 0 || 1:
        ask('on', () => h.run.want(true));
      case 2:
        ask('off', () => h.run.want(false), stop: true);
      case 3:
        final r = request++;
        ask(
          'tile on $r',
          () => h.run.want(true, source: WishSource.service, request: r),
        );
      case 4:
        final r = request++;
        ask(
          'tile off $r',
          () => h.run.want(false, source: WishSource.service, request: r),
          stop: true,
        );
      case 5:
        // The service recovers a tunnel it ran; with nothing ever asked of
        // it here, there is none it knows of.
        if (h.read(statusQueueProvider).wish != null) {
          ask('recover', () => h.run.recover(request: request++));
        }
      case 6:
        ask('rebuild', h.run.rebuild);
      case 7:
        ask('refused', h.run.refused);
      case 8:
        // Between turns, as the lane runs them one at a time.
        await settle();
        steps.add('crash');
        await _crash(h);
      case 9:
        // A restore, or the tile's start without the app, waiting for
        // Android's consent: Dart sees only its phase.
        await settle();
        if (h.service.runTime != null || h.service.nativeStarting) break;
        final phase = random.nextBool()
            ? TunnelPhase.restoring
            : TunnelPhase.consent;
        checkServiceStart();
        steps.add('service starts (${phase.name})');
        serviceLast = true;
        stopSinceService = false;
        cancelsBefore = h.service.nativeCancels;
        h.service.nativeStarting = true;
        // What an earlier start waited for is over by now.
        h.read(tunnelPhaseProvider.notifier)
          ..set(TunnelPhase.none)
          ..set(phase);
      case 10:
        await settle();
        steps.add('consent');
        await consent();
      case 11:
        // A network rule's start, carried by its switch: it stands while no
        // later decision says otherwise.
        final r = request++;
        final decision = _Decision();
        decisions.add(decision);
        ask(
          'rule on $r',
          () => h.run.want(
            true,
            source: WishSource.service,
            request: r,
            stands: () => decision.stands,
          ),
        );
        if (random.nextBool()) {
          // Before its turn, with the tunnel down: no stop comes.
          steps.add('(the rule turns at once)');
          decision.stands = false;
        }
      case 12:
        // A later decision keeps the VPN off: no rule's start stands any
        // more, and the service stops the tunnel only if it is up.
        steps.add('the rule turns');
        for (final decision in decisions) {
          decision.stands = false;
        }
        if (h.service.runTime != null) {
          final r = request++;
          ask(
            'rule off $r',
            () => h.run.want(false, source: WishSource.service, request: r),
            stop: true,
          );
        }
    }
    for (var t = random.nextInt(4); t > 0; t--) {
      await Future<void>.delayed(Duration.zero);
    }
  }
  await Future.wait(pending).timeout(_wait);
  await settle();
  checkServiceStart();
  // The person answers a dialog still open.
  await consent();
  // The service brings back a tunnel lost with the core, as it does.
  if (h.read(tunnelRunProvider).lostToCrash) {
    steps.add('recover');
    await h.run.recover().catchError((Object _) {}).timeout(_wait);
  }

  final wish = h.read(statusQueueProvider).wish;
  final reason = '#$seed: ${steps.join(', ')} → $wish';
  // The last word is one that still stands: a rule's start a later decision
  // does not want gives it back to the wish before it.
  expect(wish?.stands?.call() ?? true, isTrue, reason: '$reason: stands');
  if (serviceLast) {
    // Newer than any wish: Dart shows what the service runs.
    expect(h.read(isStartProvider), h.service.runTime != null, reason: reason);
    return;
  }
  final on = wish?.on ?? false;
  expect(h.read(isStartProvider), on, reason: reason);
  expect(h.service.runTime != null, on, reason: '$reason: the service');
  expect(h.core.listening, on, reason: '$reason: the listeners');
  if (on) expect(h.core.connected, isTrue, reason: '$reason: the core');
}

const _wait = Duration(seconds: 5);

class _Decision {
  var stands = true;
}

// As the core's process dies with the tunnel: CoreManager hears the crash,
// then the service says the tunnel is down. A core not connected has no
// process to lose.
Future<void> _crash(Harness h) async {
  if (h.read(coreStatusProvider) != CoreStatus.connected) return;
  h.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
  h.read(tunnelRunProvider.notifier).coreDied();
  h.core
    ..connected = false
    ..listening = false;
  h.service.runTime = null;
  await h.run.applyRunState(null);
}
