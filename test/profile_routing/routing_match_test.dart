import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_undo.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flutter_test/flutter_test.dart';

String _file(List<String> rules) => [
  'proxy-groups:',
  '  - {name: PROXY, type: select, proxies: [DIRECT]}',
  '  - {name: Work, type: select, proxies: [DIRECT]}',
  'rules:',
  for (final r in rules) '  - $r',
  '',
].join('\n');

List<String> _rules(RoutingModel m, String file) =>
    serializeRoutingRules(ProfileRulesDocument(m.patchOnto(file)).rules);

void main() {
  // UDP that Work cannot carry goes on to the second MATCH.
  final twice = _file([
    'DOMAIN-SUFFIX,a.example,DIRECT',
    'MATCH,Work',
    'MATCH,DIRECT',
  ]);

  test('the first MATCH is «everything else», the next its spare', () {
    final m = RoutingModel.fromYaml(twice);
    expect(m.fallbackTarget, 'Work');
    expect(m.spareFallback, 'DIRECT');
    expect(m.globalRules, hasLength(1));
  });

  test('no edit drops the spare', () {
    final m = RoutingModel.fromYaml(twice);
    expect(_rules(m, twice), [
      'DOMAIN-SUFFIX,a.example,DIRECT',
      'MATCH,Work',
      'MATCH,DIRECT',
    ]);
    const rule = MatchRule(
      action: RuleAction.DOMAIN_SUFFIX,
      value: 'b.example',
      dest: toBlock,
    );
    expect(_rules(m.withRuleAdded(null, rule), twice), [
      'DOMAIN-SUFFIX,a.example,DIRECT',
      'DOMAIN-SUFFIX,b.example,REJECT',
      'MATCH,Work',
      'MATCH,DIRECT',
    ]);
    for (final mode in TunnelMode.values) {
      final switched = switchTunnelMode(
        current: m,
        stashInclude: const [],
        stashExclude: const [],
        newMode: mode,
      ).model;
      expect(_rules(switched, twice).last, 'MATCH,DIRECT');
      expect(
        _rules(switched.withModeUndone(before: m, after: switched), twice),
        _rules(m, twice),
      );
    }
  });

  test('«everything else» changes the first MATCH, and undoes it', () {
    final m = RoutingModel.fromYaml(twice);
    final blocked = m.withFallback(toBlock);
    expect(_rules(blocked, twice), [
      'DOMAIN-SUFFIX,a.example,DIRECT',
      'MATCH,REJECT',
      'MATCH,DIRECT',
    ]);
    final reread = RoutingModel.fromYaml(blocked.patchOnto(twice));
    expect(_rules(reread.withFallbackOf(m), twice), _rules(m, twice));
  });

  test('every line below a MATCH stays there, in order', () {
    const below = [
      'DOMAIN,udp.example,Work',
      'MATCH,DIRECT',
      'PROCESS-NAME,org.udp,DIRECT',
      'MATCH,REJECT',
    ];
    final file = _file(['MATCH,PROXY', ...below]);
    final m = RoutingModel.fromYaml(file);
    expect(m.globalRules, isEmpty);
    expect(m.appAssignment('org.udp'), isNull);
    expect(m.isReferencedByRule('Work'), isTrue);
    for (final edited in [
      m,
      m.copyWith(apps: const []),
      m.withFallback(toVpn),
    ]) {
      expect(_rules(edited, file), ['MATCH,PROXY', ...below]);
    }
  });

  test('a file without MATCH is left without', () {
    final file = _file(['DOMAIN,a.example,DIRECT']);
    expect(_rules(RoutingModel.fromYaml(file), file), [
      'DOMAIN,a.example,DIRECT',
    ]);
  });

  test('the editor points to the MATCH that works', () {
    expect(rulePlaceOf(twice, 1), const ChainPlace(0));
    expect(rulePlaceOf(twice, 2), isA<FallbackPlace>());
    expect(rulePlaceOf(twice, 3), isA<FallbackPlace>());
    expect(
      rulePlaceOf(_file(['MATCH,PROXY', 'DOMAIN,udp.example,DIRECT']), 2),
      isNull,
    );
  });

  test('undoing «everything else» brings back its group and moves no app', () {
    final file = [
      'proxy-groups:',
      '  - {name: PROXY, type: select, proxies: [DIRECT]}',
      '  - {name: Work, type: select, proxies: [DIRECT]}',
      'tun: {include-package: [org.example]}',
      'rules:',
      '  - PROCESS-NAME,org.example,PROXY',
      '  - MATCH,Work',
      '',
    ].join('\n');
    final m = RoutingModel.fromYaml(file);
    final blocked = m.withFallback(toBlock).patchOnto(file);
    final reread = RoutingModel.fromYaml(blocked);
    final undone = reread.withFallbackOf(m).patchOnto(blocked);
    final rules = serializeRoutingRules(ProfileRulesDocument(undone).rules);
    expect(rules, contains('PROCESS-NAME,org.example,PROXY'));
    expect(rules.last, 'MATCH,Work');
  });

  test('a MATCH to a group with brackets in its name is the exit', () {
    final file = [
      'proxy-groups:',
      '  - {name: PROXY, type: select, proxies: [DIRECT]}',
      '  - {name: Work (EU), type: select, proxies: [DIRECT]}',
      'rules:',
      '  - MATCH,Work (EU)',
      '  - MATCH,DIRECT',
      '',
    ].join('\n');
    expect(RoutingModel.fromYaml(file).exitGroup, 'Work (EU)');
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'PROXY', 'type': 'select'},
          {'name': 'Work (EU)', 'type': 'select'},
        ],
        'rules': ['MATCH,Work (EU)', 'MATCH,DIRECT'],
      }),
      'Work (EU)',
    );
  });

  test('a line of options alone names no target', () {
    expect(
      policyTargetOf(parseRoutingRules(['src,no-resolve']).single),
      isNull,
    );
  });

  test(
    'a safety rule below a wider route stays below it; a new one goes up',
    () {
      final file = [
        'proxy-groups:',
        '  - {name: PROXY, type: select, proxies: [DIRECT]}',
        'tun: {include-package: [org.web]}',
        'rules:',
        '  - IP-CIDR,10.1.0.0/16,PROXY,no-resolve',
        '  - IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
        '  - MATCH,PROXY',
        '',
      ].join('\n');
      final routed = RoutingModel.fromYaml(file)
          .withAppRoute('org.web', toBlock)
          .withRuleAdded(
            null,
            const MatchRule(
              action: RuleAction.IP_CIDR,
              value: '192.168.0.0/16',
              dest: toBypass,
            ),
          );
      final rules = serializeRoutingRules(
        ProfileRulesDocument(routed.patchOnto(file)).rules,
      );
      expect(rules.first, startsWith('IP-CIDR,192.168.0.0/16,DIRECT'));
      expect(
        rules.indexOf('IP-CIDR,10.1.0.0/16,PROXY,no-resolve'),
        lessThan(rules.indexOf('IP-CIDR,10.0.0.0/8,DIRECT,no-resolve')),
      );
    },
  );

  test('an app or a rule sent to a group with brackets reads back', () {
    final file = [
      'proxy-groups:',
      '  - {name: PROXY, type: select, proxies: [DIRECT]}',
      '  - {name: Work (EU), type: select, proxies: [DIRECT]}',
      'tun: {include-package: [com.android.chrome]}',
      'rules:',
      '  - PROCESS-NAME,com.android.chrome,Work (EU)',
      '  - DOMAIN,a.example,Work (EU)',
      '  - MATCH,PROXY',
      '',
    ].join('\n');
    final m = RoutingModel.fromYaml(file);
    expect(m.appRoute('com.android.chrome'), const ToGroup('Work (EU)'));
    final rule = parseRoutingRules(['DOMAIN,a.example,Work (EU)']).single;
    expect(rule, isA<TypedRule>());
    expect(policyTargetOf(rule), 'Work (EU)');
  });

  test('a safety rule written with spaces keeps its place too', () {
    final file = [
      'proxy-groups:',
      '  - {name: PROXY, type: select, proxies: [DIRECT]}',
      'tun: {include-package: [org.web]}',
      'rules:',
      '  - IP-CIDR, 10.1.0.0/16, PROXY, no-resolve',
      '  - IP-CIDR, 10.0.0.0/8, DIRECT, no-resolve',
      '  - MATCH,PROXY',
      '',
    ].join('\n');
    final rules = serializeRoutingRules(
      ProfileRulesDocument(
        RoutingModel.fromYaml(
          file,
        ).withAppRoute('org.web', toBlock).patchOnto(file),
      ).rules,
    ).map((r) => r.replaceAll(' ', '')).toList();
    expect(
      rules.indexOf('IP-CIDR,10.1.0.0/16,PROXY,no-resolve'),
      lessThan(rules.indexOf('IP-CIDR,10.0.0.0/8,DIRECT,no-resolve')),
    );
  });

  group('a rule sent elsewhere keeps its place among the app routes', () {
    List<String> retarget(List<String> lines, String value) {
      final file = [
        'proxy-groups:',
        '  - {name: Proxy, type: select, proxies: [DIRECT]}',
        'tun: {include-package: [org.example]}',
        'rules:',
        for (final l in lines) '  - $l',
        '  - MATCH,Proxy',
        '',
      ].join('\n');
      final m = RoutingModel.fromYaml(file);
      final rule = m.globalRules.firstWhere(
        (r) => r is MatchRule && r.value == value,
      );
      final next = m.withRuleDestination(null, (rule: rule, nth: 0), toBypass);
      return serializeRoutingRules(
        ProfileRulesDocument(next.patchOnto(file)).rules,
      );
    }

    test('below a blocked app it stays below', () {
      final rules = retarget([
        'PROCESS-NAME,org.example,REJECT',
        'IP-CIDR,203.0.113.7/32,Proxy',
      ], '203.0.113.7/32');
      expect(rules.indexOf('PROCESS-NAME,org.example,REJECT'), 0);
      expect(rules[1], startsWith('IP-CIDR,203.0.113.7/32,DIRECT'));
    });

    test('above an app route under another address rule it stays above', () {
      final rules = retarget([
        'IP-CIDR,198.51.100.1/32,Proxy',
        'IP-CIDR,203.0.113.7/32,REJECT',
        'PROCESS-NAME,org.example,REJECT',
      ], '203.0.113.7/32');
      expect(
        rules.indexWhere((r) => r.startsWith('IP-CIDR,203.0.113.7/32,DIRECT')),
        lessThan(rules.indexOf('PROCESS-NAME,org.example,REJECT')),
      );
    });
  });

  test('a list sent to a group still shows where it is used', () {
    final file = [
      'proxy-groups:',
      '  - {name: PROXY, type: select, proxies: [DIRECT]}',
      '  - {name: Work, type: select, proxies: [DIRECT]}',
      'rule-providers:',
      '  ads: {type: inline, behavior: domain, payload: [a.example]}',
      'rules:',
      '  - RULE-SET,ads,Work',
      '  - MATCH,PROXY',
      '',
    ].join('\n');
    expect(
      listUses(RoutingModel.fromYaml(file), 'ads').single.scenario,
      isNull,
    );
  });

  test('a route of another app moves no exception for one address', () {
    final file = [
      'proxy-groups:',
      '  - {name: Proxy, type: select, proxies: [DIRECT]}',
      'tun: {include-package: [org.example, org.other]}',
      'rules:',
      '  - IP-CIDR,203.0.113.7/32,DIRECT,no-resolve',
      '  - PROCESS-NAME,org.example,REJECT',
      '  - IP-CIDR,203.0.113.7/32,REJECT,src',
      '  - IP-CIDR,10.0.0.0/8,DIRECT',
      '  - IP-CIDR,10.0.0.0/8,Proxy,src',
      '  - MATCH,Proxy',
      '',
    ].join('\n');
    final rules = serializeRoutingRules(
      ProfileRulesDocument(
        RoutingModel.fromYaml(
          file,
        ).withAppRoute('org.other', toBlock).patchOnto(file),
      ).rules,
    );
    expect(
      rules.indexOf('IP-CIDR,203.0.113.7/32,DIRECT,no-resolve'),
      lessThan(rules.indexOf('PROCESS-NAME,org.example,REJECT')),
    );
    expect(
      rules.indexOf('IP-CIDR,10.0.0.0/8,DIRECT'),
      lessThan(rules.indexOf('IP-CIDR,10.0.0.0/8,Proxy,src')),
    );
  });

  test('deleting one rule for an address moves no other over an app', () {
    final file = [
      'proxy-groups:',
      '  - {name: Proxy, type: select, proxies: [DIRECT]}',
      'tun: {include-package: [org.example]}',
      'rules:',
      '  - IP-CIDR,192.168.1.10/32,Proxy',
      '  - PROCESS-NAME,org.example,REJECT',
      '  - IP-CIDR,192.168.1.10/32,DIRECT',
      '  - MATCH,Proxy',
      '',
    ].join('\n');
    final m = RoutingModel.fromYaml(file);
    final first = m.globalRules.firstWhere(
      (r) => r is MatchRule && ruleDestination(r) is! ToBypass,
    );
    final rules = serializeRoutingRules(
      ProfileRulesDocument(
        m.withoutRule(null, (rule: first, nth: 0)).patchOnto(file),
      ).rules,
    );
    expect(rules, [
      'PROCESS-NAME,org.example,REJECT',
      'IP-CIDR,192.168.1.10/32,DIRECT',
      'MATCH,Proxy',
    ]);
  });

  group('of two equal rules around an app route', () {
    final file = [
      'proxy-groups:',
      '  - {name: Proxy, type: select, proxies: [DIRECT]}',
      'tun: {include-package: [org.example]}',
      'rules:',
      '  - IP-CIDR,192.168.1.10/32,DIRECT',
      '  - PROCESS-NAME,org.example,REJECT',
      '  - IP-CIDR,192.168.1.10/32,DIRECT',
      '  - MATCH,Proxy',
      '',
    ].join('\n');
    List<String> without(int nth) {
      final m = RoutingModel.fromYaml(file);
      final rule = m.globalRules.first;
      return serializeRoutingRules(
        ProfileRulesDocument(
          m.withoutRule(null, (rule: rule, nth: nth)).patchOnto(file),
        ).rules,
      );
    }

    test('deleting the top one lets the app block hold', () {
      expect(without(0), [
        'PROCESS-NAME,org.example,REJECT',
        'IP-CIDR,192.168.1.10/32,DIRECT',
        'MATCH,Proxy',
      ]);
    });

    test('deleting the lower one keeps the top one above the app', () {
      expect(without(1), [
        'IP-CIDR,192.168.1.10/32,DIRECT',
        'PROCESS-NAME,org.example,REJECT',
        'MATCH,Proxy',
      ]);
    });
  });

  group('a deletion leaves every other line where it was', () {
    List<String> written(String yaml) => ProfileRulesDocument(yaml).ruleLines;
    String fileOf(List<String> lines) => [
      'proxy-groups:',
      '  - {name: Proxy, type: select, proxies: [DIRECT]}',
      '  - {name: Work, type: select, proxies: [DIRECT]}',
      'rules:',
      for (final l in lines) "  - '$l'",
      "  - 'MATCH,Proxy'",
      '',
    ].join('\n');

    const others = [
      'PROCESS-NAME,org.example,REJECT',
      'SUB-RULE,(PROCESS-NAME,org.other),work',
      'IP-CIDR,192.168.1.10/32,Proxy,no-resolve',
      'IP-CIDR,192.168.0.0/16,Work',
      'DOMAIN-SUFFIX,example.com,REJECT',
      'RULE-SET,lan,REJECT',
      'AND,((NETWORK,udp),(DST-PORT,443)),REJECT',
    ];

    // Every type with a plain value, with each of the options it may carry.
    const values = {
      'GEOIP': ['private', 'LAN', 'RU'],
      'IP-CIDR': [
        '10.0.0.0/8',
        '127.0.0.0/8',
        '192.168.1.10/32',
        '203.0.113.7/32',
        '203.0.113.0/24',
      ],
      'IP-CIDR6': ['fc00::/7', '2001:db8::1/128'],
      'IP-SUFFIX': ['0.0.0.1/8'],
      'IP-ASN': ['64500'],
      'SRC-GEOIP': ['private'],
      'SRC-IP-CIDR': ['192.168.0.0/16'],
      'RULE-SET': ['private'],
      'DOMAIN': ['localhost'],
      'DOMAIN-SUFFIX': ['local'],
      'DOMAIN-KEYWORD': ['lan'],
      'GEOSITE': ['private'],
      'DST-PORT': ['53'],
      'NETWORK': ['udp'],
      'UID': ['10001'],
      'PROCESS-NAME-REGEX': ['org[.].*'],
    };
    const flagless = {'DOMAIN-REGEX', 'PROCESS-NAME-REGEX'};
    final kinds = [
      for (final MapEntry(key: type, value: list) in values.entries)
        for (final value in list)
          for (final flags in [
            '',
            if (!flagless.contains(type)) ...[
              ',src',
              ',no-resolve',
              ',src,no-resolve',
              ',no-resolve,src',
            ],
          ])
            for (final target in ['DIRECT', 'Work'])
              '$type,$value,$target$flags',
      for (final flags in ['', ',src', ',no-resolve'])
        for (final payload in const [
          'AND,((GEOIP,private),(NETWORK,udp))',
          'AND,((IP-CIDR,10.0.0.0/8,src),(DST-PORT,53))',
          'OR,((IP-CIDR,10.0.0.0/8,no-resolve),(DOMAIN,localhost))',
          'OR,((AND,((GEOIP,lan),(NETWORK,tcp))),(GEOIP,private))',
          'NOT,((GEOIP,private))',
          'NOT,((GEOIP,private,no-resolve))',
        ])
          '$payload,DIRECT$flags',
      for (final clause in const [
        'GEOIP,private',
        'GEOIP,private,src',
        'GEOIP,private,no-resolve',
        'IP-CIDR,10.0.0.0/8,src,no-resolve',
        'RULE-SET,private,src',
      ])
        'SUB-RULE,($clause),work',
      'SUB-RULE,(AND,((GEOIP,private),(NETWORK,udp))),work',
      'GEOIP,private,DIRECT,odd',
    ];

    for (final safety in kinds) {
      test(safety, () {
        // Each two other lines in turn, with twins around and between them.
        final files = [
          for (final (i, a) in others.indexed)
            for (final b in [others[(i + 1) % others.length]])
              for (final mask in [2, 3, 5, 6, 7])
                [
                  if (mask & 1 != 0) safety,
                  a,
                  if (mask & 2 != 0) safety,
                  b,
                  if (mask & 4 != 0) safety,
                ],
        ];
        for (final lines in files) {
          final yaml = fileOf(lines);
          final m = RoutingModel.fromYaml(yaml);
          for (var i = 0; i < m.globalRules.length; i++) {
            final line = m.globalRules[i].origin!.line;
            expect(
              written(m.withoutRule(null, m.ruleRef(null, i)).patchOnto(yaml)),
              [...lines]
                ..removeAt(line)
                ..add('MATCH,Proxy'),
              reason: '$lines without line $line',
            );
          }
          for (final app in m.apps) {
            final rest = m.copyWith(
              apps: [
                for (final a in m.apps)
                  if (a != app) a,
              ],
            );
            expect(written(rest.patchOnto(yaml)), [
              for (final l in lines)
                if (!l.contains(app.packageName)) l,
              'MATCH,Proxy',
            ], reason: '$lines without ${app.packageName}');
          }
        }
      });
    }

    test('also one for a tunnel app the file has no line for', () {
      const safety = 'GEOIP,private,DIRECT,no-resolve';
      const block = 'PROCESS-NAME,org.example,REJECT';
      const wide = 'DOMAIN-SUFFIX,example.com,REJECT';
      final yaml =
          'tun: {include-package: [org.example, org.added]}\n'
          '${fileOf([wide, safety, block, safety])}';
      final m = RoutingModel.fromYaml(yaml);
      List<String> without(int i) =>
          written(m.withoutRule(null, m.ruleRef(null, i)).patchOnto(yaml));
      expect(without(1), [wide, block, safety, 'MATCH,Proxy']);
      expect(without(2), [wide, safety, block, 'MATCH,Proxy']);
      final app = m.copyWith(
        apps: [
          for (final a in m.apps)
            if (a.packageName != 'org.added') a,
        ],
      );
      expect(written(app.patchOnto(yaml)), [
        wide,
        safety,
        block,
        safety,
        'MATCH,Proxy',
      ]);
    });

    test('with another edit a twin still keeps its side of the app', () {
      const safety = 'GEOIP,private,DIRECT,no-resolve';
      const block = 'PROCESS-NAME,org.example,REJECT';
      const added = 'PROCESS-NAME,org.added,Proxy';
      final yaml =
          'tun: {include-package: [org.example]}\n'
          '${fileOf([safety, block, safety])}';
      final m = RoutingModel.fromYaml(yaml).withAppRoute('org.added', toVpn);
      List<String> without(int i) =>
          written(m.withoutRule(null, m.ruleRef(null, i)).patchOnto(yaml));
      expect(without(0), [block, added, safety, 'MATCH,Proxy']);
      expect(without(1), [safety, block, added, 'MATCH,Proxy']);
    });

    test('and the rest of the text byte for byte', () {
      const yaml = '''
# mine
proxy-groups:
  - {name: Proxy, type: select, proxies: [DIRECT]} # the exit
sub-rules: {work: ["GEOIP,private,DIRECT,src"]}
rules:
  # home
  - "IP-CIDR, 192.168.0.0/16, DIRECT, src"   # lan
  # apps
  - PROCESS-NAME,org.example,REJECT

  - 'DOMAIN-REGEX,^a\\/b\$,REJECT'
  - geoip,private,DIRECT,no-resolve,src # last
  - MATCH,Proxy,no-resolve
dns: {enable: true}
''';
      final m = RoutingModel.fromYaml(yaml);
      for (final (i, r) in m.globalRules.indexed) {
        final line = written(yaml)[r.origin!.line];
        expect(
          m.withoutRule(null, m.ruleRef(null, i)).patchOnto(yaml),
          [
            for (final l in yaml.split('\n'))
              if (!l.contains(line)) l,
          ].join('\n'),
          reason: line,
        );
      }
    });

    test('in a list written on one line too', () {
      const yaml =
          'proxy-groups: [{name: Proxy, type: select, proxies: [DIRECT]}]\n'
          "rules: ['GEOIP,private,DIRECT,src', 'PROCESS-NAME,a.b,REJECT', "
          "'GEOIP,private,DIRECT,src', 'MATCH,Proxy']\n";
      final m = RoutingModel.fromYaml(yaml);
      expect(written(m.withoutRule(null, m.ruleRef(null, 0)).patchOnto(yaml)), [
        'PROCESS-NAME,a.b,REJECT',
        'GEOIP,private,DIRECT,src',
        'MATCH,Proxy',
      ]);
    });

    // Deletes with [change], then takes it back with [undo].
    void roundTrip(String yaml, RoutingChange change, RoutingChange undo) {
      final after = change(RoutingModel.fromYaml(yaml))!.patchOnto(yaml);
      final written = (before: yaml, after: after);
      expect(after, isNot(yaml));
      expect(undoneFile(after, written, undo), yaml);
      // Another edit in between stays, and the lines come back all the same.
      const edit = 'log-level: debug\n';
      final undone = undoneFile('$edit$after', written, undo)!;
      final doc = ProfileRulesDocument(undone);
      final was = ProfileRulesDocument(yaml);
      expect(undone, startsWith(edit));
      expect(doc.ruleLines, was.ruleLines);
      expect(doc.subRules, was.subRules);
      expect(doc.includedPackages, unorderedEquals(was.includedPackages));
    }

    test('and undoing it gives the file as it was', () {
      for (final safety in kinds) {
        final yaml = [
          '# mine',
          'tun:',
          '  include-package: [org.example, org.other, org.third] # apps',
          'proxy-groups:',
          '  - {name: Proxy, type: select, proxies: [DIRECT]} # the exit',
          '  - {name: Work, type: select, proxies: [DIRECT]}',
          'sub-rules:',
          '  # at work',
          '  work:',
          for (final l in [safety, ...others.skip(2), safety])
            "    - '$l' # and why",
          '    - MATCH,DIRECT',
          'rules:',
          '  # home',
          "  -   '$safety' # on top",
          for (final l in others) '  - "$l"',
          '',
          '  # last',
          "  - '$safety'",
          '  - MATCH,Proxy',
          '',
        ].join('\n');
        final m = RoutingModel.fromYaml(yaml);
        for (final scenario in [null, 'work']) {
          for (var i = 0; i < m.rulesIn(scenario).length; i++) {
            final ref = m.ruleRef(scenario, i);
            final spot = m.ruleSpot(scenario, i);
            roundTrip(
              yaml,
              (m) => m.withoutRule(scenario, ref),
              (m) => m.withRuleAt(scenario, spot, ref.rule),
            );
          }
        }
        for (final a in m.apps) {
          roundTrip(
            yaml,
            (m) => m.withoutAppRoute(a.packageName),
            (m) => m.withAppRoutesRestored([a]),
          );
        }
        roundTrip(
          yaml,
          (m) => m.withoutAppRoutes(),
          (now) => now.withAppRoutesRestored(m.apps),
        );
      }
    });

    test('in a scenario too, byte for byte', () {
      for (final safety in kinds) {
        final lines = [safety, ...others.skip(2), safety];
        String file(List<String> lines) => [
          'proxy-groups:',
          '  - {name: Proxy, type: select, proxies: [DIRECT]} # the exit',
          '  - {name: Work, type: select, proxies: [DIRECT]}',
          'sub-rules:',
          '  # at home',
          "  home: ['$safety']",
          '  work:',
          '    # mine',
          for (final l in lines) "    -  '$l'",
          '    - MATCH,DIRECT,no-resolve',
          "rules: ['$safety', 'MATCH,Proxy'] # all",
          '',
        ].join('\n');
        final yaml = file(lines);
        final m = RoutingModel.fromYaml(yaml);
        for (var i = 0; i < lines.length; i++) {
          expect(
            m.withoutRule('work', m.ruleRef('work', i)).patchOnto(yaml),
            file([...lines]..removeAt(i)),
            reason: '$lines without line $i',
          );
        }
      }
    });

    test('and an app keeps what is below the MATCH for its UDP', () {
      const lines = [
        'PROCESS-NAME,org.example,Work',
        'DOMAIN,example.com,REJECT',
        'PROCESS-NAME,org.other,Proxy',
        'MATCH,Proxy',
        'PROCESS-NAME,org.example,REJECT',
        'SUB-RULE,(PROCESS-NAME,org.other),work',
        'MATCH,DIRECT',
      ];
      final yaml = fileOf(lines);
      final m = RoutingModel.fromYaml(yaml);
      final below = [...lines.skip(3), 'MATCH,Proxy'];
      expect(written(m.withoutAppRoute('org.example').patchOnto(yaml)), [
        ...lines.skip(1).take(2),
        ...below,
      ]);
      expect(written(m.withoutAppRoutes().patchOnto(yaml)), [
        lines[1],
        ...below,
      ]);
      expect(written(m.withoutRule(null, m.ruleRef(null, 0)).patchOnto(yaml)), [
        lines[0],
        lines[2],
        ...below,
      ]);
      for (final a in m.apps) {
        roundTrip(
          yaml,
          (m) => m.withoutAppRoute(a.packageName),
          (m) => m.withAppRoutesRestored([a]),
        );
      }
    });
  });
}
