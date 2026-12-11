import 'package:flint/network_rules/engine.dart';
import 'package:flutter_test/flutter_test.dart';

// The order the engine walks rules in: the more specific rule first, then the
// user priority (lower first), then the id. The UI lists and numbers rules in
// it and explains it as "an exact network beats a generic rule", so these
// tests pin it down; the Kotlin engine's comparator must agree.
void main() {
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

  List<int> order(List<NetworkRule> rules) =>
      orderNetworkRules(rules).map((r) => r.id).toList();

  group('specificity', () {
    test('an exact SSID comes before any Wi-Fi even with a worse priority', () {
      expect(
        order([
          rule(1, const [AnyWifi()], priority: 0),
          rule(2, const [WifiNamed('Home')], priority: 9),
        ]),
        [2, 1],
      );
    });

    test('prefix and contains SSID patterns are as specific as exact', () {
      for (final match in [WifiMatch.prefix, WifiMatch.contains]) {
        expect(
          order([
            rule(1, const [AnyWifi()], priority: 0),
            rule(2, [WifiNamed('Ho', match: match)], priority: 9),
          ]),
          [2, 1],
          reason: match.name,
        );
      }
    });

    test('a rule ranks by its most specific condition', () {
      expect(
        order([
          rule(1, const [AnyWifi()], priority: 0),
          rule(2, const [AnyWifi(), WifiNamed('Home')], priority: 9),
        ]),
        [2, 1],
      );
    });

    test('an OR rule with a named SSID ranks as specific', () {
      expect(
        order([
          rule(1, const [AnyCellular()], priority: 0),
          rule(
            2,
            const [WifiNamed('Home'), AnyCellular()],
            priority: 9,
            matchMode: NetworkMatchMode.any,
          ),
        ]),
        [2, 1],
      );
    });

    test('Not is generic and a profile gate is specific', () {
      expect(const Not(WifiNamed('Home')).specificity, 1);
      expect(const ProfileIs(1).specificity, 2);
      expect(const AnyEthernet().specificity, 1);
    });

    test('equal specificity falls back to priority, then id', () {
      expect(
        order([
          rule(3, const [AnyWifi()], priority: 1),
          rule(2, const [AnyWifi()], priority: 1),
          rule(1, const [AnyWifi()], priority: 5),
        ]),
        [2, 3, 1],
      );
    });

    test('a disabled rule keeps its place', () {
      expect(
        order([
          rule(1, const [AnyWifi()], priority: 0),
          rule(2, const [AnyCellular()], priority: 1, enabled: false),
          rule(3, const [WifiNamed('Home')], priority: 2),
        ]),
        [3, 1, 2],
      );
    });
  });
}
