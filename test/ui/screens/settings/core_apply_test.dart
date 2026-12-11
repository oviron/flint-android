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
}
