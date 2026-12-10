import 'package:collection/collection.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';
import 'package:flint/services/routing_undo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'routing_edit_yaml_expected.dart';

// Made-up profile with what a person's file has around the routing: comments,
// a list, a scenario, the tunnel's apps, a safety rule, a rule for one
// address, app routes, a rule to another group and a spare MATCH for UDP.
const _profile = '''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package: [org.example.chat, org.example.mail]
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''';

// The file a routing page edit leaves: [change] made to the routing of [yaml]
// and written into it the way the editor writes.
String _edited(String yaml, RoutingModel? Function(RoutingModel m) change) =>
    patchModel(yaml, change)!;

final _model = RoutingModel.fromYaml(_profile);

Object? _read(String yaml) => yamlToDart(loadYaml(yaml));

// The top-level sections of [yaml] as they are written, by key.
Map<String, String> _sectionTexts(String yaml) {
  final out = <String, String>{};
  String? key;
  for (final line in yaml.split('\n')) {
    final at = RegExp(r'^([A-Za-z][\w-]*):').firstMatch(line);
    if (at != null) key = at[1];
    if (key != null) out[key] = '${out[key] ?? ''}$line\n';
  }
  return out;
}

// What of [_profile] each edit is about: the rule and scenario lines, and the
// tunnel apps, that hold one of these; it may move, change or drop them.
const _about = <String, List<String>>{
  'add a rule': [],
  'add a rule at the top': [],
  'add a rule for a list': [],
  'add a rule to a scenario': [],
  'add a preset': [],
  'move a rule down': ['video.example.com'],
  'move a rule up': ['GEOIP,RU'],
  'delete a rule': ['news.example.org'],
  'delete the safety rule': ['192.168.0.0/16'],
  'delete a rule of a scenario': ['bank.example'],
  'route a rule elsewhere': ['news.example.org'],
  'route a rule to a group': ['GEOIP,RU'],
  'route an app': ['org.example.chat'],
  'route a new app': [],
  'send an app to a scenario': ['org.example.chat'],
  'clear an app route': ['org.example.chat'],
  'reset the app routes': ['org.example.chat', 'org.example.mail'],
  'everything else blocked': ['  - MATCH,VPN'],
  'everything else direct': ['  - MATCH,VPN'],
  'new scenario': [],
  'rename a scenario': ['browser'],
  'scenario default direct': ['    - MATCH,VPN'],
  'scenario default to the main rules': ['    - MATCH,VPN'],
  'tunnel mode: all apps but some': ['tun:org.example'],
  'tunnel mode: all apps': ['tun:org.example'],
};

// Every rule and scenario line of [source] that holds none of [about] is in
// [out] as it was written, in the same order; so is every tunnel app.
void _expectOnlyItsLines(String source, String out, List<String> about) {
  bool aboutIt(String line) => about.any(line.contains);
  for (final key in ['rules', 'sub-rules']) {
    List<String> items(String yaml) => [
      for (final line in (_sectionTexts(yaml)[key] ?? '').split('\n'))
        if (RegExp(r'^\s+- ').hasMatch(line) || line.contains(': [')) line,
    ];
    final now = items(out);
    var at = -1;
    for (final line in items(source)) {
      if (aboutIt(line)) continue;
      final found = now.indexOf(line, at + 1);
      expect(found, greaterThan(at), reason: '$key: $line');
      at = found;
    }
  }
  for (final key in ['include-package', 'exclude-package']) {
    List<String> apps(String yaml) => [
      for (final p
          in ((loadYaml(yaml) as YamlMap)['tun'] as Map?)?[key] ?? const [])
        '$p',
    ];
    final now = apps(out);
    var at = -1;
    for (final p in apps(source)) {
      if (aboutIt('tun:$p')) continue;
      final found = now.indexOf(p, at + 1);
      expect(found, greaterThan(at), reason: '$key: $p');
      at = found;
    }
  }
}

// [out] reads as the [expected] file named [name], rule order included (the
// text of what the edit wrote is the YAML writer's), and keeps every section
// of [source] the edit left alone as it was written.
void _expectWritten(String source, String out, String name) {
  expect(_read(out), _read(expected[name]!), reason: name);
  _expectUntouchedKept(source, out);
}

