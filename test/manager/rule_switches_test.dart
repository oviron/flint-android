import 'dart:async';

import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flutter/services.dart';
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

  // A Wi-Fi rule turns the VPN on with profile 2: the start waits for the
  // switch, then for its turn in the run lane. Whether it still stands is
  // asked when the turn comes (RunWish.stands), against the decisions the
  // service told meanwhile.
  // A switch waits in the queue behind another; meanwhile the person turns
  // the VPN off in Android's settings (a revoke: VPN_OFF), or a later
  // decision comes. When its turn comes the switch is checked as the start
  // it may carry is: overridden or superseded, it changes no profile.
  group('a queued switch', () {
    late EngineDecisions decisions;
    late List<String> events;

    void heard(int number, {String? override}) => decisions.heard(
      NetworkRulesPlugin.parseStatus({
        'decision': 'START',
        'number': number,
        'profileId': 2,
        'override': ?override,
      }),
    );

    Future<void> switchFor(int number) => switchForNetworkRule(
      2,
      request: 9,
      current: () => 1,
      lastApplied: () async => 1,
      settled: (profileId) async => events.add('settled $profileId'),
      dropped: (running) async => events.add('dropped $running'),
      switchProfile: (id, {fallbackProfileId}) async {
        events.add('switch $id');
        return true;
      },
      thenStart: (request) async => events.add('start'),
      stands: () => decisions.switchStands(number),
    );

    setUp(() {
      decisions = EngineDecisions();
      events = [];
      heard(4);
    });

    test('is carried out while its decision is the latest', () async {
      await switchFor(4);
      // The fake keeps profile 1 running: the one before, said as where it ended.
      expect(events, ['switch 2', 'settled 1', 'start']);
    });

    test('is dropped once the VPN was turned off by hand', () async {
      heard(4, override: 'VPN_OFF');
      await switchFor(4);
      // Nothing switched, nothing started, and the service told it was
      // dropped (not that it ended), with the profile that runs: it expects
      // that one, not taken for a pick by hand, and a later pick is.
      expect(events, ['dropped 1']);
    });

    test('is dropped once a later decision came', () async {
      heard(5);
      await switchFor(4);
      expect(events, ['dropped 1']);
    });

    // The profile the core runs, not the one picked in the app: one picked
    // while its apply is still on its way may be refused and taken back, and
    // that taking back must not read as a pick by hand.
    test('names the profile the core runs, not the one picked', () async {
      heard(5);
      await switchForNetworkRule(
        2,
        request: 9,
        current: () => 3,
        lastApplied: () async => 1,
        settled: (profileId) async => events.add('settled $profileId'),
        dropped: (running) async => events.add('dropped $running'),
        switchProfile: (id, {fallbackProfileId}) async => true,
        stands: () => decisions.switchStands(4),
      );
      expect(events, ['dropped 1']);
    });
  });

  group('the start a switch carries', () {
    late EngineDecisions decisions;

    void heard(
      int number,
      String decision, {
      int? profileId,
      bool held = false,
      String? override,
    }) => decisions.heard(
      NetworkRulesPlugin.parseStatus({
        'decision': decision,
        'number': number,
        'profileId': ?profileId,
        'held': held,
        'override': ?override,
      }),
    );

    // The start that decision 4 handed over with its switch to profile 2.
    bool stands() => decisions.startStands(4, profileId: 2);

    setUp(() {
      decisions = EngineDecisions();
      heard(4, 'START', profileId: 2);
    });

    test('stands while no later decision says otherwise', () {
      expect(stands(), isTrue);
    });

    // The phone moved to cellular, whose rule keeps the VPN off; with the
    // tunnel down the service had nothing to stop.
    test('goes when a later decision turns the VPN off', () {
      heard(5, 'STOP');
      expect(stands(), isFalse);
    });

    test('goes when a later decision leaves the VPN as it is', () {
      heard(5, 'LEAVE');
      expect(stands(), isFalse);
    });

    test('goes when the VPN was turned off by hand meanwhile', () {
      heard(4, 'START', profileId: 2, override: 'VPN_OFF');
      expect(stands(), isFalse);
    });

    // A later rule wants the VPN on with profile 3, which the app could not
    // build: the service holds that start, and profile 2's must not run in
    // its place.
    test('goes when a later decision holds its start', () {
      heard(5, 'START', profileId: 3, held: true);
      expect(stands(), isFalse);
    });

    // Profile 3's own switch carries its own start.
    test('goes when a later decision wants another profile', () {
      heard(5, 'START', profileId: 3);
      expect(stands(), isFalse);
    });

    // The same network read again, or a rule that picks no profile: no
    // switch of its own carries a start, and this one stands.
    test('stands when a later decision wants it on as it is', () {
      heard(5, 'START', profileId: 2);
      expect(stands(), isTrue);
      heard(6, 'START');
      expect(stands(), isTrue);
    });

    // Told out of turn: an older decision does not undo a newer one.
    test('a decision heard late does not count over a newer one', () {
      heard(6, 'START', profileId: 2);
      heard(5, 'STOP');
      expect(stands(), isTrue);
    });

    // A rule that leaves the VPN as it is, with profile 3, came while an
    // older decision's rebuild had the tunnel down: the service restarts it
    // with profile 3, handing the start over under decision 5's number. The
    // decision does not want a start of its own, but this handover carries
    // one, and the guard it gets lets it go.
    test(
      'a start the latest decision hands over stands, leave as is or not',
      () {
        heard(5, 'LEAVE', profileId: 3);
        // Before it hands one over, a start of decision 5 does not stand.
        expect(decisions.startStands(5, profileId: 3), isFalse);
        final guard = ruleStartGuard(decisions, 5, profileId: 3);
        expect(guard!(), isTrue);
        // Turned off by hand meanwhile, or a later decision: it goes.
        heard(5, 'LEAVE', profileId: 3, override: 'VPN_OFF');
        expect(guard(), isFalse);
        heard(6, 'LEAVE', profileId: 3);
        expect(guard(), isFalse);
      },
    );
  });

  // The app's own start (the launch's auto-start) while the rules are on:
  // the current decision owns on and off, so it goes ahead only where the
  // rules do not keep the VPN off.
  group('a start of the app\'s own', () {
    late EngineDecisions decisions;

    void heard(
      int number,
      String decision, {
      int? profileId,
      bool held = false,
      String? override,
    }) => decisions.heard(
      NetworkRulesPlugin.parseStatus({
        'decision': decision,
        'number': number,
        'profileId': ?profileId,
        'held': held,
        'override': ?override,
      }),
    );

    setUp(() => decisions = EngineDecisions());

    // After a force-stop the rules' service is not running yet: no status
    // is not a decision, and against one unknown the VPN stays off until
    // the rules' first decision.
    test('does not go ahead before a status was heard', () {
      expect(decisions.allowsOwnStart(), isFalse);
    });

    test('is known once a status is heard', () async {
      expect(decisions.known, isFalse);
      heard(1, 'STOP');
      expect(decisions.known, isTrue);
      await decisions.whenKnown().timeout(const Duration(seconds: 5));
    });

    test('is waited for no longer than its bound', () async {
      decisions.statusWait = const Duration(milliseconds: 10);
      await decisions.whenKnown().timeout(const Duration(seconds: 5));
      expect(decisions.known, isFalse);
    });

    test('goes ahead where the rules want the VPN on or leave it', () {
      heard(1, 'START', profileId: 2);
      expect(decisions.allowsOwnStart(), isTrue);
      heard(2, 'LEAVE');
      expect(decisions.allowsOwnStart(), isTrue);
    });

    test('does not where the rules keep the VPN off', () {
      heard(1, 'START', profileId: 2);
      heard(2, 'STOP');
      expect(decisions.allowsOwnStart(), isFalse);
    });

    test('does not where the rules hold their start back', () {
      heard(1, 'START', profileId: 3, held: true);
      expect(decisions.allowsOwnStart(), isFalse);
    });

    test('follows the person\'s change by hand on this network', () {
      heard(1, 'STOP', override: 'VPN_ON');
      expect(decisions.allowsOwnStart(), isTrue);
      heard(1, 'START', override: 'VPN_OFF');
      expect(decisions.allowsOwnStart(), isFalse);
    });
  });

  // The rules' service may not run yet (after a force-stop): it is started
  // before the status is read, so no status means none decided yet.
  group('the status read as the app opens', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('io.github.oviron.flint/network_rules');
    late List<String> asked;
    Map<String, dynamic>? status;

    setUp(() {
      asked = [];
      status = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            asked.add(call.method);
            return call.method == 'getStatus' ? status : true;
          });
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    test(
      'starts the rules\' service first, and none read is not known',
      () async {
        final decisions = EngineDecisions();

        await readRulesStatus(const NetworkRulesPlugin(), decisions.heard);

        expect(asked, ['setEnabled', 'getStatus']);
        expect(decisions.known, isFalse);
      },
    );

    test('a status read is heard', () async {
      final decisions = EngineDecisions();
      status = {'decision': 'STOP', 'number': 3};

      await readRulesStatus(const NetworkRulesPlugin(), decisions.heard);

      expect(decisions.known, isTrue);
      expect(decisions.allowsOwnStart(), isFalse);
    });
  });
}
