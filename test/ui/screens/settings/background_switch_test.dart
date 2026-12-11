import 'dart:async';

import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_fakes.dart';

void main() {
  group('Background switches', () {
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('a profile that passes the check is baked with its previous scripts '
        'beside it, for the service to fall back on', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..register(7, {2}, 'old');
      final baked = await buildProvenProfile(
        2,
        build: (id, scripts) async => {'script': scripts[7] ?? 'new'},
        rollbacks: rollbacks,
        check: (_) async => null,
      );
      expect(baked.config['script'], 'new');
      expect(baked.previous!['script'], 'old');
      // Nothing is decided yet: the record waits for a real apply.
      expect(c.read(scriptRollbacksProvider)[7]!.profileIds, {2});
    });

    test('A applied while B is chosen settles A only', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..register(7, {2}, 'old');
      // Profile 1 was being applied when profile 2 was picked.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: true,
          builtProfileId: 1,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.done,
      );
      expect(c.read(scriptRollbacksProvider)[7]!.profileIds, {2});
      // Profile 2's own apply is refused: its old script is still at hand.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.retry,
      );
      expect(c.read(scriptRollbacksProvider), isEmpty);
    });

    test(
      'a refused profile no longer chosen leaves the next apply be',
      () async {
        final c = container();
        final rollbacks = c.read(scriptRollbacksProvider.notifier)
          ..register(7, {1}, 'old')
          ..register(8, {2}, 'old');
        expect(
          await settleProfileApply(
            rollbacks,
            accepted: false,
            builtProfileId: 1,
            selectedProfileId: 2,
            fallbackProfileId: 3,
          ),
          ApplyFollowUp.superseded,
        );
        // Its own script went back; profile 2's record is untouched.
        expect(c.read(scriptRollbacksProvider).keys, [8]);
      },
    );

    test('a background switch refused even on old scripts goes back to the '
        'profile before', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier);
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
          fallbackProfileId: 1,
        ),
        ApplyFollowUp.fallBack,
      );
      // Chosen by hand, with nothing to go back to: the tunnel stops.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.stop,
      );
    });

    test('a rule set the config no longer has is found', () {
      expect(
        missingReferences({
          'rule-providers': {'ads-v2': <String, dynamic>{}},
          'rules': ['RULE-SET,ads,REJECT', 'MATCH,DIRECT'],
        }),
        ['ads'],
      );
      expect(
        missingReferences({
          'rule-providers': {'ads': <String, dynamic>{}},
          'rules': ['RULE-SET,ads,REJECT', 'MATCH,DIRECT'],
        }),
        isEmpty,
      );
    });
  });

  group('Refused network-rule switches', () {
    // What a network-rule switch runs through: the bridge handler, then
    // one apply that settles itself, with a core that refuses profile 2
    // unless its old script is back.
    Future<
      ({
        List<int> attempts,
        int switches,
        int current,
        bool vpnOn,
        bool ok,
        List<int?> settled,
        int? switchedAs,
      })
    >
    switchTo(int target, {bool withRecord = false}) async {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      var restored = false;
      final rollbacks = c.read(scriptRollbacksProvider.notifier);
      if (withRecord) {
        rollbacks.register(7, {2}, 'old');
        c.listen(scriptRollbacksProvider, (_, next) {
          if (next.isEmpty) restored = true;
        });
      }
      var current = 1;
      var vpnOn = true;
      var switches = 0;
      final attempts = <int>[];
      var ok = false;
      final settled = <int?>[];
      int? switchedAs;
      await switchForNetworkRule(
        target,
        request: 9,
        current: () => current,
        lastApplied: () async => 1,
        settled: (profileId) async => settled.add(profileId),
        switchProfile: (id, {fallbackProfileId}) async {
          switches++;
          // The stop and start the switch may bring about name it.
          switchedAs = requestInScope;
          current = id;
          final guard = ProfileSwitchGuard();
          final settled = await applyUntilSettled(
            step: (fallback) async {
              attempts.add(current);
              final accepted = current != 2 || restored;
              return settleApplyStep(
                guard,
                rollbacks,
                attempted: current,
                current: current,
                failure: accepted ? null : 'refused',
                fallbackProfileId: fallback,
                profileIds: const [1, 2],
              );
            },
            select: (id) => current = id,
            fallbackProfileId: fallbackProfileId,
          );
          if (settled.outcome is ApplyStop) vpnOn = false;
          return ok = settled.outcome is ApplyDone && !settled.fellBack;
        },
      );
      return (
        attempts: attempts,
        switches: switches,
        current: current,
        vpnOn: vpnOn,
        ok: ok,
        settled: settled,
        switchedAs: switchedAs,
      );
    }

    test('a refused network-rule switch brings the profile before back '
        'in the same apply, with the tunnel up', () async {
      final r = await switchTo(2);
      expect(r.switches, 1);
      expect(r.attempts, [2, 1]);
      expect(r.current, 1);
      expect(r.vpnOn, isTrue);
      expect(r.ok, isFalse);
    });

    test('a switch says where it ended: the rule\'s profile, or the one '
        'before when refused', () async {
      expect((await switchTo(2, withRecord: true)).settled, [2]);
      expect((await switchTo(2)).settled, [1]);
      expect((await switchTo(1)).settled, [1]);
    });

    test('what a switch runs carries its number', () async {
      expect((await switchTo(2)).switchedAs, 9);
      // Outside it, nothing does.
      expect(requestInScope, isNull);
    });

    test('a switch is done only once the service has heard where it '
        'ended', () async {
      final heard = Completer<void>();
      var done = false;
      final switching = switchForNetworkRule(
        2,
        request: 9,
        current: () => 2,
        lastApplied: () async => 1,
        settled: (_) => heard.future,
        switchProfile: (_, {fallbackProfileId}) async => true,
      ).then((_) => done = true);
      await pumpEventQueue();
      expect(done, isFalse);
      heard.complete();
      await switching;
      expect(done, isTrue);
    });

    test('a profile picked by hand during the switch is not said to be '
        'where it ended', () async {
      final settled = <int?>[];
      var current = 1;
      await switchForNetworkRule(
        2,
        request: 9,
        current: () => current,
        lastApplied: () async => 1,
        settled: (profileId) async => settled.add(profileId),
        switchProfile: (_, {fallbackProfileId}) async {
          current = 3;
          return false;
        },
      );
      expect(settled, [null]);
    });

    group('with the tunnel down and the rule wanting it up', () {
      // The switch carries the start: config A is loaded, and a start of its
      // own would bring the tunnel up on A before B is applied.
      Future<List<String>> switchAndStart(int current) async {
        final events = <String>[];
        await switchForNetworkRule(
          2,
          request: 9,
          current: () => current,
          lastApplied: () async => 1,
          settled: (profileId) async => events.add('settled $profileId'),
          switchProfile: (id, {fallbackProfileId}) async {
            await Future<void>.delayed(Duration.zero);
            events.add('switch $id');
            current = id;
            return true;
          },
          thenStart: (request) async => events.add('start $request'),
        );
        return events;
      }

      test(
        'the start comes once the switch has ended, under its number',
        () async {
          expect(await switchAndStart(1), ['switch 2', 'settled 2', 'start 9']);
        },
      );

      test('with the profile in use already, it starts all the same', () async {
        expect(await switchAndStart(2), ['settled 2', 'start 9']);
      });
    });

    test(
      'a refused switch with a refreshed script tries the old one first',
      () async {
        final r = await switchTo(2, withRecord: true);
        expect(r.switches, 1);
        expect(r.attempts, [2, 2]);
        expect(r.current, 2);
        expect(r.vpnOn, isTrue);
        expect(r.ok, isTrue);
      },
    );

    test('a fallback deleted during the switch is not chosen', () async {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      final outcome = await settleApplyStep(
        ProfileSwitchGuard(),
        c.read(scriptRollbacksProvider.notifier),
        attempted: 2,
        current: 2,
        failure: 'refused',
        fallbackProfileId: 1,
        profileIds: const [2],
      );
      expect(outcome, isNot(isA<ApplyFallBack>()));
    });

    test('a switch to the profile in use does nothing', () async {
      final r = await switchTo(1);
      expect(r.switches, 0);
    });

    test('the choice a switch makes is not applied a second time', () {
      // No switch in flight: every change is applied.
      expect(needsFullSetup(1, 2, null), isTrue);
      expect(needsFullSetup(1, null, null), isTrue);
      // Switching to 2, or back to 1 after a refusal: applied by the switch.
      expect(needsFullSetup(1, 2, 2), isFalse);
      expect(needsFullSetup(1, null, 2), isFalse);
      expect(needsFullSetup(2, 1, 1), isFalse);
      // Another profile picked by hand meanwhile still gets its apply.
      expect(needsFullSetup(2, 3, 2), isTrue);
    });
  });
}
