import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_problem.dart';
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

  test('a rule without its target does not pass', () {
    expect(ruleFormatError('MATCH,'), 'MATCH,');
    expect(ruleFormatError('DOMAIN,a.example,'), 'DOMAIN,a.example,');
    expect(ruleFormatError('DOMAIN,a.example'), 'DOMAIN,a.example');
    expect(ruleFormatError('AND,((NETWORK,TCP)),'), isNotNull);
    expect(ruleFormatError('MATCH, VPN'), isNull);
    expect(ruleFormatError('GEOIP,LAN,DIRECT,no-resolve'), isNull);
    expect(ruleFormatError(r'DOMAIN-REGEX,^a{1,3}\.example$,DIRECT'), isNull);
    expect(
      badRules(_config(['DOMAIN,a.example,DIRECT', 'MATCH,'])).firstOrNull,
      'MATCH,',
    );
    expect(badRules(_config(['MATCH,VPN'])).firstOrNull, isNull);
  });

  test('lists named by DNS and the sniffer are found and checked', () {
    final config = _config(['MATCH,VPN'])
      ..['dns'] = {
        'nameserver-policy': {
          'rule-set:private,ads': '192.168.1.1',
          'geosite:cn': '223.5.5.5',
        },
        'fake-ip-filter': ['rule-set:gone', '*.lan'],
      }
      ..['sniffer'] = {
        'skip-domain': ['rule-set:skip'],
      };
    expect(settingRuleSets(config)['dns'], {'private', 'ads', 'gone'});
    expect(settingRuleSets(config)['sniffer'], {'skip'});
    expect(missingReferences(config), containsAll(['private', 'gone', 'skip']));
    expect(missingReferences(config), isNot(contains('ads')));
    const yaml =
        'dns:\n  nameserver-policy:\n    "rule-set:private": 192.168.1.1\n'
        'rules:\n  - MATCH,DIRECT\n';
    expect(listUseIn(yaml, 'private'), isA<SectionUse>());
  });

  for (final target in [
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'COMPATIBLE',
    'PASS',
    'PASS-RULE',
    'GLOBAL',
  ]) {
    test('$target is a target of the core itself', () {
      final rules = ['DOMAIN-SUFFIX,example.org,$target', 'MATCH,VPN'];
      expect(missingReferences(_config(rules)), isEmpty);
    });
  }

  test('DNS takes no IP list, sniffer addresses no domain list', () {
    final config = <String, dynamic>{
      'dns': {
        'fake-ip-filter': ['rule-set:sites'],
      },
      'sniffer': {
        'skip-dst-address': ['rule-set:nets'],
        'force-domain': ['rule-set:force'],
      },
    };
    expect(listKindBlocker(config, 'sites', 'ipcidr'), 'dns');
    expect(listKindBlocker(config, 'force', 'ipcidr'), 'sniffer');
    expect(listKindBlocker(config, 'nets', 'domain'), 'sniffer');
    for (final id in ['sites', 'nets', 'force']) {
      expect(listKindBlocker(config, id, 'classical'), isNull);
    }
    expect(listKindBlocker(config, 'sites', 'domain'), isNull);
    expect(listKindBlocker(config, 'nets', 'ipcidr'), isNull);
    expect(listKindBlocker({'dns': null}, 'sites', 'ipcidr'), isNull);
  });

  group('circles', () {
    Map<String, dynamic> groups(Map<String, List<String>> members) => {
      'proxy-groups': [
        for (final g in members.entries)
          {'name': g.key, 'type': 'select', 'proxies': g.value},
      ],
    };

    test('of groups are found at any depth', () {
      expect(
        _firstCycle(
          groups({
            'A': ['B'],
            'B': ['A'],
          }),
        ),
        ['A', 'B', '…', 'A'],
      );
      expect(
        _firstCycle(
          groups({
            'top': ['node', 'A'],
            'A': ['node', 'B'],
            'B': ['C'],
            'C': ['DIRECT', 'A'],
          }),
        ),
        ['A', 'B', '…', 'A'],
      );
      expect(
        _firstCycle(
          groups({
            'A': ['A'],
          }),
        ),
        ['A', 'A'],
      );
    });

    test('are not groups that share a member', () {
      expect(
        _firstCycle(
          groups({
            'top': ['A', 'B', 'C'],
            'A': ['C'],
            'B': ['C'],
            'C': ['node'],
          }),
        ),
        isNull,
      );
      expect(_firstCycle({}), isNull);
    });

    test('of nodes dialing through each other are found', () {
      Map<String, dynamic> nodes(String second) => {
        'proxies': [
          {'name': 'A', 'dialer-proxy': 'B'},
          {'name': 'B', 'dialer-proxy': second},
        ],
      };
      expect(_firstCycle(nodes('A')), ['A', 'B', '…', 'A']);
      expect(_firstCycle(nodes('DIRECT')), isNull);
    });
  });

  test('every problem of a config is listed, not the first', () async {
    final problems = await allProfileProblems({
      'proxy-groups': [
        {
          'name': 'VPN',
          'type': 'select',
          'proxies': ['DIRECT'],
          'filter': '(',
        },
      ],
      'rules': ['DOMAIN,a.example,Gone', 'MATCH,'],
    }, (_) async => 'missing closing )');
    expect(problems.map((p) => p.runtimeType.toString()), [
      'BadRule',
      'BadFilter',
      'MissingName',
    ]);
  });

  test('every circle is listed, each the same way before and after', () {
    final config = {
      'proxy-groups': [
        {
          'name': 'B',
          'type': 'select',
          'proxies': ['A'],
        },
        {
          'name': 'A',
          'type': 'select',
          'proxies': ['B'],
        },
        {
          'name': 'D',
          'type': 'select',
          'proxies': ['C'],
        },
        {
          'name': 'C',
          'type': 'select',
          'proxies': ['D'],
        },
      ],
    };
    expect(allCycles(config), [
      ['B', 'A', '…', 'B'],
      ['A', 'B', '…', 'A'],
      ['D', 'C', '…', 'D'],
      ['C', 'D', '…', 'C'],
    ]);
  });
  test('circles that share a group are all seen, link by link', () {
    Map<String, dynamic> groups(Map<String, List<String>> links) => {
      'proxy-groups': [
        for (final MapEntry(:key, :value) in links.entries)
          {'name': key, 'type': 'select', 'proxies': value},
      ],
    };
    Set<String> links(Map<String, List<String>> g) => {
      for (final c in allCycles(groups(g))) '${c[0]}>${c[1]}',
    };
    final before = links({
      'A': ['B', 'C'],
      'B': ['A'],
      'C': ['DIRECT'],
    });
    // C → B closes a second circle through B: new links in a circle.
    final added = links({
      'A': ['B', 'C'],
      'B': ['A'],
      'C': ['B'],
    });
    expect(added.difference(before), {'A>C', 'C>B'});
    // Taking A → B away mends one circle and adds no new link.
    final mended = links({
      'A': ['C'],
      'B': ['A'],
      'C': ['B'],
    });
    expect(mended.difference(added), isEmpty);
  });

  test(
    'mending one of two circles through a group is no new problem',
    () async {
      Future<Set<String>> problems(Map<String, List<String>> g) async => {
        for (final p in await allProfileProblems({
          'proxy-groups': [
            for (final MapEntry(:key, :value) in g.entries)
              {'name': key, 'type': 'select', 'proxies': value},
          ],
        }, (_) async => ''))
          if (p is Cycle) p.names.join('>'),
      };
      final before = await problems({
        'A': ['B'],
        'B': ['A', 'C'],
        'C': ['A'],
      });
      final mended = await problems({
        'A': ['B'],
        'B': ['C'],
        'C': ['A'],
      });
      expect(mended.difference(before), isEmpty);
      expect(mended, isNotEmpty);
    },
  );
}

List<String>? _firstCycle(Map<dynamic, dynamic> config) =>
    allCycles(config).firstOrNull;