// [out] keeps, byte for byte, every section of [source] the edit left
// meaning the same.
void _expectUntouchedKept(String source, String out) {
  final was = loadYaml(source) as YamlMap;
  final now = loadYaml(out) as YamlMap;
  final before = _sectionTexts(source);
  final after = _sectionTexts(out);
  for (final key in before.keys) {
    if (!now.containsKey(key) ||
        !const DeepCollectionEquality().equals(
          yamlToDart(was[key]),
          yamlToDart(now[key]),
        )) {
      continue;
    }
    expect(after[key], before[key], reason: '$key was not changed');
  }
}

// Each edit the routing pages make, as they make it.
final Map<String, RoutingModel? Function(RoutingModel m)> _edits = {
  'add a rule': (m) =>
      m.withNewRule(RuleAction.DOMAIN_SUFFIX, 'shop.example.net', toBlock),
  'add a rule at the top': (m) =>
      m.withNewRule(RuleAction.DOMAIN_KEYWORD, 'tracker', toBlock, at: 0),
  'add a rule for a list': (m) =>
      m.withNewRule(RuleAction.RULE_SET, 'ads', toBlock),
  'add a rule to a scenario': (m) => m.withRuleAdded(
    'browser',
    const MatchRule(
      action: RuleAction.DOMAIN,
      value: 'pay.example',
      dest: toBypass,
    ),
  ),
  'add a preset': (m) => m.withPreset(RulePreset.lanDirect).model,
  'move a rule down': (m) => m.ruleDrag(null, 2, 4)!.change(m),
  'move a rule up': (m) => m.ruleDrag(null, 4, 2)!.change(m),
  'delete a rule': (m) => m.withoutRule(null, m.ruleRef(null, 3)),
  'delete the safety rule': (m) => m.withoutRule(null, m.ruleRef(null, 0)),
  'delete a rule of a scenario': (m) =>
      m.withoutRule('browser', m.ruleRef('browser', 1)),
  'route a rule elsewhere': (m) =>
      m.withRuleDestination(null, m.ruleRef(null, 3), toBlock),
  'route a rule to a group': (m) =>
      m.withRuleDestination(null, m.ruleRef(null, 4), const ToGroup('Work')),
  'route an app': (m) => m.withAppRoute('org.example.chat', toBlock),
  'route a new app': (m) => m.withAppRoute('org.example.maps', toVpn),
  'send an app to a scenario': (m) =>
      m.withAppRoute('org.example.chat', const ToScenario('browser')),
  'clear an app route': (m) => m.withoutAppRoute('org.example.chat'),
  'reset the app routes': (m) => m.withoutAppRoutes(),
  'everything else blocked': (m) => m.withFallback(toBlock),
  'everything else direct': (m) => m.withFallback(toBypass),
  'new scenario': (m) => m.withNewScenario('Games').model,
  'rename a scenario': (m) =>
      m.withScenarioRenamed('browser', 'Web pages').model,
  'scenario default direct': (m) => m.withScenarioDefault('browser', toBypass),
  'scenario default to the main rules': (m) =>
      m.withScenarioDefault('browser', null),
  'tunnel mode: all apps but some': (m) => switchTunnelMode(
    current: m,
    stashInclude: const [],
    stashExclude: const ['org.example.bank'],
    newMode: TunnelMode.blacklist,
  ).model,
  'tunnel mode: all apps': (m) => switchTunnelMode(
    current: m,
    stashInclude: const [],
    stashExclude: const [],
    newMode: TunnelMode.all,
  ).model,
};

