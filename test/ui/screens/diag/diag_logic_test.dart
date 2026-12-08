import 'package:flint/common/task.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';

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
    // An imported profile: LAN first, an app routed to its own group, a
    // country rule and the fallback.
    const profile = '''
proxy-groups: []
rules:
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - PROCESS-NAME,com.example,Work
  - GEOIP,RU,DIRECT
  - MATCH,Proxy
''';

    List<String> lines(String yaml) => [
      for (final r in ProfileRulesDocument(yaml).rules) r.serialize(),
    ];

    test('the line targets the exit group, DIRECT or REJECT', () {
      expect(
        addressRoutingRule(rule, toVpn, 'Proxy').serialize(),
        'IP-CIDR,178.217.98.148/32,Proxy,no-resolve',
      );
      expect(
        addressRoutingRule(rule, toBlock, 'Proxy').serialize(),
        'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
      );
      expect(
        addressRoutingRule(
          const AddressRule(RuleAction.DOMAIN, 'example.com'),
          toBypass,
          'Proxy',
        ).serialize(),
        'DOMAIN,example.com,DIRECT',
      );
    });

    test('goes into the run above app routes, '
        'and undo gives back the profile as it was', () {
      final doc = ProfileRulesDocument(profile);
      final line = addressRoutingRule(rule, toBlock, 'Proxy');
      final placed = placeAddressRule(doc.rules, line);
      expect(placed.replaced, isNull);
      final added = doc.withRules(placed.rules);
      expect(lines(added), [
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
        'PROCESS-NAME,com.example,Work',
        'GEOIP,RU,DIRECT',
        'MATCH,Proxy',
      ]);

      final after = ProfileRulesDocument(added);
      final undone = after.withRules(
        unplaceAddressRule(after.rules, line, placed.replaced),
      );
      expect(lines(undone), lines(profile));
      // Byte for byte what the same writer makes of the untouched profile.
      expect(undone, doc.withRules(doc.rules));
    });

    test('a block replaces a bypass set for the address in an earlier visit, '
        'and undo brings the bypass back', () {
      // A user's DIRECT /32 has the shape of a safety rule; it is still
      // the rule for this address, not one to stay above the block.
      final bypass = addressRoutingRule(rule, toBypass, 'Proxy');
      final rules = placeAddressRule(
        ProfileRulesDocument(profile).rules,
        bypass,
      ).rules;
      final block = addressRoutingRule(rule, toBlock, 'Proxy');
      final placed = placeAddressRule(rules, block);
      expect(placed.replaced, bypass);
      expect(placed.rules, isNot(contains(bypass)));
      expect(placed.rules.indexOf(block), 1);
      expect(
        firstMatchingRule(
          [for (final r in placed.rules) r.serialize()],
          host: '',
          ip: '178.217.98.148',
          process: '',
        ),
        block.serialize(),
      );
      expect(unplaceAddressRule(placed.rules, block, placed.replaced), rules);
    });

    test('the run keeps other addresses and stops at the first app route', () {
      const other = TypedRule(
        action: RuleAction.DOMAIN,
        value: 'other.example',
        target: 'REJECT',
      );
      final rules = [
        ...ProfileRulesDocument(profile).rules.take(1),
        other,
        ...ProfileRulesDocument(profile).rules.skip(1),
      ];
      final line = addressRoutingRule(rule, toVpn, 'Proxy');
      final placed = placeAddressRule(rules, line).rules;
      expect(placed.indexOf(line), 2);
      expect(placed[3], isA<TypedRule>());
      expect((placed[3] as TypedRule).action, RuleAction.PROCESS_NAME);
      expect(placed.every(isAboveAppRoutes), isFalse);
      expect(placed.take(3).every(isAboveAppRoutes), isTrue);
    });
  });

  group('firstMatchingRule', () {
    test('reads rules in order and passes over what it cannot judge', () {
      expect(
        firstMatchingRule(
          [
            'GEOIP,RU,DIRECT',
            'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
            'MATCH,Proxy',
          ],
          host: '',
          ip: '192.168.1.5',
          process: '',
        ),
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
      );
      expect(
        firstMatchingRule(
          ['PROCESS-NAME,com.app,Work', 'DOMAIN-SUFFIX,example.com,REJECT'],
          host: 'cdn.example.com',
          ip: '',
          process: 'com.other',
        ),
        'DOMAIN-SUFFIX,example.com,REJECT',
      );
    });

    test('an Override rule comes before the profile in the built config, '
        'so it can hide a new rule for the same address', () async {
      final config = await makeRealProfileTask(
        const MakeRealProfileState(
          profilesPath: '/profiles',
          rawConfig: {
            'rules': ['DOMAIN,example.com,REJECT', 'MATCH,Proxy'],
          },
          realPatchConfig: defaultClashConfig,
          overrideDns: false,
          appendSystemDns: false,
          addedRules: [Rule(id: 1, value: 'DOMAIN-SUFFIX,example.com,DIRECT')],
          defaultUA: 'ua',
          geoUpdateInterval: GeoUpdateInterval.off,
        ),
      );
      expect(
        firstMatchingRule(
          (config['rules'] as List).cast<String>(),
          host: 'example.com',
          ip: '',
          process: '',
        ),
        'DOMAIN-SUFFIX,example.com,DIRECT',
      );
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
