import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SetupState stateWith({
    required bool overrideDns,
    required Dns dns,
    Set<String> dnsOverrideKeys = const {},
  }) {
    return SetupState(
      profileId: 7,
      profileLastUpdateDate: 1,
      overwriteType: OverwriteType.standard,
      addedRules: const [],
      script: null,
      overrideDns: overrideDns,
      dns: dns,
      dnsOverrideKeys: dnsOverrideKeys,
    );
  }

  test('a DNS edit needs a rebuild even when override is off', () {
    // The builder applies the app-level DNS block whenever the profile itself
    // does not enable DNS, regardless of the override switch, so gating the
    // rebuild on override alone silently drops the edit.
    final last = stateWith(overrideDns: false, dns: defaultDns);
    final next = stateWith(
      overrideDns: false,
      dns: defaultDns.copyWith(enhancedMode: DnsMode.redirHost),
    );

    expect(next.needSetup(last), isTrue);
  });

  test('picking another override key needs a rebuild', () {
    final last = stateWith(overrideDns: true, dns: defaultDns);
    final next = stateWith(
      overrideDns: true,
      dns: defaultDns,
      dnsOverrideKeys: {'ipv6'},
    );

    expect(next.needSetup(last), isTrue);
  });

  test('changing the sniffer policy or configuration needs a rebuild', () {
    final last = stateWith(overrideDns: false, dns: defaultDns);
    final changes = [
      const SnifferSettings(policy: SnifferPolicy.replace),
      const SnifferSettings(config: Sniffer(enable: false)),
    ];

    for (final sniffer in changes) {
      final next = last.copyWith(sniffer: sniffer);
      expect(next.needSetup(last), isTrue);
      expect(next.needSetup(next.copyWith()), isFalse);
    }
  });

  test('switching the lists on demand needs a rebuild', () {
    final last = stateWith(overrideDns: false, dns: defaultDns);
    final next = last.copyWith(onDemandLists: false);
    expect(next.needSetup(last), isTrue);
    expect(next.needSetup(next.copyWith()), isFalse);
  });
}
