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
      final out = _edited(_profile, change);
      // What the file says, rule order included; the text of what the edit
      // wrote is the YAML writer's.
      expect(_read(out), _read(expected[name]!), reason: name);
      _expectUntouchedKept(_profile, out);
    });
  }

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
    expect(
      _edited(both, (m) => m.withBothListsNormalized()),
      expected['both lists'],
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
    expect(
      _edited(
        all,
        (m) => switchTunnelMode(
          current: m,
          stashInclude: const ['org.example.chat', 'org.example.mail'],
          stashExclude: const [],
          newMode: TunnelMode.whitelist,
        ).model,
      ),
      expected['back to selected apps'],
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
      expect(
        undoneFile(later, (before: _profile, after: after), putBack),
        expected['undo after another edit'],
      );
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
      expect(
        undoneFile(later, (before: _profile, after: after), (m) {
          return m.withAppRoutesRestored([
            _model.appAssignment('org.example.chat')!,
          ]);
        }),
        expected['undo of an app route'],
      );
    });
  });
}
