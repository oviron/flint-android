import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/rule_place.dart';
import 'package:flutter_test/flutter_test.dart';

const _profile = '''
mode: rule
proxies:
  - {name: a, type: ss, server: a.example, port: 443, cipher: aes-128-gcm, password: p}
  - {name: b, type: ss, server: b.example, port: 443, cipher: aes-128-gcm, password: p, dialer-proxy: chain}
  - {name: c, type: ss, server: c.example, port: 443, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [auto, a]}
  - {name: auto, type: url-test, proxies: [a, c], url: http://example.com/204, interval: 90}
  - {name: chain, type: select, proxies: [c]}
  - {name: video, type: fallback, proxies: [a, c]}
  - {name: spare, type: select, proxies: [a]}
rule-providers:
  ru:
    type: http
    behavior: domain
    format: text
    url: https://lists.example/ru.txt
    path: ./ruleset/ru.txt
rules:
  - DOMAIN-SUFFIX,example.org,DIRECT
  - RULE-SET,ru,VPN
  - DOMAIN-SUFFIX,video.example,video
  - SUB-RULE,(NETWORK,udp),games
  - MATCH,VPN
sub-rules:
  games:
    - DST-PORT,3074,spare
    - RULE-SET,ru,DIRECT
    - MATCH,VPN
''';

