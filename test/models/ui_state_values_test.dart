import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// The UI states are plain classes: what a provider compares, and what a
// copyWith keeps or clears, is written by hand and checked here.
void main() {
  SetupState setup() => const SetupState(
    profileId: 7,
    profileLastUpdateDate: 1,
    overwriteType: OverwriteType.standard,
    addedRules: [Rule(id: 1, value: 'MATCH,DIRECT')],
    script: null,
    overrideDns: false,
    dns: defaultDns,
    dnsOverrideKeys: {'nameserver'},
  );

  test('collections compare by content, as a select needs', () {
    // Built apart, not const: equal values, not one canonical instance.
    VM2<List<String>, Map<String, String>> pair(String item) =>
        VM2(List.of([item]), Map.of({'k': 'v'}));
    expect(pair('a'), pair('a'));
    expect(pair('a').hashCode, pair('a').hashCode);
    expect(pair('a'), isNot(pair('b')));

    const vpn = VpnState(stack: TunStack.mixed, vpnProps: VpnProps());
    final sameRoutes = VpnState(
      stack: TunStack.mixed,
      vpnProps: const VpnProps(),
      routeAddress: List.of(const <String>[]),
    );
    expect(sameRoutes, vpn);
    expect(sameRoutes.hashCode, vpn.hashCode);
    expect(
      const VpnState(
        stack: TunStack.mixed,
        vpnProps: VpnProps(),
        bypassDomain: ['lan'],
      ),
      isNot(vpn),
    );

    final rebuilt = SetupState(
      profileId: 7,
      profileLastUpdateDate: 1,
      overwriteType: OverwriteType.standard,
      addedRules: List.of(const [Rule(id: 1, value: 'MATCH,DIRECT')]),
      script: null,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: Set.of(const {'nameserver'}),
    );
    expect(rebuilt, setup());
    expect(rebuilt.hashCode, setup().hashCode);
  });

  test('a copyWith keeps a nullable field left out and clears a null', () {
    final kept = setup().copyWith(overwriteType: OverwriteType.script);
    expect(kept.profileId, 7);
    expect(kept.overwriteType, OverwriteType.script);
    expect(setup().copyWith(profileId: null).profileId, isNull);
    expect(setup().copyWith(), setup());
    final off = setup().copyWith(onDemandLists: false);
    expect(off, isNot(setup()));
    expect(off.copyWith(), off);

    const checked = NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '192.0.2.1', countryCode: 'NL'),
      route: CheckRoute.viaCore,
    );
    expect(checked.copyWith(isLoading: true).ipInfo, checked.ipInfo);
    final cleared = checked.copyWith(isLoading: true, ipInfo: null);
    expect(cleared.ipInfo, isNull);
    expect(cleared.route, CheckRoute.viaCore);

    const picked = SelectedProxyState(proxyName: 'auto', testUrl: 'x');
    expect(picked.copyWith(group: true).testUrl, 'x');
    expect(picked.copyWith(testUrl: null).testUrl, isNull);
  });

  test('equality of generic values is symmetric across type arguments', () {
    const wide = VM2<num, String>(1, 'a');
    const narrow = VM2<int, String>(1, 'a');
    expect(wide == narrow, narrow == wide);
    expect(wide == narrow, isFalse);
    final wideResult = Result<num>.success(1);
    final narrowResult = Result<int>.success(1);
    expect(wideResult == narrowResult, narrowResult == wideResult);
    expect(wideResult == narrowResult, isFalse);
  });
}
