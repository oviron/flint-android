import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flutter_test/flutter_test.dart';

// The placement rule the golden edits of routing_edit_yaml_test follow, one
// case at a time: a safety rule on top, a rule for one address above the app
// routes, the rest below them.

MatchRule _rule(RuleAction action, String value, Destination dest) =>
    MatchRule(action: action, value: value, dest: dest);

List<RoutingRule> _lines(List<String> lines) => [
  for (final l in lines) RoutingRule.parse(l),
];

void main() {
  group('a safety rule', () {
    test('is a private, loopback or single-host range sent past the VPN', () {
      for (final cidr in [
        '10.0.0.0/8',
        '192.168.0.0/16',
        '127.0.0.0/8',
        '100.64.0.0/10',
        '203.0.113.7/32',
        'fc00::/7',
        '2001:db8::1/128',
      ]) {
        final action = cidr.contains(':')
            ? RuleAction.IP_CIDR6
            : RuleAction.IP_CIDR;
        expect(
          isSafetyRule(_rule(action, cidr, toBypass)),
          isTrue,
          reason: cidr,
        );
      }
      expect(
        isSafetyRule(const CountryRule(countryCode: 'lan', dest: toBypass)),
        isTrue,
      );
    });

    test('is not a public range, nor one sent anywhere else', () {
      expect(
        isSafetyRule(_rule(RuleAction.IP_CIDR, '203.0.113.0/24', toBypass)),
        isFalse,
      );
      expect(
        isSafetyRule(_rule(RuleAction.IP_CIDR, '10.0.0.0/8', toVpn)),
        isFalse,
      );
      expect(
        isSafetyRule(_rule(RuleAction.DOMAIN, 'router.lan', toBypass)),
        isFalse,
      );
    });
  });

  test('a rule for one address is an exact domain or a single host', () {
    expect(isAddressRule(_rule(RuleAction.DOMAIN, 'a.example', toVpn)), isTrue);
    expect(
      isAddressRule(_rule(RuleAction.IP_CIDR, '198.51.100.1/32', toVpn)),
      isTrue,
    );
    expect(
      isAddressRule(_rule(RuleAction.DOMAIN_SUFFIX, 'a.example', toVpn)),
      isFalse,
    );
    expect(
      isAddressRule(_rule(RuleAction.IP_CIDR, '198.51.100.0/24', toVpn)),
      isFalse,
    );
  });

  test('a rule stands where its kind says', () {
    expect(
      ruleTier(_rule(RuleAction.IP_CIDR, '10.0.0.0/8', toBypass)),
      RuleTier.safety,
    );
    expect(
      ruleTier(_rule(RuleAction.DOMAIN, 'a.example', toVpn).withPriority(true)),
      RuleTier.priority,
    );
    expect(
      ruleTier(_rule(RuleAction.DOMAIN, 'a.example', toVpn)),
      RuleTier.policy,
    );
  });

  group('in the file', () {
    final file = _lines([
      'IP-CIDR,10.0.0.0/8,DIRECT',
      'IP-CIDR,198.51.100.1/32,PROXY',
      'IP-CIDR,192.168.0.0/16,DIRECT',
      'PROCESS-NAME,org.example.chat,PROXY',
      'IP-CIDR,172.16.0.0/12,DIRECT',
      'MATCH,PROXY',
    ]);

    test('a safety rule keeps the place it has', () {
      // A host sent to the VPN is one past it, and on top, when sent back.
      expect(tiersInFile(file, file.take(5).toList()), [
        RuleTier.safety,
        RuleTier.safety,
        RuleTier.priority,
        null,
        RuleTier.policy,
      ]);
    });

    test('a domain rule above takes no addresses from it', () {
      final domains = _lines([
        'DOMAIN,one.example,PROXY',
        'IP-CIDR,192.168.0.0/16,DIRECT',
        'MATCH,PROXY',
      ]);
      expect(tiersInFile(domains, [domains[1]]), [RuleTier.safety]);
    });

    test('one sent elsewhere is found without its target', () {
      expect(tiersInFile(file, _lines(['IP-CIDR,172.16.0.0/12,PROXY'])), [
        RuleTier.policy,
      ]);
    });

    test('a line the file does not have has no place', () {
      expect(tiersInFile(file, _lines(['IP-CIDR,127.0.0.0/8,DIRECT'])), [null]);
    });

    test('of two equal lines each keeps its own place', () {
      final twice = _lines([
        'IP-CIDR,10.0.0.0/8,DIRECT',
        'PROCESS-NAME,org.example.chat,PROXY',
        'IP-CIDR,10.0.0.0/8,DIRECT',
        'MATCH,PROXY',
      ]);
      final rule = twice.first;
      expect(tiersInFile(twice, [rule, rule]), [
        RuleTier.safety,
        RuleTier.policy,
      ]);
      expect(tiersInFile(twice, [rule]), [RuleTier.safety]);
    });

    test('nothing below the MATCH counts', () {
      expect(
        tiersInFile(
          _lines(['MATCH,PROXY', 'IP-CIDR,10.0.0.0/8,DIRECT']),
          _lines(['IP-CIDR,10.0.0.0/8,DIRECT']),
        ),
        [null],
      );
    });
  });
}
