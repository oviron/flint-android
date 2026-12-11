import 'dart:async';

import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flutter_test/flutter_test.dart';

// A network rule's profile switches with the app open, and the rules mirror
// that shows the active profile to the service. The service takes the
// profile a switch ended with for the rule's only while the mirror on disk
// shows it too.
void main() {
  late List<String> events;
  late RuleSwitches switches;
  var active = 1;

  setUp(() {
    events = [];
    active = 1;
    switches = RuleSwitches(
      writeMirror: () async {
        await Future<void>.delayed(Duration.zero);
        events.add('mirror $active');
      },
      settle: (request, profileId) async =>
          events.add('settled $request $profileId'),
    );
  });

  // A switch to [target] that ends when [done] completes.
  Future<void> switchTo(int request, int target, Future<void> done) =>
      switches.run(request, (settled) async {
        events.add('switch $request');
        await done;
        active = target;
        await settled(target);
      });

  // A mirror write of the app's own, as on a profile picked by hand.
  Future<void> write() async {
    await switches.idle();
    events.add('write $active');
  }

  test('the service hears where a switch ended only once the mirror on disk '
      'shows it', () async {
    await switchTo(9, 2, Future.value());
    expect(events, ['switch 9', 'mirror 2', 'settled 9 2']);
  });

  test('a write waiting for a switch also waits for one that starts '
      'meanwhile', () async {
    final first = Completer<void>();
    final second = Completer<void>();
    final a = switchTo(9, 2, first.future);
    final waiting = write();
    await pumpEventQueue();
    final b = switchTo(10, 3, second.future);

    first.complete();
    await a;
    await pumpEventQueue();
    expect(events, isNot(contains('write 2')));

    second.complete();
    await Future.wait([b, waiting]);
    expect(events, [
      'switch 9',
      'mirror 2',
      'settled 9 2',
      'switch 10',
      'mirror 3',
      'settled 10 3',
      'write 3',
    ]);
  });

  test('a switch that fails lets the next one and the writes go on', () async {
    final failed = switches.run(9, (_) async => throw StateError('gone'));
    await switchTo(10, 3, Future.value());
    await failed;
    await write();
    expect(events.last, 'write 3');
  });

  // A Wi-Fi rule turns the VPN on with its profile: the start waits for the
  // switch. The phone moves meanwhile to cellular, whose rule turns it off.
  // The service, with the tunnel already down, has nothing to stop, but it
  // tells the decision, and the start that belonged to the Wi-Fi goes.
  group('the start a switch carries', () {
    late EngineDecisions decisions;
    late List<int> starts;

    NetworkRuleStatus status(int number, NetworkDecision decision) =>
        NetworkRulesPlugin.parseStatus({
          'type': decision == NetworkDecision.start ? 'WIFI' : 'CELLULAR',
          'decision': decision == NetworkDecision.start ? 'START' : 'STOP',
          'number': number,
        });

    setUp(() {
      decisions = EngineDecisions();
      starts = [];
    });

    // The switch decision [number] handed over; [during] runs while the
    // profile is applied.
    Future<void> switchFor(int number, {void Function()? during}) =>
        switchForNetworkRule(
          2,
          request: 9,
          current: () => 1,
          lastApplied: () async => 1,
          settled: (_) async {},
          switchProfile: (_, {fallbackProfileId}) async {
            during?.call();
            return true;
          },
          thenStart: (request) async => starts.add(request),
          startStands: () => decisions.startStands(number),
        );

    test('runs once the switch ends', () async {
      decisions.heard(status(4, NetworkDecision.start));
      await switchFor(4);
      expect(starts, [9]);
    });

    test('is dropped when a later decision turns the VPN off', () async {
      decisions.heard(status(4, NetworkDecision.start));
      await switchFor(
        4,
        during: () => decisions.heard(status(5, NetworkDecision.stop)),
      );
      expect(starts, isEmpty);
    });

    test('is dropped when a later decision leaves the VPN as it is', () async {
      decisions.heard(status(4, NetworkDecision.start));
      await switchFor(
        4,
        during: () => decisions.heard(
          NetworkRulesPlugin.parseStatus({'decision': 'LEAVE', 'number': 5}),
        ),
      );
      expect(starts, isEmpty);
    });

    // A later decision that wants it on as well, the same network read again
    // say, hands over no switch of its own: the start stands.
    test('stands when a later decision wants the VPN on too', () async {
      await switchFor(
        4,
        during: () => decisions.heard(status(5, NetworkDecision.start)),
      );
      expect(starts, [9]);
    });

    // The person turned it off by hand meanwhile: the service says so with
    // the same decision's number.
    test('is dropped when the VPN was turned off by hand meanwhile', () async {
      decisions.heard(status(4, NetworkDecision.start));
      await switchFor(
        4,
        during: () => decisions.heard(
          NetworkRulesPlugin.parseStatus({
            'decision': 'START',
            'number': 4,
            'override': 'VPN_OFF',
          }),
        ),
      );
      expect(starts, isEmpty);
    });

    // Told out of turn: an older decision does not undo a newer one.
    test('a decision heard late does not count over a newer one', () {
      decisions.heard(status(6, NetworkDecision.start));
      decisions.heard(status(5, NetworkDecision.stop));
      expect(decisions.startStands(4), isTrue);
    });
  });
}
