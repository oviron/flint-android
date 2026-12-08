import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = <(String, RuleAction, String, String, bool, bool)>[
    (
      'DOMAIN,src.example.com,@VPN',
      RuleAction.DOMAIN,
      'src.example.com',
      '@VPN',
      false,
      false,
    ),
    (
      'DOMAIN-SUFFIX,no-resolve.example,DIRECT',
      RuleAction.DOMAIN_SUFFIX,
      'no-resolve.example',
      'DIRECT',
      false,
      false,
    ),
    (
      'DOMAIN,a.example,srcgroup',
      RuleAction.DOMAIN,
      'a.example',
      'srcgroup',
      false,
      false,
    ),
    (
      'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
      RuleAction.IP_CIDR,
      '10.0.0.0/8',
      'DIRECT',
      false,
      true,
    ),
    (
      'IP-CIDR,10.0.0.0/8,REJECT,src,no-resolve',
      RuleAction.IP_CIDR,
      '10.0.0.0/8',
      'REJECT',
      true,
      true,
    ),
    (
      'AND,((DOMAIN,src.example.com),(NETWORK,UDP)),REJECT',
      RuleAction.AND,
      '((DOMAIN,src.example.com),(NETWORK,UDP))',
      'REJECT',
      false,
      false,
    ),
  ];
  for (final (line, action, content, target, src, noResolve) in cases) {
    test('reads $line', () {
      final r = ParsedRule.parseString(line);
      expect(r.ruleAction, action);
      expect(r.content, content);
      expect(r.ruleTarget, target);
      expect(r.src, src);
      expect(r.noResolve, noResolve);
      expect(r.value, line);
    });
  }
}
