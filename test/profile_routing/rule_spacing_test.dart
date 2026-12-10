import 'dart:convert';

import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flutter_test/flutter_test.dart';

// Every way a rule line may be spelled, next to the plain one: mihomo drops
// the spaces around each field and takes the type in any case.
const _spellings = [
  ('RULE-SET, private, DIRECT', 'RULE-SET,private,DIRECT'),
  ('RULE-SET ,private ,DIRECT', 'RULE-SET,private,DIRECT'),
  ('  RULE-SET  ,  private  ,  DIRECT  ', 'RULE-SET,private,DIRECT'),
  ('rule-set,private,DIRECT', 'RULE-SET,private,DIRECT'),
  (
    'IP-CIDR, 192.0.2.0/24, Work, no-resolve',
    'IP-CIDR,192.0.2.0/24,Work,no-resolve',
  ),
  (
    'IP-CIDR, 192.0.2.0/24, Work, src, no-resolve',
    'IP-CIDR,192.0.2.0/24,Work,src,no-resolve',
  ),
  ('GEOIP, RU, DIRECT , no-resolve ', 'GEOIP,RU,DIRECT,no-resolve'),
  ('DOMAIN-REGEX, ^ads , REJECT', 'DOMAIN-REGEX,^ads,REJECT'),
  (
    'PROCESS-NAME, org.example.chat, Work',
    'PROCESS-NAME,org.example.chat,Work',
  ),
  (
    'SUB-RULE, (PROCESS-NAME, org.example.chat), web',
    'SUB-RULE,(PROCESS-NAME,org.example.chat),web',
  ),
  (
    'SUB-RULE, ( IP-CIDR, 192.0.2.0/24, no-resolve ) , web',
    'SUB-RULE,(IP-CIDR,192.0.2.0/24,no-resolve),web',
  ),
  (
    'AND, ((RULE-SET, private), (NETWORK, UDP)), Work',
    'AND,((RULE-SET,private),(NETWORK,UDP)),Work',
  ),
  (
    'and , ( ( RULE-SET , private ) , ( NETWORK , UDP ) ) , Work',
    'AND,((RULE-SET,private),(NETWORK,UDP)),Work',
  ),
  ('NOT, ((DOMAIN, a.example)), REJECT', 'NOT,((DOMAIN,a.example)),REJECT'),
  ('MATCH, Work', 'MATCH,Work'),
  ('match ,  Work ', 'MATCH,Work'),
];

String _file(List<String> rules) => jsonEncode({
  'proxy-groups': [
    for (final name in ['PROXY', 'Work'])
      {
        'name': name,
        'type': 'select',
        'proxies': ['DIRECT'],
      },
  ],
  'rule-providers': {
    'private': {'type': 'http', 'behavior': 'domain', 'url': 'https://x.test'},
  },
  'sub-rules': {
    'web': [
      for (final r in rules)
        if (!r.contains('SUB-RULE')) r,
    ],
  },
  'rules': rules,
});

List<String> _rules(String yaml) => ProfileRulesDocument(yaml).ruleLines;

Future<List<String>> _missing(List<String> rules) => missingInConfig(
  jsonDecode(_file(rules)) as Map<String, dynamic>,
  encode: (c) async => jsonEncode(c),
  splits: false,
  convert: (_) async {},
);

