import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _config(List<String> rules) => {
  'proxies': [
    {'name': 'A', 'type': 'ss', 'dialer-proxy': 'VPN'},
  ],
  'proxy-providers': {'blanc': {}},
  'proxy-groups': [
    {
      'name': 'VPN',
      'type': 'select',
      'proxies': ['A', 'DIRECT'],
      'use': ['blanc'],
    },
  ],
  'rule-providers': {'ads': {}},
  'sub-rules': {
    'games': ['MATCH,VPN'],
  },
  'rules': rules,
};

void main() {
  test('a profile whose names all resolve has nothing missing', () {
    expect(
      missingReferences(
        _config([
          'IN-TYPE,INNER,DIRECT',
          'RULE-SET, ads, REJECT',
          'AND,((RULE-SET,ads),(NETWORK,TCP)),REJECT',
          'SUB-RULE,(NETWORK,UDP),games',
          'GEOIP,LAN,DIRECT,no-resolve',
          'MATCH, VPN',
        ]),
      ),
      isEmpty,
    );
  });

  test('a mistyped target is named exactly', () {
    expect(missingReferences(_config(['MATCH,VNP'])), ['VNP']);
  });

  test('missing lists, scenarios, members and subscriptions are named', () {
    final config = _config([
      'OR,((RULE-SET,gone),(DOMAIN,a.example)),DIRECT',
      'SUB-RULE,(NETWORK,UDP),nope',
      'MATCH,VPN',
    ]);
    (config['proxy-groups'] as List).add({
      'name': 'X',
      'type': 'select',
      'proxies': ['ghost'],
      'use': ['missing-sub'],
    });
    expect(
      missingReferences(config),
      containsAll(['gone', 'nope', 'ghost', 'missing-sub']),
    );
  });

  test('a list is found in plain, spaced and composite rules', () {
    const plain =
        'rules:\n  - DOMAIN,a.example,DIRECT\n  - RULE-SET, ads, REJECT\n';
    expect((listUseIn(plain, 'ads')! as RuleUse).number, 2);
    const composite =
        'rules:\n  - AND,((RULE-SET,ads),(NETWORK,TCP)),REJECT\n  - MATCH,DIRECT\n';
    expect((listUseIn(composite, 'ads')! as RuleUse).number, 1);
    const scenario =
        'sub-rules:\n  games:\n    - NOT,((RULE-SET,ads)),DIRECT\nrules:\n  - MATCH,DIRECT\n';
    expect((listUseIn(scenario, 'ads')! as ScenarioUse).scenario, 'games');
    expect(listUseIn(plain, 'adsx'), isNull);
  });
}
