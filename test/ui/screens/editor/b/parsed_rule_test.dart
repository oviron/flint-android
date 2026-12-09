import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/profile_routing/rule_codec.dart';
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

  const spaced = <(String, String)>[
    ('RULE-SET, private, DIRECT', 'RULE-SET,private,DIRECT'),
    ('DOMAIN , src.example.com , @VPN', 'DOMAIN,src.example.com,@VPN'),
    (
      'IP-CIDR,10.0.0.0/8, DIRECT, no-resolve',
      'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
    ),
  ];
  for (final (line, value) in spaced) {
    test('reads «$line» as the core does', () {
      final r = ParsedRule.parseString(line);
      expect(r.value, value);
    });
  }

  test('a spaced RULE-SET keeps its list and target', () {
    final r = ParsedRule.parseString('RULE-SET, private, DIRECT');
    expect(r.ruleAction, RuleAction.RULE_SET);
    expect(r.ruleProvider, 'private');
    expect(r.ruleTarget, 'DIRECT');
  });

  // One reading of a rule line: the override dialog's ParsedRule and the
  // editor's codec agree on the target of every line.
  for (final line in [
    'DOMAIN-SUFFIX, example.com , Work',
    'domain-regex,^a{1,2}\$,REJECT',
    'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
    'AND,((DOMAIN,a.example),(NETWORK,UDP)),REJECT',
    'MATCH, VPN',
  ]) {
    test('«\$line» has one target for both readers', () {
      final codec = policyTargetOf(parseRoutingRules([line]).single);
      expect(ParsedRule.parseString(line).ruleTarget, codec);
    });
  }

  // A bracket in a regex is part of it, as the core reads the line.
  for (final line in [
    r'PROCESS-NAME-REGEX,^foo[(]bar$,DIRECT',
    r'DOMAIN-REGEX,^foo\(bar,DIRECT',
  ]) {
    test('«$line» is a rule to DIRECT for every reader', () {
      expect(ParsedRule.parseString(line).ruleTarget, 'DIRECT');
      expect(policyTargetOf(parseRoutingRules([line]).single), 'DIRECT');
      expect(ruleFormatError(line), isNull);
    });
  }

  test('a line of options alone breaks no reader', () {
    for (final line in ['src', 'no-resolve', 'DOMAIN,src', '']) {
      expect(ParsedRule.parseString(line).ruleTarget, isNotNull);
      expect(ruleFormatError(line), line);
    }
  });
}