void main() {
  for (final MapEntry(key: name, value: change) in _edits.entries) {
    test(name, () {
      _expectWritten(_profile, _edited(_profile, change), name);
    });
  }

  group('an edit keeps every line it is not about, in its order:', () {
    for (final MapEntry(key: name, value: change) in _edits.entries) {
      test(name, () {
        _expectOnlyItsLines(_profile, _edited(_profile, change), _about[name]!);
      });
    }
  });

  test('a mode switch keeps an app\'s route to another group', () {
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
  - {name: B, type: select, proxies: [DIRECT]}
tun: {include-package: [org.example.x, org.example.only]}
rules:
  - PROCESS-NAME,org.example.x,B # mine
  - DOMAIN-SUFFIX,ads.example,REJECT
  - MATCH,A
''';
    for (final mode in [TunnelMode.all, TunnelMode.blacklist]) {
      final out = _edited(
        file,
        (m) => switchTunnelMode(
          current: m,
          stashInclude: const [],
          stashExclude: const [],
          newMode: mode,
        ).model,
      );
      expect(ProfileRulesDocument(out).ruleLines, [
        'PROCESS-NAME,org.example.x,B',
        'PROCESS-NAME,org.example.only,A',
        'DOMAIN-SUFFIX,ads.example,REJECT',
        'MATCH,A',
      ], reason: '$mode');
      expect(out, contains('  - PROCESS-NAME,org.example.x,B # mine\n'));
    }
  });

  test('deleting a scenario takes out its block and nothing else', () {
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  browser: [MATCH,A]
  idle:
    - MATCH,DIRECT
tun: {include-package: [org.example.a]}
rules:
  - DOMAIN-SUFFIX,ads.example,REJECT
  - PROCESS-NAME,org.example.a,A
  - PROCESS-NAME,org.example.b,A
  - SUB-RULE,(NETWORK,udp),browser
  - MATCH,A
''';
    expect(
      _edited(file, (m) => m.withoutScenario('idle')),
      file.replaceFirst('  idle:\n    - MATCH,DIRECT\n', ''),
    );
  });

  group('the selected apps', () {
    // app.b has a route but is not among the selected apps.
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
  - {name: B, type: select, proxies: [DIRECT]}
tun: {include-package: [org.example.a]} # mine
rules:
  - PROCESS-NAME,org.example.a,A
  - PROCESS-NAME,org.example.b,A
  - MATCH,A
''';

    test('stay as they are when an app is routed elsewhere', () {
      final out = _edited(
        file,
        (m) => m.withAppRoute('org.example.a', const ToGroup('B')),
      );
      expect(out, contains('tun: {include-package: [org.example.a]} # mine\n'));
      expect(out, contains('PROCESS-NAME,org.example.a,B'));
    });

    test('lose only the excluded ones when both lists come to one', () {
      final both = file.replaceFirst(
        'tun: {include-package: [org.example.a]} # mine',
        'tun:\n'
            '  include-package: [org.example.a, org.example.bank]\n'
            '  exclude-package: [org.example.bank]',
      );
      final out = _edited(both, (m) => m.withBothListsNormalized());
      final doc = ProfileRulesDocument(out);
      expect(doc.includedPackages, ['org.example.a']);
      expect(doc.excludedPackages, isEmpty);
    });
  });

  test('both lists that leave no app come to only Flint, not every app', () {
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
tun:
  include-package: [org.example.a]
  exclude-package: [org.example.a]
rules:
  - PROCESS-NAME,org.example.b,A
  - MATCH,A
''';
    final out = _edited(file, (m) => m.withBothListsNormalized());
    final doc = ProfileRulesDocument(out);
    expect(doc.includedPackages, [routingOwnPackageSentinel]);
    expect(doc.excludedPackages, isEmpty);
  });

  group('a scenario renamed', () {
    test('keeps every line that names it where it was', () {
      const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  web:
    - MATCH,A
rules:
  - SUB-RULE,(NETWORK,udp),web
  - PROCESS-NAME,org.example.a,A
  - SUB-RULE,(PROCESS-NAME,org.example.b),web
  - DOMAIN-SUFFIX,ads.example,REJECT
  - MATCH,A
''';
      final out = _edited(
        file,
        (m) => m.withScenarioRenamed('web', 'site').model,
      );
      expect(ProfileRulesDocument(out).ruleLines, [
        'SUB-RULE,(NETWORK,udp),site',
        'PROCESS-NAME,org.example.a,A',
        'SUB-RULE,(PROCESS-NAME,org.example.b),site',
        'DOMAIN-SUFFIX,ads.example,REJECT',
        'MATCH,A',
      ]);
      expect(out, contains('  site:\n    - MATCH,A\n'));
    });

    test('keeps an app\'s other line and renames only the one naming it', () {
      const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  web:
    - MATCH,A
rules:
  - PROCESS-NAME,org.example.p,DIRECT
  - SUB-RULE,(PROCESS-NAME,org.example.p),web
  - MATCH,A
''';
      final out = _edited(
        file,
        (m) => m.withScenarioRenamed('web', 'site').model,
      );
      expect(
        out,
        file
            .replaceFirst('  web:\n', '  site:\n')
            .replaceFirst('org.example.p),web', 'org.example.p),site'),
      );
    });

    test('renames the lines below the MATCH that name it too', () {
      const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  web:
    - MATCH,A
rules:
  - SUB-RULE,(NETWORK,tcp),web
  - MATCH,A
  - SUB-RULE,(NETWORK,udp),web # spare
''';
      final out = _edited(
        file,
        (m) => m.withScenarioRenamed('web', 'site').model,
      );
      expect(out, file.replaceAll('web', 'site'));
    });

    test('is refused when its key is an alias', () {
      const file = '''
names: [&w web]
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  *w :
    - MATCH,A
rules:
  - SUB-RULE,(NETWORK,udp),web
  - MATCH,A
''';
      expect(
        () => _edited(file, (m) => m.withScenarioRenamed('web', 'site').model),
        throwsA(
          isA<YamlSectionException>()
              .having((e) => e.section, 'section', 'sub-rules')
              .having((e) => e.anchors, 'anchors', true),
        ),
      );
    });
  });

  test('undoing the delete of one of two equal scenario lines brings it '
      'back after another edit', () {
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
sub-rules:
  web:
    - DOMAIN,a.example,REJECT
    - DOMAIN,a.example,REJECT
    - MATCH,A
rules:
  - SUB-RULE,(NETWORK,udp),web
  - MATCH,A
''';
    final m = RoutingModel.fromYaml(file);
    final ref = m.ruleRef('web', 0);
    final spot = m.ruleSpot('web', 0);
    final after = _edited(file, (m) => m.withoutRule('web', ref));
    final later = _edited(
      after,
      (m) => m.withRuleAdded(
        'web',
        const MatchRule(
          action: RuleAction.DOMAIN,
          value: 'b.example',
          dest: toBypass,
        ),
      ),
    );
    final undone = undoneFile(later, (
      before: file,
      after: after,
    ), (m) => m.withRuleAt('web', spot, ref.rule))!;
    expect(
      serializeRoutingRules(ProfileRulesDocument(undone).subRules['web']!),
      [
        'DOMAIN,a.example,REJECT',
        'DOMAIN,a.example,REJECT',
        'DOMAIN,b.example,DIRECT',
        'MATCH,A',
      ],
    );
  });

  test('a rule moved past its neighbour moves, not the neighbour', () {
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
rules:
  - DOMAIN-SUFFIX,a.example,REJECT
  - DOMAIN-SUFFIX,b.example,DIRECT # mine
  - MATCH,A
''';
    final out = _edited(file, (m) => m.ruleDrag(null, 0, 1)!.change(m));
    expect(ProfileRulesDocument(out).ruleLines, [
      'DOMAIN-SUFFIX,b.example,DIRECT',
      'DOMAIN-SUFFIX,a.example,REJECT',
      'MATCH,A',
    ]);
    expect(out, contains('  - DOMAIN-SUFFIX,b.example,DIRECT # mine\n'));
  });

  group('a tunnel app with no rule line of its own', () {
    // Only in include-package; the rules would block what it opens.
    const file = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
  - {name: B, type: select, proxies: [DIRECT]}
tun: {include-package: [org.example.only]} # mine
rules:
  - DOMAIN-SUFFIX,ads.example,REJECT
  - MATCH,A
''';

    test('keeps its route through the VPN when every app goes in', () {
      final out = _edited(
        file,
        (m) => switchTunnelMode(
          current: m,
          stashInclude: const [],
          stashExclude: const [],
          newMode: TunnelMode.all,
        ).model,
      );
      final doc = ProfileRulesDocument(out);
      expect(doc.includedPackages, isEmpty);
      expect(doc.ruleLines, [
        'PROCESS-NAME,org.example.only,A',
        'DOMAIN-SUFFIX,ads.example,REJECT',
        'MATCH,A',
      ]);
      _expectUntouchedKept(file, out);
    });

    test('is left as it is when a group nothing uses goes', () {
      const unused = '''
proxy-groups:
  - {name: A, type: select, proxies: [DIRECT]}
  - {name: B, type: select, proxies: [DIRECT]}
tun: {include-package: [org.example.only]} # mine
rules:
  - DOMAIN-SUFFIX,ads.example,REJECT
  - MATCH,DIRECT
''';
      final out = _edited(unused, (m) => m.removeGroup('A'));
      expect(out, isNot(contains('name: A')));
      expect(
        out.substring(out.indexOf('tun:')),
        unused.substring(unused.indexOf('tun:')),
      );
    });
  });

  test('a scenario nothing uses is deleted, the rest as written', () {
    const file = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]} # the exit
sub-rules:
  browser:
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
  idle:
    - MATCH,DIRECT
rules:
  # mine
  - SUB-RULE,(NETWORK,tcp),browser
  - "DOMAIN-SUFFIX,a.example,REJECT"
  - MATCH,VPN
''';
    final out = _edited(file, (m) => m.withoutScenario('idle'));
    final doc = ProfileRulesDocument(out);
    expect(doc.subRules.keys, ['browser']);
    expect(serializeRoutingRules(doc.subRules['browser']!), [
      'DOMAIN-SUFFIX,bank.example,DIRECT',
      'MATCH,VPN',
    ]);
    expect(
      out.substring(out.indexOf('rules:\n  # mine')),
      file.substring(file.indexOf('rules:\n  # mine')),
    );
    _expectUntouchedKept(file, out);
  });

  test('an edit of a node leaves the routing as it is written', () {
    // Rules the model would order otherwise, and apps in a flow list.
    const file = '''
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a]}
tun: {include-package: [org.example.chat]}
rules:
  - GEOIP,RU,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - MATCH,VPN
''';
    final node = (_model.servers.first as NodeSource).proxy;
    final out = _edited(
      file,
      (m) => m.updateNode('node-a', {...node, 'port': 8443}),
    );
    expect(out, contains('port: 8443'));
    expect(out, endsWith(file.substring(file.indexOf('proxy-groups:'))));
  });

  group('is refused, the file left as it is,', () {
    test('when the file is not a map', () {
      expect(
        () => _edited('- one\n- two\n', (m) => m.withFallback(toBlock)),
        throwsA(isA<ProfileRulesWriteException>()),
      );
    });

    test('when scenarios share their lines through an anchor', () {
      const anchored = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
sub-rules:
  home: &lines
    - DOMAIN,home.example,DIRECT
  away: *lines
rules:
  - MATCH,VPN
''';
      expect(
        () => _edited(anchored, (m) => m.withScenarioDefault('home', toBlock)),
        throwsA(
          isA<YamlSectionException>()
              .having((e) => e.section, 'section', 'sub-rules')
              .having((e) => e.anchors, 'anchors', true),
        ),
      );
    });
  });

  test('a profile with both app lists comes to the one that runs', () {
    const both = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
tun:
  include-package: [org.example.chat, org.example.bank]
  exclude-package: [org.example.bank]
rules:
  - PROCESS-NAME,org.example.chat,VPN
  - MATCH,VPN
''';
    _expectWritten(
      both,
      _edited(both, (m) => m.withBothListsNormalized()),
      'both lists',
    );
  });

  test('switching back to the selected apps brings their list back', () {
    final all = _edited(
      _profile,
      (m) => switchTunnelMode(
        current: m,
        stashInclude: const [],
        stashExclude: const [],
        newMode: TunnelMode.all,
      ).model,
    );
    _expectWritten(
      all,
      _edited(
        all,
        (m) => switchTunnelMode(
          current: m,
          stashInclude: const ['org.example.chat', 'org.example.mail'],
          stashExclude: const [],
          newMode: TunnelMode.whitelist,
        ).model,
      ),
      'back to selected apps',
    );
  });

  group('undo', () {
    final ref = _model.ruleRef(null, 3);
    final spot = _model.ruleSpot(null, 3);
    RoutingModel? delete(RoutingModel m) => m.withoutRule(null, ref);
    RoutingModel? putBack(RoutingModel m) => m.withRuleAt(null, spot, ref.rule);

    test('of an edit nothing came after gives the file back', () {
      final after = _edited(_profile, delete);
      expect(
        undoneFile(after, (before: _profile, after: after), putBack),
        _profile,
      );
    });

    test('after another edit keeps that one and the lines as they were', () {
      final after = _edited(_profile, delete);
      final later = _edited(after, (m) => m.withAppRoute('org.x', toBlock));
      final undone = undoneFile(later, (
        before: _profile,
        after: after,
      ), putBack)!;
      _expectWritten(later, undone, 'undo after another edit');
      _expectOnlyItsLines(_profile, undone, const ['news.example.org']);
    });

    test('of an app route after a rule was added in between', () {
      final after = _edited(
        _profile,
        (m) => m.withoutAppRoute('org.example.chat'),
      );
      final later = _edited(
        after,
        (m) => m.withNewRule(RuleAction.DOMAIN, 'late.example', toBypass),
      );
      final undone = undoneFile(later, (before: _profile, after: after), (m) {
        return m.withAppRoutesRestored([
          _model.appAssignment('org.example.chat')!,
        ]);
      })!;
      _expectWritten(later, undone, 'undo of an app route');
      _expectOnlyItsLines(_profile, undone, const ['org.example.chat']);
    });
  });
}
