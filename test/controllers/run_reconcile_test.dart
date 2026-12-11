import 'dart:math';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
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
  final h = random.nextBool() ? harness(settings: _autoRun) : harness();
  final steps = <String>[];
  final pending = <Future<void>>[];
  var request = 100;

  // A start that throws is the start's own error, told to its caller.
  void ask(String step, Future<void> Function() run) {
    steps.add(step);
    pending.add(run().catchError((Object _) {}));
  }

  Future<void> settle() =>
      h.read(statusQueueProvider).run(() async {}).timeout(_wait);

  await h.controller.launch();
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
    switch (random.nextInt(9)) {
      case 0 || 1:
        ask('on', () => h.run.want(true));
      case 2:
        ask('off', () => h.run.want(false));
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
    }
    for (var t = random.nextInt(4); t > 0; t--) {
      await Future<void>.delayed(Duration.zero);
    }
  }
  await Future.wait(pending).timeout(_wait);
  await settle();
  // The service brings back a tunnel lost with the core, as it does.
  if (h.read(tunnelRunProvider).lostToCrash) {
    steps.add('recover');
    await h.run.recover().catchError((Object _) {}).timeout(_wait);
  }

  final wish = h.read(statusQueueProvider).wish;
  final on = wish?.on ?? false;
  final reason = '#$seed: ${steps.join(', ')} → $wish';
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
