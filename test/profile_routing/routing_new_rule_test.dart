import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
rules:
  - DOMAIN-SUFFIX,ya.ru,DIRECT
  - MATCH,PROXY
''';

List<String> _rules(String yaml) =>
    serializeRoutingRules(ProfileRulesDocument(yaml).rules);

void main() {
  group('buildRuleRow', () {
    test('a domain suffix becomes a typed matcher row', () {
      expect(
        buildRuleRow(RuleAction.DOMAIN_SUFFIX, '.Example.com', toBypass),
        const MatchRule(
          action: RuleAction.DOMAIN_SUFFIX,
          value: 'example.com',
          dest: toBypass,
        ),
      );
    });

    test('a bare IP becomes a /32 that does not resolve domains', () {
      expect(
        buildRuleRow(RuleAction.IP_CIDR, '45.142.164.71', toBypass),
        const MatchRule(
          action: RuleAction.IP_CIDR,
          value: '45.142.164.71/32',
          dest: toBypass,
          noResolve: true,
        ),
      );
      expect(
        buildRuleRow(
          RuleAction.IP_CIDR6,
          '2001:db8::1',
          toBlock,
          noResolve: false,
        ),
        const MatchRule(
          action: RuleAction.IP_CIDR6,
          value: '2001:db8::1/128',
          dest: toBlock,
        ),
      );
    });

    test('a country code becomes a country row', () {
      expect(
        buildRuleRow(RuleAction.GEOIP, 'ru', toBypass),
        const CountryRule(countryCode: 'RU', dest: toBypass),
      );
    });

    test('a geosite category and a port are matcher rows', () {
      expect(
        buildRuleRow(RuleAction.GEOSITE, 'geosite:google', toVpn),
        const MatchRule(
          action: RuleAction.GEOSITE,
          value: 'google',
          dest: toVpn,
        ),
      );
      expect(
        buildRuleRow(RuleAction.DST_PORT, '80,443', toBlock),
        const MatchRule(
          action: RuleAction.DST_PORT,
          value: '80/443',
          dest: toBlock,
        ),
      );
    });

    test('a value that does not fit the type builds nothing', () {
      expect(buildRuleRow(RuleAction.IP_CIDR, 'example.com', toVpn), isNull);
      expect(buildRuleRow(RuleAction.MATCH, '', toVpn), isNull);
    });
  });

  group('withNewRule', () {
    test('appends above the terminal MATCH and round-trips', () {
      final m = RoutingModel.fromYaml(_profile);
      final next = m.withNewRule(
        RuleAction.DOMAIN_SUFFIX,
        'auberge78.space',
        toBypass,
      )!;
      final yaml = next.patchOnto(_profile);
      expect(_rules(yaml), [
        'DOMAIN-SUFFIX,ya.ru,DIRECT',
        'DOMAIN-SUFFIX,auberge78.space,DIRECT',
        'MATCH,PROXY',
      ]);
      expect(RoutingModel.fromYaml(yaml).globalRules, next.globalRules);
    });

    test('inserts at a given position', () {
      final m = RoutingModel.fromYaml(_profile);
      final next = m.withNewRule(RuleAction.GEOIP, 'ru', toBypass, at: 0)!;
      expect(_rules(next.patchOnto(_profile)), [
        'GEOIP,RU,DIRECT,no-resolve',
        'DOMAIN-SUFFIX,ya.ru,DIRECT',
        'MATCH,PROXY',
      ]);
    });

    test('a scenario target wraps the matcher in a SUB-RULE', () {
      final m = RoutingModel.fromYaml(_profile);
      final next = m.withNewRule(
        RuleAction.IP_CIDR,
        '10.0.0.1',
        const ToScenario('browser-route'),
      )!;
      expect(
        _rules(next.patchOnto(_profile)),
        contains('SUB-RULE,(IP-CIDR,10.0.0.1/32,no-resolve),browser-route'),
      );
    });

    test('an app routes through the app list, replacing its old route', () {
      final m = RoutingModel.fromYaml(_profile).copyWith(
        apps: const [
          AppAssignment(packageName: 'org.telegram.messenger', dest: toVpn),
        ],
      );
      final next = m.withNewRule(
        RuleAction.PROCESS_NAME,
        'org.telegram.messenger',
        toBlock,
      )!;
      expect(next.globalRules, m.globalRules);
      expect(next.apps.single.packageName, 'org.telegram.messenger');
      expect(next.apps.single.dest, toBlock);
      final yaml = next.patchOnto(_profile);
      expect(
        _rules(yaml),
        contains('PROCESS-NAME,org.telegram.messenger,REJECT'),
      );
      expect(RoutingModel.fromYaml(yaml).apps.single.dest, toBlock);
    });

    test('a new app is appended to the app list', () {
      final m = RoutingModel.fromYaml(_profile);
      final next = m.withNewRule(
        RuleAction.PROCESS_NAME,
        'com.android.chrome',
        toVpn,
      )!;
      expect(next.apps.map((a) => a.packageName), ['com.android.chrome']);
    });

    test('invalid input leaves the caller with null', () {
      final m = RoutingModel.fromYaml(_profile);
      expect(m.withNewRule(RuleAction.DST_PORT, '70000', toVpn), isNull);
    });
  });

  group('everything else (MATCH)', () {
    test('reads the modeled terminal MATCH', () {
      final m = RoutingModel.fromYaml(_profile);
      expect(m.defaultRoute, toVpn);
      expect(m.fallbackTarget, 'PROXY');
    });

    test('a MATCH to a group makes that group the exit', () {
      const profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
  - {name: Final, type: select, proxies: [PROXY, DIRECT]}
rules:
  - MATCH,Final
''';
      final m = RoutingModel.fromYaml(profile);
      expect(m.exitGroup, 'Final');
      expect(m.defaultRoute, toVpn);
      expect(m.fallbackTarget, 'Final');
    });

    test('a profile without MATCH has no fallback', () {
      const profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
rules:
  - DOMAIN,a.com,DIRECT
''';
      final m = RoutingModel.fromYaml(profile);
      expect(m.defaultRoute, isNull);
      expect(m.fallbackTarget, isNull);
      final yaml = m.withFallback(toBlock).patchOnto(profile);
      expect(_rules(yaml), ['DOMAIN,a.com,DIRECT', 'MATCH,REJECT']);
    });

    for (final (dest, target) in const [
      (toVpn, 'PROXY'),
      (toBypass, 'DIRECT'),
      (toBlock, 'REJECT'),
    ]) {
      test('setting it to $target round-trips', () {
        final yaml = RoutingModel.fromYaml(
          _profile,
        ).withFallback(dest).patchOnto(_profile);
        expect(_rules(yaml).last, 'MATCH,$target');
        final back = RoutingModel.fromYaml(yaml);
        expect(back.defaultRoute, dest);
        expect(back.fallbackTarget, target);
      });
    }

    test('replacing a MATCH to another group leaves a single MATCH', () {
      // The old MATCH,Final goes: kept under the new MATCH, the editor would
      // show one target while the file held two.
      const profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
  - {name: Final, type: select, proxies: [PROXY, DIRECT]}
rules:
  - DOMAIN-SUFFIX,ya.ru,DIRECT
  - MATCH,Final
''';
      final m = RoutingModel.fromYaml(profile).withFallback(toBlock);
      expect(m.terminalRaw, isNull);
      final rules = _rules(m.patchOnto(profile));
      expect(rules, ['DOMAIN-SUFFIX,ya.ru,DIRECT', 'MATCH,REJECT']);
      expect(RoutingModel.fromYaml(m.patchOnto(profile)).defaultRoute, toBlock);
    });

    test('a scenario cannot be the fallback', () {
      final m = RoutingModel.fromYaml(_profile);
      expect(
        () => m.withFallback(const ToScenario('browser-route')),
        throwsArgumentError,
      );
    });
  });
}
