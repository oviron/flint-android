import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

// Every form saves through patchProfile. A profile with apps in the tunnel,
// a domain exception, MATCH,VPN and a dynamic group: what the routing model
// would rewrite on a full save (app rules above the exception, the rules
// order, flow lists) must stay byte for byte.
const _profile = '''
mode: rule
tun:
  enable: true
  include-package:
    - com.android.chrome
    - org.telegram.messenger
proxies:
  - name: Home
    type: ss
    server: h.example.com
    port: 1
    cipher: aes-128-gcm
    password: p
  - name: Work-1
    type: ss
    server: w.example.com
    port: 2
    cipher: aes-128-gcm
    password: p
  - name: Spare
    type: ss
    server: s.example.com
    port: 3
    cipher: aes-128-gcm
    password: p
proxy-providers:
  blanc:
    type: http
    url: https://sub.example.com/blanc
    path: ./providers/blanc.yaml
proxy-groups:
  - name: VPN
    type: select
    proxies:
      - Home
      - Auto
      - Spare
  - name: Auto
    type: fallback
    include-all-proxies: true
    filter: ^Work
    proxies:
      - Spare
  - name: Blanc
    type: url-test
    use:
      - blanc
rule-providers:
  ru:
    type: http
    behavior: domain
    format: text
    url: https://lists.example.com/ru.txt
    path: ./ruleset/ru.txt
  ads:
    type: http
    behavior: domain
    format: text
    url: https://lists.example.com/ads.txt
    path: ./ruleset/ads.txt
rules:
  - DOMAIN-SUFFIX,bank.example,DIRECT
  - RULE-SET,ru,VPN
  - RULE-SET,ads,REJECT
  - DOMAIN,spare.example,Spare
  - MATCH,VPN
''';

/// Top-level blocks of [yaml] by key, and the entries of each block by name
/// or key, as text.
Map<String, Map<String, String>> _blocks(String yaml) {
  final out = <String, Map<String, String>>{};
  String? top;
  String? entry;
  for (final line in yaml.split('\n')) {
    if (line.isEmpty) continue;
    if (!line.startsWith(' ')) {
      top = line.split(':').first;
      entry = '';
      out[top] = {'': line};
      continue;
    }
    final m = RegExp(
      r'^  (?:- name: (.+)|- (\S.*)|([^\s-][^:]*):)',
    ).firstMatch(line);
    if (m != null) entry = m.group(1) ?? m.group(2) ?? m.group(3);
    final blocks = out[top]!;
    blocks[entry!] = [?blocks[entry], line].join('\n');
  }
  return out;
}

String _edit(
  RoutingModel Function(RoutingModel m) change, {
  Map<String, String> renamed = const {},
}) {
  final m = RoutingModel.fromYaml(_profile);
  return patchProfile(
    _profile,
    before: m.sectionsToYaml(_profile),
    after: change(m).sectionsToYaml(_profile),
    renamed: renamed,
  );
}