void main() {
  for (final (spelled, plain) in _spellings) {
    group('«$spelled»', () {
      final rule = RoutingRule.parse(spelled);

      test('means what the plain line does', () {
        final same = RoutingRule.parse(plain);
        expect(rule, isNot(isA<PassthroughRule>()));
        expect(rule, same);
        expect(rule.hashCode, same.hashCode);
        expect(rule.canonical, plain);
        expect(policyTargetOf(rule), policyTargetOf(same));
      });

      test('is written back as it was', () {
        expect(rule.serialize(), spelled);
        final file = _file([spelled]);
        final doc = ProfileRulesDocument(file);
        expect(_rules(doc.withRules(doc.rules)), [spelled]);
      });

      test('is accepted by the check of an edit', () async {
        expect(await _missing([spelled]), isEmpty);
      });

      test('is modelled and placed like the plain one', () {
        final m = RoutingModel.fromYaml(_file([spelled]));
        final p = RoutingModel.fromYaml(_file([plain]));
        Object rows(ScenarioRule r) => switch (r) {
          RawScenarioRule(:final raw) => raw,
          _ => r,
        };
        expect(m.globalRules.map(rows), p.globalRules.map(rows));
        expect(
          {for (final a in m.apps) a.packageName: a.dest},
          {for (final a in p.apps) a.packageName: a.dest},
        );
        expect(m.fallbackTarget, p.fallbackTarget);
        expect(m.isReferencedByRule('Work'), p.isReferencedByRule('Work'));
        expect(
          m.scenarios.single.rules.map(rows),
          p.scenarios.single.rules.map(rows),
        );
        expect(
          rulePlaceOf(_file([spelled]), 1).runtimeType,
          rulePlaceOf(_file([plain]), 1).runtimeType,
        );
      });
    });
  }

  test('what really is missing is still found, by its name', () async {
    expect(
      await _missing([
        'RULE-SET, lost, DIRECT',
        'DOMAIN, a.example, Gone',
        'AND, ((RULE-SET, lost), (NETWORK, UDP)), Work',
      ]),
      ['proxy [Gone] not found', 'rule set [lost] not found'],
    );
  });

  test('an app route is found again after a subscription update', () {
    final result = reapplyAppRouting(
      previous: _file(['PROCESS-NAME, org.example.chat, Work']),
      fresh: _file(['PROCESS-NAME,org.example.chat,PROXY', 'MATCH, PROXY']),
    );
    expect(result.conflicts, 1);
    expect(result.overlaid, 0);
  });

  test('an edited rule takes the plain form, the others stay', () {
    const other = 'RULE-SET, private, Work';
    final file = _file(['DOMAIN, a.example, DIRECT', other, 'MATCH, PROXY']);
    final m = RoutingModel.fromYaml(file);
    final next = m.withRuleDestination(null, m.ruleRef(null, 0), toBlock);
    expect(_rules(next.patchOnto(file)), [
      'DOMAIN,a.example,REJECT',
      other,
      'MATCH, PROXY',
    ]);
  });

  test('lines below the first MATCH keep their very text', () {
    const below = [
      'IP-CIDR, 192.0.2.0/24, Work, no-resolve, src',
      'IP-CIDR,198.51.100.0/24,Work,no-resolve,src',
      'match, DIRECT',
    ];
    final file = _file(['MATCH,PROXY', ...below]);
    final m = RoutingModel.fromYaml(file);
    expect(m.spareFallback, 'DIRECT');
    expect(_rules(m.withFallback(toBlock).patchOnto(file)), [
      'MATCH,REJECT',
      ...below,
    ]);
  });

  test('a tab is part of the field, as it is for the core', () async {
    expect(await _missing(['RULE-SET,\tprivate,DIRECT']), [
      'rule set [\tprivate] not found',
    ]);
  });

  test('the target is found in lines that are not modelled', () {
    for (final (line, target) in const [
      (r'DOMAIN-REGEX, ^a{1,2}$, Work', 'Work'),
      ('IP-CIDR, 192.0.2.0/24, Work, no-resolve, extra', 'Work'),
      ('AND, ((OR, ((DOMAIN, a), (DOMAIN, b))), (NETWORK, UDP)), Work', 'Work'),
      ('FOO-BAR, x, Work, no-resolve', 'Work'),
    ]) {
      final rule = RoutingRule.parse(line);
      expect(policyTargetOf(rule), target, reason: line);
      expect(rule.serialize(), line);
    }
  });
}