void main() {
  final model = RoutingModel.fromYaml(_profile);

  group('blockingUse', () {
    test('names the rule that targets a group by its number in the file', () {
      expect(blockingUse(model, _profile, 'video'), isA<RuleUse>());
      expect((blockingUse(model, _profile, 'video')! as RuleUse).number, 3);
    });

    test('names the scenario whose rule targets the group', () {
      final use = blockingUse(model, _profile, 'spare');
      expect(use, isA<ScenarioUse>());
      expect((use! as ScenarioUse).scenario, 'games');
    });

    test('names the node that dials through the group', () {
      final use = blockingUse(model, _profile, 'chain');
      expect(use, isA<ChainUse>());
      expect((use! as ChainUse).node, 'b');
    });

    test('lets a group nothing points to go', () {
      expect(blockingUse(model, _profile, 'auto'), isNull);
    });

    test('a MATCH to a group is «Everything else»', () {
      const yaml = '''
proxies:
  - {name: a, type: ss, server: a.example, port: 443}
proxy-groups:
  - {name: VPN, type: select, proxies: [a]}
  - {name: last, type: select, proxies: [a]}
rules:
  - MATCH,last
''';
      final m = RoutingModel.fromYaml(yaml);
      expect(blockingUse(m, yaml, 'last'), isA<FallbackUse>());
    });
  });

  test('imported nodes get unique names next to servers and groups', () {
    final next = addNodes(model, [
      {'name': 'a', 'type': 'ss'},
      {'name': 'auto', 'type': 'ss'},
      {'name': '', 'type': 'ss'},
    ]);
    final names = next.servers.map((s) => s.name).toList();
    expect(names, ['a', 'b', 'c', 'a-2', 'auto-2', 'node']);
    final added = next.servers.whereType<NodeSource>().last.proxy;
    expect(added['name'], 'node');
  });

  test('a duplicate sits right after its node with a free name', () {
    final result = duplicateNodeYaml(_profile, 'a')!;
    expect(result.name, 'a-2');
    final m = RoutingModel.fromYaml(result.yaml);
    expect(m.servers.map((s) => s.name), ['a', 'a-2', 'b', 'c']);
    final copy = m.servers[1] as NodeSource;
    expect(copy.proxy['server'], 'a.example');
    expect(copy.proxy['name'], 'a-2');
  });

  test('a subscription gets a provider and an auto group with free names', () {
    final added = addSubscription(
      model.copyWith(
        servers: [
          ...model.servers,
          const ServerSource.subscription(name: 'sub', url: 'https://x'),
        ],
      ),
      name: 'sub',
      url: 'https://sub.example/list',
      marker: const {'groups': 'flat'},
    );
    expect(added.name, 'sub-2');
    final group = added.model.groups.last as SmartGroup;
    expect(group.name, 'sub-2-auto');
    expect(group.use, ['sub-2']);
    expect(group.behavior, GroupBehavior.autoFastest);
  });

  test('saving a renamed group renames its references', () {
    final auto = model.groups[1] as SmartGroup;
    final next = saveGroup(
      model,
      auto.copyWith(name: 'fast', behavior: GroupBehavior.failover),
      original: 'auto',
    );
    expect(next.groups.map((g) => g.name), contains('fast'));
    expect((next.groups.first as SmartGroup).members, ['fast', 'a']);
    expect((next.groups[1] as SmartGroup).behavior, GroupBehavior.failover);
  });

  test('a new group is appended', () {
    final next = saveGroup(
      model,
      const SmartGroup(
        name: 'new',
        behavior: GroupBehavior.manual,
        members: ['a'],
      ),
    );
    expect(next.groups.last.name, 'new');
  });

  test('a duplicated group keeps its settings under a free name', () {
    final result = duplicateGroup(model, 'auto')!;
    expect(result.name, 'auto-2');
    final copy = result.model.groups[2] as SmartGroup;
    expect(copy.members, ['a', 'c']);
    expect(copy.interval, 90);
  });

  group('lists', () {
    test('renaming a list renames the rules that use it', () {
      final ru = model.lists.single;
      final next = saveList(
        model,
        RoutingList(
          id: 'ru-blocked',
          name: 'ru-blocked',
          kind: ListKind.url,
          url: ru.url,
          behavior: 'ipcidr',
          format: ru.format,
        ),
        originalId: 'ru',
      );
      expect(next.lists.single.id, 'ru-blocked');
      expect(next.lists.single.behavior, 'ipcidr');
      final yaml = next.patchOnto(_profile);
      expect(yaml, contains('RULE-SET,ru-blocked,'));
      expect(yaml, isNot(contains('RULE-SET,ru,')));
      expect(listUses(RoutingModel.fromYaml(yaml), 'ru-blocked'), hasLength(2));
    });

    test('a list is used in the rules and in a scenario', () {
      final uses = listUses(model, 'ru');
      expect(uses, hasLength(2));
      expect(uses.first.scenario, isNull);
      expect(uses.first.dest, isA<ToVpn>());
      expect(uses.last.scenario, 'games');
      expect(uses.last.dest, isA<ToBypass>());
    });

    test('a new list is appended', () {
      final next = saveList(
        model,
        const RoutingList(
          id: 'mine',
          name: 'mine',
          kind: ListKind.paste,
          behavior: 'domain',
          payload: ['example.com'],
        ),
      );
      expect(next.lists.map((l) => l.id), ['ru', 'mine']);
      expect(next.patchOnto(_profile), contains('type: inline'));
    });

    test('the format follows the link', () {
      expect(listFormatFromUrl('https://x/a.mrs'), 'mrs');
      expect(listFormatFromUrl('https://x/a.TXT'), 'text');
      expect(listFormatFromUrl('https://x/a.yaml'), 'yaml');
      expect(listFormatFromUrl('https://x/a.list'), 'text');
      expect(listFormatFromUrl('https://x/a.txt?token=t#top'), 'text');
      expect(listFormatFromUrl('https://x/get?file=a.txt'), 'yaml');
      const text = RoutingList(
        id: 'l',
        name: 'l',
        kind: ListKind.url,
        url: 'https://x/a',
        format: 'text',
      );
      String? changed(String url) => listFormatFromUrl(url, previous: text);
      expect(changed('https://x/a?token=t'), 'text');
      expect(changed('https://y/b'), 'text');
      expect(changed('https://x/a.yml'), 'yaml');
    });

    test('a list id keeps letters of any script', () {
      expect(keyFromName(' Мои сайты '), 'мои-сайты');
      expect(keyFromName('ru-blocked.v2'), 'ru-blocked.v2');
      expect(keyFromName('!!!'), 'list');
    });
  });

  group('list files', () {
    const withHeaders = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
rule-providers:
  ru:
    type: http
    behavior: domain
    format: text
    url: https://lists.example/ru.txt
    path: ./ruleset/ru.txt
    interval: 3600
    header: {Authorization: [Bearer fake]}
rules:
  - RULE-SET,ru,VPN
  - AND,((RULE-SET,ru),(NETWORK,udp)),REJECT
  - MATCH,VPN
''';

    test('a renamed list keeps its provider settings', () {
      final ru = RoutingModel.fromYaml(withHeaders).lists.single;
      final yaml = patchModel(
        withHeaders,
        (m) => saveList(
          m,
          RoutingList(
            id: 'blocked',
            name: 'blocked',
            kind: ListKind.url,
            url: ru.url,
            behavior: 'domain',
            format: ru.format,
          ),
          originalId: 'ru',
        ),
        renamedLists: const {'ru': 'blocked'},
      )!;
      expect(yaml, contains('blocked:'));
      expect(yaml, contains('interval: 3600'));
      expect(yaml, contains('Bearer fake'));
      expect(yaml, contains('path: ./ruleset/ru.txt'));
      expect(yaml, isNot(contains('RULE-SET,ru,')));
      expect(yaml, contains('(RULE-SET,blocked)'));
    });

    test('a list used in a composite rule is counted as used', () {
      final uses = listUses(RoutingModel.fromYaml(withHeaders), 'ru');
      expect(uses, hasLength(2));
      expect(uses.last.dest, isA<ToBlock>());
    });

    test('a rule the model keeps verbatim blocks a rename', () {
      const nested = '''
rule-providers:
  ru: {type: http, behavior: domain, url: https://lists.example/ru.txt}
rules:
  - SUB-RULE,(OR,((RULE-SET,ru),(NOT,((NETWORK,udp))))),games
  - MATCH,DIRECT
sub-rules:
  games:
    - MATCH,DIRECT
''';
      expect(listRenameBlocker(nested, 'ru'), isA<RuleUse>());
      expect(listRenameBlocker(withHeaders, 'ru'), isNull);
    });

    test('switching a list between link and entries drops the other keys', () {
      final ru = RoutingModel.fromYaml(withHeaders).lists.single;
      final inline = patchModel(
        withHeaders,
        (m) => saveList(
          m,
          const RoutingList(
            id: 'ru',
            name: 'ru',
            kind: ListKind.paste,
            behavior: 'domain',
            payload: ['a.example'],
          ),
          originalId: 'ru',
        ),
      )!;
      expect(inline, contains('type: inline'));
      expect(inline, isNot(contains('path:')));
      expect(inline, isNot(contains('interval:')));
      expect(inline, isNot(contains('format:')));
      final link = patchModel(
        inline,
        (m) => saveList(
          m,
          RoutingList(
            id: 'ru',
            name: 'ru',
            kind: ListKind.url,
            url: ru.url,
            behavior: 'domain',
            format: 'text',
          ),
          originalId: 'ru',
        ),
      )!;
      expect(link, contains('type: http'));
      expect(link, isNot(contains('payload')));
    });
  });

  test('a group switched to a subscription keeps no picked nodes', () {
    final auto = model.groups[1] as SmartGroup;
    final toSub = saveGroup(
      model,
      auto.copyWith(members: const [], use: ['blanc']),
      original: 'auto',
    ).patchOnto(_profile);
    final read = RoutingModel.fromYaml(toSub).groups[1] as SmartGroup;
    expect(read.members, isEmpty);
    expect(read.use, ['blanc']);
    expect(
      ProfileRulesDocument(toSub).proxyGroups[1].raw,
      isNot(contains('proxies')),
    );

    final back = saveGroup(
      RoutingModel.fromYaml(toSub),
      read.copyWith(members: const ['a'], use: const []),
      original: 'auto',
    ).patchOnto(toSub);
    final again = RoutingModel.fromYaml(back).groups[1] as SmartGroup;
    expect(again.members, ['a']);
    expect(again.use, isEmpty);
  });

  test('the exit group is not deleted while rules send traffic to it', () {
    // RULE-SET,ru,VPN is read as «via VPN», yet it names the group.
    expect(model.exitGroup, 'VPN');
    final use = blockingUse(model, _profile, 'VPN');
    expect(use, isA<RuleUse>());
    expect((use! as RuleUse).number, 2);
  });

  test('a group or list read when a form opened is compared with the file', () {
    final group = groupEntry(_profile, 'auto');
    expect(sameEntry(group, groupEntry(_profile, 'auto')), isTrue);
    final updated = _profile.replaceFirst(
      'proxies: [a, c], url',
      'proxies: [c], url',
    );
    expect(sameEntry(group, groupEntry(updated, 'auto')), isFalse);
    final list = listEntry(_profile, 'ru');
    expect(
      sameEntry(
        list,
        listEntry(_profile.replaceFirst('ru.txt\n', 'ru2.txt\n'), 'ru'),
      ),
      isFalse,
    );
  });

  test('a profile with a hidden auto group first keeps VPN as its exit', () {
    const yaml = '''
proxies:
  - {name: A, type: ss, server: a.example, port: 1}
proxy-groups:
  - {name: Auto, type: url-test, hidden: true, proxies: [A]}
  - {name: VPN, type: select, proxies: [Auto, A]}
  - {name: Other, type: select, proxies: [A]}
rules:
  - PROCESS-NAME,com.android.chrome,VPN
  - MATCH,VPN
''';
    final m = RoutingModel.fromYaml(yaml);
    expect(m.exitGroup, 'VPN');
    final out = duplicateNodeYaml(yaml, 'A')!.yaml;
    expect(out, contains('PROCESS-NAME,com.android.chrome,VPN'));
    expect(out, contains('MATCH,VPN'));
    // Hiding the exit does not move it while MATCH points to it.
    final hidden = saveGroup(
      m,
      (m.groups[1] as SmartGroup).copyWith(hidden: true),
      original: 'VPN',
    );
    expect(RoutingModel.fromYaml(hidden.patchOnto(yaml)).exitGroup, 'VPN');
  });

  test('deleting a node leaves a group that takes all proxies by filter', () {
    const yaml = '''
proxies:
  - {name: Home, type: ss, server: h.example, port: 1}
  - {name: Spare, type: ss, server: s.example, port: 1}
  - {name: Work-1, type: ss, server: w.example, port: 1}
proxy-groups:
  - {name: VPN, type: select, proxies: [Home, Auto]}
  - {name: Auto, type: url-test, include-all-proxies: true, filter: '^Work'}
rules:
  - MATCH,VPN
''';
    final m = RoutingModel.fromYaml(yaml);
    final next = m.removeServer('Spare');
    expect(next.groups.map((g) => g.name), ['VPN', 'Auto']);
    expect((next.groups.first as SmartGroup).members, ['Home', 'Auto']);
    expect(cascadeBlockingUse(m, next, yaml, 'Spare'), isNull);
    final out = next.patchOnto(yaml);
    expect(out, contains('include-all-proxies: true'));
    final read = RoutingModel.fromYaml(out);
    expect((read.groups.first as SmartGroup).members, ['Home', 'Auto']);
    expect(read.groups.map((g) => g.name), ['VPN', 'Auto']);
  });

  test('a rule is numbered as the rules list shows it, app routes aside', () {
    const yaml = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
  - {name: Work, type: select, proxies: [DIRECT]}
tun: {include-package: [org.web]}
rules:
  - PROCESS-NAME,org.web,VPN
  - DOMAIN,a.example,Work
  - MATCH,VPN
''';
    final use = blockingUse(RoutingModel.fromYaml(yaml), yaml, 'Work');
    expect(use, isA<RuleUse>());
    expect((use! as RuleUse).number, 2);
    expect((use as RuleUse).shown, 1);
  });

  test('a rule for a pattern of apps counts among the rules shown', () {
    // The editor keeps only routes by package name on «Приложения».
    const yaml = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
  - {name: Work, type: select, proxies: [DIRECT]}
rules:
  - PROCESS-NAME-REGEX,^org[.]web,VPN
  - DOMAIN,a.example,Work
  - MATCH,VPN
''';
    final use = blockingUse(RoutingModel.fromYaml(yaml), yaml, 'Work');
    expect((use! as RuleUse).shown, 2);
    expect(rulePlaceOf(yaml, 1), const ChainPlace(0));
  });
}
