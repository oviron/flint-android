import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('settings reach the running core', () {
    const setup = SetupState(
      profileId: 1,
      profileLastUpdateDate: 0,
      overwriteType: OverwriteType.standard,
      addedRules: [],
      script: null,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: {},
    );

    ProviderContainer containerWith(SetupState? state) {
      final container = ProviderContainer(
        overrides: [currentSetupStateProvider.overrideWithValue(state)],
      );
      addTearDown(container.dispose);
      return container;
    }

    void expectApply(
      String what,
      void Function(ProviderContainer c) change, {
      bool apply = true,
    }) {
      test('$what ${apply ? 'is' : 'is not'} applied again', () {
        final container = containerWith(setup);
        final before = container.read(coldConfigInputsProvider);
        change(container);
        expect(
          needsColdApply(before, container.read(coldConfigInputsProvider)),
          apply,
        );
      });
    }

    void patch(ProviderContainer c, ClashConfig Function(ClashConfig) f) =>
        c.read(patchClashConfigProvider.notifier).update(f);

    expectApply(
      'a DNS server',
      (c) => patch(
        c,
        (s) => s.withDns(s.dns.copyWith(nameserver: ['tls://dns.example'])),
      ),
    );
    expectApply(
      'the own DNS switch',
      (c) => c.read(overrideDnsProvider.notifier).value = true,
    );
    expectApply(
      'the system DNS',
      (c) => c
          .read(networkSettingProvider.notifier)
          .update((s) => s.copyWith(appendSystemDns: true)),
    );
    expectApply(
      'a sniffer protocol',
      (c) => patch(
        c,
        (s) =>
            s.copyWith(sniffer: toggleSniffProtocol(s.sniffer, 'QUIC', false)),
      ),
    );
    expectApply(
      'hosts',
      (c) => patch(c, (s) => s.copyWith(hosts: {'a.example': '1.1.1.1'})),
    );
    expectApply(
      'the lists on demand',
      (c) => patch(c, (s) => s.copyWith(onDemandLists: true)),
    );
    expectApply(
      'the SOCKS port',
      (c) => patch(c, (s) => s.copyWith(socksPort: 7891)),
    );
    expectApply(
      'geo database addresses',
      (c) => patch(
        c,
        (s) => s.copyWith(
          geoXUrl: s.geoXUrl.copyWith(mmdb: 'https://geo.example/c.mmdb'),
        ),
      ),
    );
    expectApply(
      'the subscription User-Agent',
      (c) => c
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(userAgent: 'MyClient/1.0')),
    );
    // Hot settings go through updateConfig, not a full apply.
    expectApply(
      'the routing mode',
      (c) => patch(c, (s) => s.copyWith(mode: Mode.global)),
      apply: false,
    );
    expectApply(
      'the MTU',
      (c) => patch(c, (s) => s.copyWith.tun(mtu: 1500)),
      apply: false,
    );

    test('rules for all profiles and scripts are applied again', () {
      final before = containerWith(setup).read(coldConfigInputsProvider);
      final rules = containerWith(
        setup.copyWith(addedRules: [const Rule(id: 1, value: 'MATCH,DIRECT')]),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, rules), isTrue);
      final script = containerWith(
        setup.copyWith(overwriteType: OverwriteType.script),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, script), isTrue);
    });

    test('a new profile is left to its own switch', () {
      final before = containerWith(setup).read(coldConfigInputsProvider);
      final other = containerWith(
        setup.copyWith(profileId: 2),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, other), isFalse);
      final none = containerWith(null).read(coldConfigInputsProvider);
      expect(needsColdApply(none, before), isFalse);
    });
  });

  group('What a setting restarts', () {
    const setup = SetupState(
      profileId: 1,
      profileLastUpdateDate: 0,
      overwriteType: OverwriteType.standard,
      addedRules: [],
      script: null,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: {},
    );

    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [currentSetupStateProvider.overrideWithValue(setup)],
      );
      addTearDown(c.dispose);
      return c;
    }

    // Each setting is the tunnel's (re-established by VpnManager when the
    // VpnState differs from the one the tunnel was made with), the core's
    // (a full apply), or both.
    final cases = <String, (void Function(ProviderContainer), bool, bool)>{
      'system proxy': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(systemProxy: true)),
        true,
        true,
      ),
      'IPv6 of the tunnel': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(ipv6: true)),
        true,
        false,
      ),
      'MTU': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith.tun(mtu: 1500)),
        true,
        false,
      ),
      'stack': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith.tun(stack: TunStack.gvisor)),
        true,
        false,
      ),
      'routing': (
        (c) => c
            .read(networkSettingProvider.notifier)
            .update((s) => s.copyWith(routeMode: RouteMode.bypassPrivate)),
        true,
        false,
      ),
      'DNS hijacking': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(dnsHijacking: false)),
        true,
        false,
      ),
      'a DNS server': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update(
              (s) => s.withDns(s.dns.copyWith(nameserver: ['tls://d.example'])),
            ),
        false,
        true,
      ),
      'hosts': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith(hosts: {'a.example': '1.1.1.1'})),
        false,
        true,
      ),
    };
    for (final MapEntry(key: what, value: (change, tunnel, core))
        in cases.entries) {
      test('$what: tunnel $tunnel, core $core', () {
        final c = container();
        final vpn = c.read(vpnStateProvider);
        final cold = c.read(coldConfigInputsProvider);
        change(c);
        expect(c.read(vpnStateProvider) != vpn, tunnel);
        expect(needsColdApply(cold, c.read(coldConfigInputsProvider)), core);
        // The tunnel is re-established against the state it was made with.
        expect(
          shouldRunVpnReestablish(
            isStarted: true,
            forceReestablish: false,
            currentVpnState: c.read(vpnStateProvider),
            lastVpnState: vpn,
          ),
          tunnel,
        );
      });
    }

    test('an emptied server list holds nothing back', () async {
      final c = container();
      var applies = 0;
      final sub = c.listen(
        coldConfigInputsProvider,
        (p, n) => reapplyOnColdChange(p, n, () => applies++),
      );
      addTearDown(sub.close);
      c.read(overrideDnsProvider.notifier).value = true;
      await c.pump();
      expect(applies, 1);
      void servers(List<String> list) => c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.withDns(s.dns.copyWith(defaultNameserver: list)));
      // The build puts other servers in place of an emptied list, so the
      // change goes out like any other.
      servers([]);
      await c.pump();
      expect(applies, 2);
      servers(['8.8.8.8']);
      await c.pump();
      expect(applies, 3);
    });

    test('the hot settings are left to updateConfig', () async {
      final c = container();
      var applies = 0;
      final sub = c.listen(
        coldConfigInputsProvider,
        (p, n) => reapplyOnColdChange(p, n, () => applies++),
      );
      addTearDown(sub.close);
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(mode: Mode.global, allowLan: true));
      await c.pump();
      expect(applies, 0);
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(hosts: {'b.example': '2.2.2.2'}));
      await c.pump();
      expect(applies, 1);
    });
  });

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
      Future<bool> core() async {
        await slow?.call();
        log?.add('apply');
        final bad =
            c.read(patchClashConfigProvider).dns.listen == 'bad' ||
            (refuse?.call() ?? false);
        return !bad;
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
            return true;
          },
          applyFinal: () async => true,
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
      final journal = SettingsUndoJournal();
      journal.record(() async {}, script: 5);
      journal.record(() async {}, rules: {7});
      // Another profile's edit, another script: neither record is theirs.
      expect(journal.take(script: 6), isEmpty);
      expect(journal.take(rules: {7}), hasLength(1));
      expect(journal.take(script: 5), hasLength(1));
      expect(journal.take(), isEmpty);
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

    test('an old record does not ride along with a later change', () {
      var now = DateTime(2026);
      final journal = SettingsUndoJournal(now: () => now);
      journal.record(() async {});
      now = now.add(const Duration(seconds: 6));
      expect(journal.take(), isEmpty);
      journal.record(() async {});
      expect(journal.take(), hasLength(1));
    });
  });
}
