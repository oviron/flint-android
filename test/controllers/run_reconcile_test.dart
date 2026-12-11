import 'dart:math';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/service.dart' show TunnelPhase;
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

  for (var seed = 0; seed < 60; seed++) {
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
  // The service began a start of its own after the last wish: what runs is
  // then the service's word, not a wish's.
  var serviceLast = false;

  // A start that throws is the start's own error, told to its caller.
  void ask(String step, Future<void> Function() run, {bool wish = false}) {
    steps.add(step);
    if (wish) serviceLast = false;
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

  Future<void> settle() =>
      h.read(statusQueueProvider).run(() async {}).timeout(_wait);

  // The app opens with no wish while the service restores a tunnel it
  // began bringing back before Flutter connected: it is left alone.
  final restoring = !autoRun && random.nextInt(3) == 0;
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
    switch (random.nextInt(11)) {
      case 0 || 1:
        ask('on', () => h.run.want(true), wish: true);
      case 2:
        ask('off', () => h.run.want(false), wish: true);
      case 3:
        final r = request++;
        ask(
          'tile on $r',
          () => h.run.want(true, source: WishSource.service, request: r),
          wish: true,
        );
      case 4:
        final r = request++;
        ask(
          'tile off $r',
          () => h.run.want(false, source: WishSource.service, request: r),
          wish: true,
        );
      case 5:
        ask('recover', () => h.run.recover(request: request++));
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
        steps.add('service starts (${phase.name})');
        serviceLast = true;
        h.service.nativeStarting = true;
        h.read(tunnelPhaseProvider.notifier).set(phase);
      case 10:
        await settle();
        steps.add('consent');
        await consent();
    }
    for (var t = random.nextInt(4); t > 0; t--) {
      await Future<void>.delayed(Duration.zero);
    }
  }
  await Future.wait(pending).timeout(_wait);
  await settle();
  // The person answers a dialog still open.
  await consent();
  // The service brings back a tunnel lost with the core, as it does.
  if (h.read(tunnelRunProvider).lostToCrash) {
    steps.add('recover');
    await h.run.recover().catchError((Object _) {}).timeout(_wait);
  }

  final wish = h.read(statusQueueProvider).wish;
  final reason = '#$seed: ${steps.join(', ')} → $wish';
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

// As the core's process dies with the tunnel: CoreManager hears the crash,
// then the service says the tunnel is down.
Future<void> _crash(Harness h) {
  h.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
  h.read(tunnelRunProvider.notifier).coreDied();
  h.core
    ..connected = false
    ..listening = false;
  h.service.runTime = null;
  return h.run.applyRunState(null);
}