void main() {
  final cases = <String, (String Function(), Map<String, Set<String>>)>{
    'a node edit (form)': (
      () => _edit(
        (m) => m.updateNode('Spare', {
          ...(m.servers[2] as NodeSource).proxy,
          'port': 33,
        }),
      ),
      {
        'proxies': {'Spare'},
      },
    ),
    'a node rename (form)': (
      () => _edit(
        (m) => m.updateNode('Spare', {
          ...(m.servers[2] as NodeSource).proxy,
          'name': 'Reserve',
        }),
        renamed: {'Spare': 'Reserve'},
      ),
      {
        'proxies': {'Spare', 'Reserve'},
        'proxy-groups': {'VPN', 'Auto'},
        'rules': {'DOMAIN,spare.example,Spare', 'DOMAIN,spare.example,Reserve'},
      },
    ),
    'a node added (import, manual)': (
      () => _edit(
        (m) => addNodes(m, [
          {'name': 'New', 'type': 'ss', 'server': 'n.example.com', 'port': 4},
        ]),
      ),
      {
        'proxies': {'New'},
      },
    ),
    'a group interval (form)': (
      () => _edit(
        (m) => saveGroup(
          m,
          (m.groups[1] as SmartGroup).copyWith(interval: 300),
          original: 'Auto',
        ),
      ),
      {
        'proxy-groups': {'Auto'},
      },
    ),
    'the last picked node of a dynamic group removed (form)': (
      () => _edit(
        (m) => saveGroup(
          m,
          (m.groups[1] as SmartGroup).copyWith(members: const []),
          original: 'Auto',
        ),
      ),
      {
        'proxy-groups': {'Auto'},
      },
    ),
    'a subscription URL (nodes)': (
      () => _edit(
        (m) => m.updateSubscription('blanc', url: 'https://sub.example.com/v2'),
      ),
      {
        'proxy-providers': {'blanc'},
      },
    ),
    'a list type (form)': (
      () => patchModel(
        _profile,
        (m) => saveList(
          m,
          m.lists.first.copyWith(behavior: 'ipcidr'),
          originalId: 'ru',
        ),
      )!,
      {
        'rule-providers': {'ru'},
      },
    ),
    'a list rename (form)': (
      () {
        final ru = RoutingModel.fromYaml(_profile).lists.first;
        return patchModel(
          _profile,
          (m) => saveList(
            m,
            RoutingList(
              id: 'blocked',
              name: 'blocked',
              kind: ru.kind,
              url: ru.url,
              behavior: ru.behavior,
              format: ru.format,
            ),
            originalId: 'ru',
          ),
          renamedLists: {'ru': 'blocked'},
        )!;
      },
      {
        'rule-providers': {'ru', 'blocked'},
        'rules': {'RULE-SET,ru,VPN', 'RULE-SET,blocked,VPN'},
      },
    ),
  };

  for (final MapEntry(key: name, value: (run, touched)) in cases.entries) {
    test('$name changes only its object', () {
      final before = _blocks(_profile);
      final after = _blocks(run());
      for (final section in {...before.keys, ...after.keys}) {
        final allowed = touched[section] ?? const {};
        final was = before[section] ?? const {};
        final now = after[section] ?? const {};
        for (final entry in {...was.keys, ...now.keys}) {
          if (allowed.contains(entry)) continue;
          expect(now[entry], was[entry], reason: '$section › $entry');
        }
      }
    });
  }

  test('removing the last picked node keeps the dynamic source', () {
    final out = _edit(
      (m) => saveGroup(
        m,
        (m.groups[1] as SmartGroup).copyWith(members: const []),
        original: 'Auto',
      ),
    );
    final auto = RoutingModel.fromYaml(out).groups[1] as SmartGroup;
    expect(auto.members, isEmpty);
    expect(auto.filter, '^Work');
    expect(auto.extra['include-all-proxies'], isTrue);
    expect(_blocks(out)['proxy-groups']!['Auto'], isNot(contains('Spare')));
  });

  test('a mixed list of own entries keeps CIDRs readable by the core', () {
    final out = patchModel(
      _profile,
      (m) => saveList(
        m,
        const RoutingList(
          id: 'ru',
          name: 'ru',
          kind: ListKind.paste,
          behavior: 'classical',
          payload: ['IP-CIDR,10.0.0.0/8,no-resolve', 'DOMAIN,a.example'],
        ),
        originalId: 'ru',
      ),
    )!;
    expect(out, isNot(contains(r'\/')));
    expect(out, contains('IP-CIDR,10.0.0.0/8,no-resolve'));
    final payload =
        ProfileRulesDocument(out).ruleProviders['ru']!.raw['payload'] as List;
    expect(payload.first, 'IP-CIDR,10.0.0.0/8,no-resolve');
    // As a rule: the entry with a target before its option.
    final rule = RoutingRule.parse(
      '${payload.first}'.replaceFirst(',no-resolve', ',DIRECT,no-resolve'),
    );
    expect(rule, isA<TypedRule>());
    expect((rule as TypedRule).value, '10.0.0.0/8');
  });

  test('a renamed group follows into rules written with spaces', () {
    const spaced = '''
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1}
proxy-groups:
  - {name: VPN, type: select, proxies: [A]}
  - {name: Other, type: select, proxies: [A]}
rules:
  - DOMAIN-SUFFIX,a.example, VPN
  - MATCH, VPN
''';
    final m = RoutingModel.fromYaml(spaced);
    final out = patchProfile(
      spaced,
      before: m.sectionsToYaml(spaced),
      after: saveGroup(
        m,
        (m.groups.first as SmartGroup).copyWith(name: 'Работа'),
        original: 'VPN',
      ).sectionsToYaml(spaced),
      renamed: {'VPN': 'Работа'},
    );
    expect(out, contains('  - DOMAIN-SUFFIX,a.example, Работа\n'));
    expect(out, contains('  - MATCH, Работа\n'));
    expect(out, isNot(contains(' VPN')));
  });

  test('an empty section with a comment stays when a node changes', () {
    const empty = '''
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1}
proxy-groups:
  - {name: VPN, type: select, proxies: [A]}
rule-providers: {} # filled by the subscription
rules:
  - MATCH,VPN
''';
    final m = RoutingModel.fromYaml(empty);
    final out = patchProfile(
      empty,
      before: m.sectionsToYaml(empty),
      after: m
          .updateNode('A', {
            ...(m.servers.first as NodeSource).proxy,
            'port': 2,
          })
          .sectionsToYaml(empty),
    );
    expect(out, contains('rule-providers: {} # filled by the subscription\n'));
    expect(out, contains('port: 2'));
  });

  group('a file that does not read as a map', () {
    final m = RoutingModel.fromYaml(_profile);
    final after = m.removeServer(m.servers.first.name).sectionsToYaml(_profile);
    final before = m.sectionsToYaml(_profile);

    for (final broken in ['proxies: [', '- a list\n- not a map\n']) {
      test('is refused, not replaced: $broken', () {
        expect(
          () => patchProfile(broken, before: before, after: after),
          throwsA(
            isA<YamlSectionException>().having(
              (e) => e.section,
              'section',
              'proxies',
            ),
          ),
        );
      });
    }

    test('an empty file takes what the model writes', () {
      expect(patchProfile('', before: before, after: after), after);
    });
  });

  group('a rename with another change in one edit', () {
    const file = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
  - {name: Video, type: select, proxies: [DIRECT]}
rule-providers:
  ads:
    type: http
    behavior: domain
    url: https://lists.example.com/ads
rules:
  - DOMAIN,video.example,Video # films
  - PROCESS-NAME,org.example.tv,Video
  - RULE-SET,ads,REJECT
  - MATCH,VPN
''';
    const rule = MatchRule(
      action: RuleAction.DOMAIN,
      value: 'block.example',
      dest: toBlock,
    );

    RoutingModel withRule(RoutingModel m) =>
        m.copyWith(globalRules: [rule, ...m.globalRules]);

    RoutingModel films(RoutingModel m) => saveGroup(
      m,
      (m.groups.last as SmartGroup).copyWith(name: 'Films'),
      original: 'Video',
    );

    RoutingModel adverts(RoutingModel m) {
      final ads = m.lists.single;
      return saveList(
        m,
        RoutingList(
          id: 'adverts',
          name: 'adverts',
          kind: ads.kind,
          url: ads.url,
          behavior: ads.behavior,
        ),
        originalId: 'ads',
      );
    }

    test('writes a rename alone in the lines that name it', () {
      final out = patchModel(file, films, renamed: {'Video': 'Films'})!;
      expect(
        ProfileRulesDocument(out).ruleLines,
        ProfileRulesDocument(file.replaceAll('Video', 'Films')).ruleLines,
      );
      expect(out, contains('  - DOMAIN,video.example,Films # films\n'));
      expect(out, isNot(contains('Video')));
    });

    test('keeps the rule change of a group rename', () {
      final out = patchModel(
        file,
        (m) => withRule(films(m)),
        renamed: {'Video': 'Films'},
      )!;
      expect(out, contains('  - DOMAIN,video.example,Films # films\n'));
      expect(out, contains('  - PROCESS-NAME,org.example.tv,Films\n'));
      expect(out, contains('DOMAIN,block.example,REJECT'));
    });

    test('keeps the rule change of a list rename', () {
      final out = patchModel(
        file,
        (m) => withRule(adverts(m)),
        renamedLists: {'ads': 'adverts'},
      )!;
      expect(out, contains('  - RULE-SET,adverts,REJECT\n'));
      expect(out, contains('rule-providers:\n  adverts:\n    type: http\n'));
      expect(out, contains('DOMAIN,block.example,REJECT'));
    });
  });

  group('a renamed list', () {
    const file = '''
rule-providers:
  # mine
  ads:
    type: http # from the list site
    behavior: domain
    url: https://lists.example.com/ads
  video:
    type: http
    behavior: domain
    url: https://lists.example.com/video
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
rules:
  - RULE-SET,ads,REJECT
  - RULE-SET,video,VPN
  - MATCH,VPN
''';

    String rename(String file, String from, String to) => patchModel(file, (m) {
      final list = m.lists.firstWhere((l) => l.id == from);
      return saveList(
        m,
        RoutingList(
          id: to,
          name: to,
          kind: list.kind,
          url: list.url,
          behavior: list.behavior,
        ),
        originalId: from,
      );
    }, renamedLists: {from: to})!;

    test('changes its key and the lines naming it, nothing else', () {
      expect(
        rename(file, 'ads', 'adverts'),
        file
            .replaceFirst('  ads:\n', '  adverts:\n')
            .replaceFirst('RULE-SET,ads,', 'RULE-SET,adverts,'),
      );
    });

    test('in a flow map keeps the others as written', () {
      const flow = '''
rule-providers: {ads: {type: http, behavior: domain, url: https://lists.example.com/ads}, video: {type: http, behavior: domain, url: https://lists.example.com/video}}
rules:
  - RULE-SET,ads,REJECT
  - MATCH,DIRECT
''';
      expect(
        rename(flow, 'ads', 'adverts'),
        flow
            .replaceFirst('{ads:', '{adverts:')
            .replaceFirst('RULE-SET,ads,', 'RULE-SET,adverts,'),
      );
    });

    test('to a name YAML must quote is quoted', () {
      final out = rename(file, 'video', 'video: hd');
      expect(out, contains('  "video: hd":\n    type: http\n'));
      expect(out, contains('  ads:\n    type: http # from the list site\n'));
    });
  });
}
