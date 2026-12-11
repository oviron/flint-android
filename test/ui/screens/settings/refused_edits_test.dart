import 'dart:async';

import 'package:flint/common/future.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/global_rules.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_fakes.dart';

void main() {
  group('Edits the core refuses', () {
    test('a rule the core would refuse is caught before saving', () {
      expect(ruleValueValid('IP-CIDR,10.0.0.0/33,DIRECT'), isFalse);
      expect(ruleValueValid('IP-CIDR,10.0.0.0/8,DIRECT'), isTrue);
      expect(ruleValueValid('DOMAIN-SUFFIX,bank.example,DIRECT'), isTrue);
      expect(ruleValueValid('MATCH,DIRECT'), isTrue);
      expect(ruleContentValid(RuleAction.IP_CIDR, '10.0.0.0/33'), isFalse);
    });

    // A core that refuses a DNS server listening on «bad».
    ColdApplyQueue queue(
      ProviderContainer c, {
      void Function()? rolledBack,
      Future<void> Function()? slow,
      List<String>? log,
      bool Function()? refuse,
    }) {
      Future<ApplyVerdict> core() async {
        await slow?.call();
        log?.add('apply');
        final bad =
            c.read(patchClashConfigProvider).dns.listen == 'bad' ||
            (refuse?.call() ?? false);
        return bad ? ApplyVerdict.refused : ApplyVerdict.accepted;
      }

      final q = ColdApplyQueue(
        read: c.read,
        apply: core,
        applyFinal: () async {
          log?.add('final');
          return core();
        },
        onRolledBack: rolledBack ?? () {},
        delay: const Duration(days: 1),
      );
      addTearDown(q.dispose);
      return q;
    }

    void dnsListen(ProviderContainer c, String v) => c
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.withDns(s.dns.copyWith(listen: v)));
    void hosts(ProviderContainer c) => c
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.copyWith(hosts: {'a.example': '1.1.1.1'}));

    test(
      'an edit of the profile that applied itself is not applied again',
      () async {
        final c = ProviderContainer();
        addTearDown(c.dispose);
        var applies = 0;
        var stillNeeded = false;
        final q = ColdApplyQueue(
          read: c.read,
          apply: () async {
            applies++;
            return ApplyVerdict.accepted;
          },
          applyFinal: () async => ApplyVerdict.accepted,
          onRolledBack: () {},
          delay: const Duration(days: 1),
          needed: () async => stillNeeded,
        );
        addTearDown(q.dispose);
        // An editor saved the profile: no setting moved, nothing journaled.
        q.changed();
        await q.run();
        expect(applies, 0);
        // The same, while the core does not run the profile as it is now.
        stillNeeded = true;
        q.changed();
        await q.run();
        expect(applies, 1);
        // A settings change always goes to the core.
        stillNeeded = false;
        hosts(c);
        q.changed();
        await q.run();
        expect(applies, 2);
      },
    );

    test('a take-back that moved nothing, then a profile edit: the edit is '
        'applied', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var applies = 0;
      var refuse = true;
      final q = ColdApplyQueue(
        read: c.read,
        apply: () async {
          applies++;
          return refuse ? ApplyVerdict.refused : ApplyVerdict.accepted;
        },
        applyFinal: () async => ApplyVerdict.refused,
        onRolledBack: () {},
        delay: const Duration(days: 1),
        needed: () async => true,
      );
      addTearDown(q.dispose);
      // A profile edit the core refuses: no setting to take back.
      q.changed();
      await q.run();
      expect(applies, 2);

      // The next edit of the profile goes to the core.
      refuse = false;
      q.changed();
      await q.run();
      expect(applies, 3);
    });

    test('the settings a take-back moves are not taken for a change of '
        'their own', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final log = <String>[];
      final q = queue(c, log: log);
      dnsListen(c, 'bad');
      q.changed();
      await q.run();
      expect(c.read(patchClashConfigProvider).dns.listen, defaultDns.listen);
      log.clear();

      // What the take-back moved, as the listener hears of it.
      q.changed();
      await q.run();
      expect(log, isEmpty);
    });

    for (final order in ['hosts first', 'bad DNS first']) {
      test(
        'hosts and a bad DNS together: only the DNS goes back ($order)',
        () async {
          final c = ProviderContainer();
          addTearDown(c.dispose);
          var rolled = 0;
          final q = queue(c, rolledBack: () => rolled++);
          if (order == 'hosts first') {
            hosts(c);
            q.changed();
            dnsListen(c, 'bad');
            q.changed();
          } else {
            dnsListen(c, 'bad');
            q.changed();
            hosts(c);
            q.changed();
          }
          await q.run();
          final patch = c.read(patchClashConfigProvider);
          expect(patch.dns.listen, defaultDns.listen);
          expect(patch.hosts, {'a.example': '1.1.1.1'});
          expect(rolled, 1);
        },
      );
    }

    test('an edit made while the first apply runs keeps its own', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final gate = Completer<void>();
      var waited = false;
      final q = queue(
        c,
        slow: () async {
          if (!waited) {
            waited = true;
            await gate.future;
          }
        },
      );
      dnsListen(c, 'bad');
      q.changed();
      final running = q.run();
      // The second edit lands while the core is still answering the first.
      hosts(c);
      q.changed();
      gate.complete();
      await running;
      final patch = c.read(patchClashConfigProvider);
      expect(patch.dns.listen, defaultDns.listen);
      expect(patch.hosts, {'a.example': '1.1.1.1'});
    });

    test('a refused switch of the lists on demand is taken back', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var rolled = 0;
      final q = queue(
        c,
        rolledBack: () => rolled++,
        refuse: () => c.read(patchClashConfigProvider).onDemandLists,
      );
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(onDemandLists: true));
      q.changed();
      await q.run();
      expect(c.read(patchClashConfigProvider).onDemandLists, isFalse);
      expect(rolled, 1);
    });

    test('a refused rule or script change is undone', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var undone = 0;
      final q = queue(c, refuse: () => undone == 0);
      c.read(settingsUndoJournalProvider).record(() async => undone++);
      q.changed();
      await q.run();
      expect(undone, 1);
    });

    test('a refused setting does not undo a rule saved with it', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var undone = 0;
      final q = queue(c);
      c.read(settingsUndoJournalProvider).record(() async => undone++);
      dnsListen(c, 'bad');
      q.changed();
      await q.run();
      expect(undone, 0);
      expect(c.read(patchClashConfigProvider).dns.listen, defaultDns.listen);
    });

    test('an edit of the profile alone leaves the record of a setting', () {
      const setup = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      // The file of the profile was edited: its own apply follows.
      expect(
        profileEditOnly(setup, setup.copyWith(profileLastUpdateDate: 2)),
        isTrue,
      );
      // A rule for all profiles came with it: the record is that rule's.
      expect(
        profileEditOnly(
          setup,
          setup.copyWith(
            profileLastUpdateDate: 2,
            addedRules: const [Rule(id: 7, value: 'DOMAIN,a.example,DIRECT')],
          ),
        ),
        isFalse,
      );
      expect(profileEditOnly(setup, setup), isFalse);
    });

    test('a record goes only with the change of its own rule or script', () {
      final journal = SettingsUndoJournal(
        inUse: () => SetupState(
          profileId: 1,
          profileLastUpdateDate: 1,
          overwriteType: OverwriteType.script,
          addedRules: const [Rule(id: 7, value: 'DOMAIN,a.example,DIRECT')],
          script: Script(id: 5, label: 's', lastUpdateTime: DateTime(2026)),
          overrideDns: false,
          dns: defaultDns,
          dnsOverrideKeys: const {},
        ),
      );
      journal.record(() async {}, script: 5);
      journal.record(() async {}, rules: {7});
      // Another profile's edit, another script: neither record is theirs.
      expect(journal.take(script: 6), isEmpty);
      expect(journal.take(rules: {7}), hasLength(1));
      expect(journal.take(script: 5), hasLength(1));
      expect(journal.take(), isEmpty);
    });

    test('a save made while a take-back waits for its write is not '
        'overwritten by it', () async {
      final lane = SerialQueue();
      var stored = 'v2';
      final journal = SettingsUndoJournal(
        inUse: () => SetupState(
          profileId: 1,
          profileLastUpdateDate: 1,
          overwriteType: OverwriteType.script,
          addedRules: const [],
          script: Script(id: 5, label: 's', lastUpdateTime: DateTime(2026)),
          overrideDns: false,
          dns: defaultDns,
          dnsOverrideKeys: const {},
        ),
        lane: lane.run,
      );
      final command = journal.record(
        () async {
          // The old version's write takes a while.
          await Future<void>.delayed(const Duration(milliseconds: 5));
          stored = 'v1';
        },
        script: 5,
        written: () async => stored == 'v2',
      );

      final back = command.takeBack();
      // The person saves a newer version meanwhile, as every save does, in
      // the profile lane.
      final save = lane.run(() async => stored = 'v3');
      await Future.wait([back, save]);

      expect(await back, isTrue);
      expect(stored, 'v3');
    });

    test('a change of the setup names the rules and the script it moved', () {
      const rule = Rule(id: 7, value: 'DOMAIN,a.example,DIRECT');
      const setup = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [rule],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      final moved = storedChange(
        setup,
        setup.copyWith(
          addedRules: [rule.copyWith(value: 'DOMAIN,b.example,DIRECT')],
        ),
      );
      expect(moved.rules, {7});
      expect(moved.script, isNull);
      expect(storedChange(setup, setup).rules, isEmpty);
    });

    group('Records settled by their own change', () {
      const rule7 = Rule(id: 7, value: 'DOMAIN,a.example,DIRECT');
      const rule8 = Rule(id: 8, value: 'DOMAIN,b.example,DIRECT');
      const inUse = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [rule7, rule8],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      const rule7b = Rule(id: 7, value: 'DOMAIN,c.example,DIRECT');
      const rule8b = Rule(id: 8, value: 'DOMAIN,d.example,DIRECT');

      ProviderContainer withSetup() {
        final c = ProviderContainer(
          overrides: [
            currentSetupStateProvider.overrideWith(
              (ref) => ref.watch(inUseProvider),
            ),
          ],
        );
        addTearDown(c.dispose);
        c.read(inUseProvider.notifier).set(inUse);
        return c;
      }

      void setSetup(ProviderContainer c, SetupState setup) =>
          c.read(inUseProvider.notifier).set(setup);

      test(
        'a script the profile in use does not run is settled at once',
        () async {
          final c = withSetup();
          var undone = 0;
          final q = queue(c);
          final command = c
              .read(settingsUndoJournalProvider)
              .record(() async => undone++, script: 9);
          expect(command.settlement, ColdSettlement.unvalidated);
          // A refused change made right after it is not its own.
          dnsListen(c, 'bad');
          q.changed();
          await q.run();
          expect(undone, 0);
        },
      );

      test(
        'a rule record waits for its own change, whenever it comes',
        () async {
          final c = withSetup();
          var undone = 0;
          var refusing = true;
          final q = queue(
            c,
            refuse: () =>
                refusing &&
                c.read(currentSetupStateProvider)!.addedRules.first == rule7b,
          );
          final command = c.read(settingsUndoJournalProvider).record(() async {
            undone++;
            refusing = false;
          }, rules: {7});
          // An unrelated change, refused: the record is not its own.
          dnsListen(c, 'bad');
          q.changed();
          await q.run();
          expect(undone, 0);
          expect(command.settlement, isNull);
          // Its own change, refused: it is undone and settled as such.
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(undone, 1);
          expect(command.settlement, ColdSettlement.undone);
        },
      );

      test('of two rule records only the refused one is undone', () async {
        final c = withSetup();
        var undone7 = 0;
        var undone8 = 0;
        var bad8 = true;
        final q = queue(c, refuse: () => bad8);
        final journal = c.read(settingsUndoJournalProvider);
        final first = journal.record(() async => undone7++, rules: {7});
        final second = journal.record(() async {
          undone8++;
          bad8 = false;
        }, rules: {8});
        setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8b]));
        q.changed();
        await q.run();
        expect(undone8, 1);
        expect(undone7, 0);
        expect(second.settlement, ColdSettlement.undone);
        expect(first.settlement, ColdSettlement.kept);
      });

      test(
        'a record made after the batch was taken waits for its own change',
        () async {
          final c = withSetup();
          final gate = Completer<void>();
          var waited = false;
          var undone = 0;
          final q = queue(
            c,
            slow: () async {
              if (!waited) {
                waited = true;
                await gate.future;
              }
            },
          );
          hosts(c);
          q.changed();
          final running = q.run();
          // The first batch is with the core; this record is not part of it.
          final late = c
              .read(settingsUndoJournalProvider)
              .record(() async => undone++, rules: {7});
          dnsListen(c, 'other');
          q.changed();
          gate.complete();
          await running;
          expect(late.settlement, isNull);
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(late.settlement, ColdSettlement.kept);
          expect(undone, 0);
        },
      );

      test('a switch to another profile settles the records of the last', () {
        final c = withSetup();
        final q = queue(c);
        final command = c
            .read(settingsUndoJournalProvider)
            .record(() async {}, rules: {7});
        setSetup(c, inUse.copyWith(profileId: 2));
        q.seen();
        expect(command.settlement, ColdSettlement.unvalidated);
        expect(c.read(settingsUndoJournalProvider).take(rules: {7}), isEmpty);
      });

      test(
        'a refused save of a rule saved again meanwhile leaves the later save',
        () async {
          final c = ProviderContainer(
            overrides: [
              currentSetupStateProvider.overrideWith(
                (ref) => ref.watch(inUseProvider),
              ),
              globalRulesProvider.overrideWith(
                () => StoredGlobalRules([rule7]),
              ),
            ],
          );
          addTearDown(c.dispose);
          final keep = c.listen(globalRulesProvider, (_, _) {});
          addTearDown(keep.close);
          await c.read(globalRulesProvider.future);
          c.read(inUseProvider.notifier).set(inUse);
          Rule stored() => c.read(globalRulesProvider).value!.single;
          // The core refuses every version of the rule but the first.
          final q = queue(c, refuse: () => stored() != rule7);
          const first = Rule(id: 7, value: 'DOMAIN,first.example,DIRECT');
          const second = Rule(id: 7, value: 'DOMAIN,second.example,DIRECT');
          putGlobalRule(c, first);
          setSetup(c, inUse.copyWith(addedRules: const [first, rule8]));
          q.changed();
          // Saved again before the first save's apply is answered.
          putGlobalRule(c, second);
          await q.run();
          expect(stored(), second);
        },
      );

      test('no answer from the core takes nothing back', () async {
        final c = withSetup();
        var applies = 0;
        var undone = 0;
        final q = ColdApplyQueue(
          read: c.read,
          apply: () async {
            applies++;
            return ApplyVerdict.unknown;
          },
          applyFinal: () async {
            applies++;
            return ApplyVerdict.unknown;
          },
          onRolledBack: () {},
          delay: const Duration(days: 1),
        );
        addTearDown(q.dispose);
        final command = c
            .read(settingsUndoJournalProvider)
            .record(() async => undone++, rules: {7});
        dnsListen(c, 'bad');
        setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
        q.changed();
        await q.run();
        expect(applies, 1);
        expect(undone, 0);
        expect(c.read(patchClashConfigProvider).dns.listen, 'bad');
        expect(command.settlement, ColdSettlement.unknown);
      });

      test(
        'a final apply the core refuses does not keep the records',
        () async {
          final c = withSetup();
          // Refused, then the state without the DNS change taken, then the
          // DNS change alone refused, then the final apply refused as well.
          final verdicts = [
            ApplyVerdict.refused,
            ApplyVerdict.accepted,
            ApplyVerdict.refused,
            ApplyVerdict.refused,
          ];
          final q = ColdApplyQueue(
            read: c.read,
            apply: () async => verdicts.removeAt(0),
            applyFinal: () async => verdicts.removeAt(0),
            onRolledBack: () {},
            delay: const Duration(days: 1),
          );
          addTearDown(q.dispose);
          final command = c
              .read(settingsUndoJournalProvider)
              .record(() async {}, rules: {7});
          dnsListen(c, 'other');
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(verdicts, isEmpty);
          expect(command.settlement, ColdSettlement.refused);
        },
      );
    });
  });
}
