import 'package:flint/enum/enum.dart';
import 'package:flint/network_rules/engine.dart';
import 'package:flutter_test/flutter_test.dart';

// The order the engine walks rules in: the more specific rule first, then the
// user priority (lower first), then the id. The UI explains it as
// "an exact network beats a generic rule", so these tests pin it down.
void main() {
  const homeWifi = NetworkSnapshot.wifi(ssid: 'Home');

  NetworkRule rule(
    int id,
    List<NetworkCondition> conditions, {
    int priority = 0,
    bool enabled = true,
    NetworkMatchMode matchMode = NetworkMatchMode.all,
  }) => NetworkRule(
    id: id,
    name: 'r$id',
    conditions: conditions,
    action: NetworkAction.turnOn,
    priority: priority,
    enabled: enabled,
    matchMode: matchMode,
  );

  NetworkRule? matched(List<NetworkRule> rules, NetworkSnapshot snapshot) =>
      matchNetworkRule(rules: rules, snapshot: snapshot);

  group('specificity', () {
    test('an exact SSID beats any Wi-Fi even with a worse priority', () {
      final rules = [
        rule(1, const [AnyWifi()], priority: 0),
        rule(2, const [WifiNamed('Home')], priority: 9),
      ];
      expect(matched(rules, homeWifi)?.id, 2);
    });

    test('prefix and contains SSID patterns are as specific as exact', () {
      for (final match in [WifiMatch.prefix, WifiMatch.contains]) {
        final rules = [
          rule(1, const [AnyWifi()], priority: 0),
          rule(2, [WifiNamed('Ho', match: match)], priority: 9),
        ];
        expect(matched(rules, homeWifi)?.id, 2, reason: match.name);
      }
    });

    test('a rule ranks by its most specific condition', () {
      final rules = [
        rule(1, const [AnyWifi()], priority: 0),
        rule(
          2,
          const [AnyWifi(), WifiNamed('Home')],
          priority: 9,
          matchMode: NetworkMatchMode.all,
        ),
      ];
      expect(matched(rules, homeWifi)?.id, 2);
    });

    test('an OR rule with a named SSID ranks as specific on any network', () {
      final rules = [
        rule(1, const [AnyCellular()], priority: 0),
        rule(
          2,
          const [WifiNamed('Home'), AnyCellular()],
          priority: 9,
          matchMode: NetworkMatchMode.any,
        ),
      ];
      expect(matched(rules, const NetworkSnapshot.cellular())?.id, 2);
    });

    test('Not is generic and a profile gate is specific', () {
      expect(const Not(WifiNamed('Home')).specificity, 1);
      expect(const ProfileIs(1).specificity, 2);
      expect(const AnyEthernet().specificity, 1);
    });

    test('equal specificity falls back to priority, then id', () {
      final rules = [
        rule(3, const [AnyWifi()], priority: 1),
        rule(2, const [AnyWifi()], priority: 1),
        rule(1, const [AnyWifi()], priority: 5),
      ];
      expect(matched(rules, homeWifi)?.id, 2);
    });

    test('a disabled specific rule lets the generic one match', () {
      final rules = [
        rule(1, const [AnyWifi()]),
        rule(2, const [WifiNamed('Home')], enabled: false),
      ];
      expect(matched(rules, homeWifi)?.id, 1);
    });

    test('an exact SSID rule does not match a Wi-Fi with no known name', () {
      final rules = [
        rule(1, const [AnyWifi()], priority: 9),
        rule(2, const [WifiNamed('Home')]),
      ];
      expect(matched(rules, const NetworkSnapshot.wifi())?.id, 1);
    });

    test('orderNetworkRules lists rules in evaluation order', () {
      final rules = [
        rule(1, const [AnyWifi()], priority: 0),
        rule(2, const [AnyCellular()], priority: 1, enabled: false),
        rule(3, const [WifiNamed('Home')], priority: 2),
      ];
      expect(orderNetworkRules(rules).map((r) => r.id), [3, 1, 2]);
    });
  });

  group('master switch', () {
    test('off resolves to leave as is whatever the rules say', () {
      expect(
        resolveNetworkDecision(
          enabled: false,
          rules: [
            rule(1, const [AnyWifi()]),
          ],
          snapshot: homeWifi,
          defaultAction: DefaultNetworkAction.turnOff,
        ),
        NetworkDecision.leaveAsIs,
      );
    });

    test('on applies the matching rule', () {
      expect(
        resolveNetworkDecision(
          enabled: true,
          rules: [
            rule(1, const [AnyWifi()]),
          ],
          snapshot: homeWifi,
          defaultAction: DefaultNetworkAction.turnOff,
        ),
        NetworkDecision.start,
      );
    });
  });
}
