import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';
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
    before: m.toYaml(_profile),
    after: change(m).toYaml(_profile),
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
      () => patchProfile(
        _profile,
        before: RoutingModel.fromYaml(_profile).toYaml(_profile),
        after: saveListYaml(
          _profile,
          RoutingModel.fromYaml(
            _profile,
          ).lists.first.copyWith(behavior: 'ipcidr'),
          originalId: 'ru',
        ),
      ),
      {
        'rule-providers': {'ru'},
      },
    ),
    'a list rename (form)': (
      () {
        final ru = RoutingModel.fromYaml(_profile).lists.first;
        return patchProfile(
          _profile,
          before: RoutingModel.fromYaml(_profile).toYaml(_profile),
          after: saveListYaml(
            _profile,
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
        );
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

  test('a deleted list takes its rule lines with it, and only them', () {
    final m = RoutingModel.fromYaml(_profile);
    final out = patchProfile(
      _profile,
      before: m.toYaml(_profile),
      after: m.removeList('ads').toYaml(_profile),
      removedLists: {'ads'},
    );
    expect(out, isNot(contains('ads')));
    expect(
      out,
      contains(
        '  - DOMAIN-SUFFIX,bank.example,DIRECT\n'
        '  - RULE-SET,ru,VPN\n'
        '  - DOMAIN,spare.example,Spare\n'
        '  - MATCH,VPN\n',
      ),
    );
    expect(out, isNot(contains('PROCESS-NAME')));
  });

  test('a deleted list leaves a flow rule list valid', () {
    const flow = '''
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt}
rules: ["RULE-SET,ads,REJECT", "MATCH,DIRECT"]
''';
    final m = RoutingModel.fromYaml(flow);
    final out = patchProfile(
      flow,
      before: m.toYaml(flow),
      after: m.removeList('ads').toYaml(flow),
      removedLists: {'ads'},
    );
    expect(out, contains('rules: ["MATCH,DIRECT"]'));
  });

  test('a mixed list of own entries keeps CIDRs readable by the core', () {
    final out = patchProfile(
      _profile,
      before: RoutingModel.fromYaml(_profile).toYaml(_profile),
      after: saveListYaml(
        _profile,
        const RoutingList(
          id: 'ru',
          name: 'ru',
          kind: ListKind.paste,
          behavior: 'classical',
          payload: ['IP-CIDR,10.0.0.0/8,no-resolve', 'DOMAIN,a.example'],
        ),
        originalId: 'ru',
      ),
    );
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
      before: m.toYaml(spaced),
      after: saveGroup(
        m,
        (m.groups.first as SmartGroup).copyWith(name: 'Работа'),
        original: 'VPN',
      ).toYaml(spaced),
      renamed: {'VPN': 'Работа'},
    );
    expect(out, contains('  - DOMAIN-SUFFIX,a.example, Работа\n'));
    expect(out, contains('  - MATCH, Работа\n'));
    expect(out, isNot(contains(' VPN')));
  });

  test(
    'two neighbouring rules of a deleted list at the end of a flow list',
    () {
      const flow = '''
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt}
rules: ["MATCH,DIRECT", "RULE-SET,ads,REJECT", "RULE-SET,ads,DIRECT"]
''';
      final m = RoutingModel.fromYaml(flow);
      final out = patchProfile(
        flow,
        before: m.toYaml(flow),
        after: m.removeList('ads').toYaml(flow),
        removedLists: {'ads'},
      );
      expect(out, contains('rules: ["MATCH,DIRECT"]'));
    },
  );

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
      before: m.toYaml(empty),
      after: m
          .updateNode('A', {
            ...(m.servers.first as NodeSource).proxy,
            'port': 2,
          })
          .toYaml(empty),
    );
    expect(out, contains('rule-providers: {} # filled by the subscription\n'));
    expect(out, contains('port: 2'));
  });
}
