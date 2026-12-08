import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';

const _model = RoutingModel(
  exitGroup: 'Proxy',
  lists: [],
  scenarios: [],
  apps: [],
  globalRules: [
    MatchRule(action: RuleAction.DOMAIN_SUFFIX, value: 'ru', dest: toBypass),
  ],
);

void main() {
  group('routeKindOf', () {
    test('reads the node the core finally used', () {
      expect(routeKindOf(tracker('a')), RouteKind.direct);
      expect(
        routeKindOf(tracker('a', chains: ['REJECT-DROP', 'Ads'])),
        RouteKind.block,
      );
      expect(
        routeKindOf(tracker('a', chains: ['nl-1', 'auto', 'Proxy'])),
        RouteKind.vpn,
      );
      expect(routeKindOf(tracker('a', chains: [])), isNull);
    });
  });

  test('the address is the host, else the IP, with its port', () {
    expect(connectionAddress(tracker('a')), '178.217.98.148:853');
    expect(
      connectionAddress(tracker('a', host: 'example.com', port: '443')),
      'example.com:443',
    );
    expect(
      connectionAddress(tracker('a', ip: '2001:db8::1', port: '443')),
      '[2001:db8::1]:443',
    );
  });

  test('the chain reads from the first group to the node', () {
    expect(
      chainText(tracker('a', chains: ['nl-1', 'auto', 'Proxy'])),
      'Proxy → auto → nl-1',
    );
  });

  group('addressRuleFor', () {
    test('a host becomes an exact domain rule', () {
      final rule = addressRuleFor(tracker('a', host: 'Example.COM'))!;
      expect(rule.type, RuleAction.DOMAIN);
      expect(rule.value, 'example.com');
    });

    test('an IP becomes a single-address CIDR', () {
      final v4 = addressRuleFor(tracker('a'))!;
      expect(v4.type, RuleAction.IP_CIDR);
      expect(v4.value, '178.217.98.148/32');
      final v6 = addressRuleFor(tracker('a', ip: '2001:db8::1'))!;
      expect(v6.type, RuleAction.IP_CIDR6);
      expect(v6.value, '2001:db8::1/128');
    });

    test('a host that is an IP is treated as the IP', () {
      final rule = addressRuleFor(tracker('a', host: '9.9.9.9', ip: ''))!;
      expect(rule.type, RuleAction.IP_CIDR);
    });

    test('a connection with no address gives no rule', () {
      expect(addressRuleFor(tracker('a', ip: '')), isNull);
    });
  });

  group('address rule edits', () {
    const rule = AddressRule(RuleAction.IP_CIDR, '178.217.98.148');

    test('goes first, above broader rules of the profile', () {
      final next = withAddressRule(_model, rule, toVpn)!;
      expect(next.globalRules.first, isA<MatchRule>());
      final first = next.globalRules.first as MatchRule;
      expect(first.value, '178.217.98.148/32');
      expect(first.dest, toVpn);
      expect(first.noResolve, isTrue);
      expect(next.globalRules, hasLength(2));
    });

    test('undo drops only that rule and keeps a later edit', () {
      final added = withAddressRule(_model, rule, toBlock)!;
      final edited = added.copyWith(
        globalRules: [
          ...added.globalRules,
          const MatchRule(
            action: RuleAction.DOMAIN,
            value: 'later.example',
            dest: toVpn,
          ),
        ],
      );
      final undone = withoutAddressRule(edited, rule, toBlock);
      expect(undone.globalRules.map((r) => (r as MatchRule).value), [
        'ru',
        'later.example',
      ]);
      expect(withoutAddressRule(_model, rule, toBlock), same(_model));
    });

    test('the rule survives a YAML round trip', () {
      final next = withAddressRule(_model, rule, toBypass)!;
      final yaml = next.toYaml('rules: []\n');
      expect(yaml, contains('IP-CIDR,178.217.98.148/32,DIRECT,no-resolve'));
    });
  });

  test('198.18.0.0/15 is fake-ip, nothing else is', () {
    expect(isFakeIp('198.18.0.14'), isTrue);
    expect(isFakeIp('198.19.255.1'), isTrue);
    expect(isFakeIp('198.20.0.1'), isFalse);
    expect(isFakeIp('2001:db8::1'), isFalse);
    expect(isFakeIp('fastly.net'), isFalse);
  });

  test('«по времени» puts the newest connection first', () {
    final now = DateTime(2026, 12, 8, 15);
    final state = TrackerInfosState(
      trackerInfos: [
        tracker('old', start: now.subtract(const Duration(minutes: 5))),
        tracker('new', start: now),
      ],
    );
    expect(sortedConnections(state).map((t) => t.id), ['new', 'old']);
    final byTraffic = state.copyWith(sortType: ConnectionsSortType.traffic);
    expect(sortedConnections(byTraffic), hasLength(2));
  });

  test('durations split into hours, minutes and seconds', () {
    final d = splitDuration(
      const Duration(minutes: 38, seconds: 19).inMilliseconds,
    );
    expect((d.h, d.m, d.s), (0, 38, 19));
  });

  test('bytes read as «1.6 KB»', () {
    expect(bytesText(1638), '1.6 KB');
  });
}
