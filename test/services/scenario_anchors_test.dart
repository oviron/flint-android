import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _scenarios = '''
sub-rules:
  home: &shared
    - GEOIP,private,DIRECT # ours
    - RULE-SET,ads,REJECT
    - MATCH,DIRECT,no-resolve
  work: *shared
''';

const _file =
    '''
tun: {include-package: [org.example]}
proxy-groups:
  - {name: Proxy, type: select, proxies: [DIRECT]}
  - {name: Work, type: select, proxies: [DIRECT]}
rule-providers:
  ads: {type: inline, behavior: domain, payload: [ads.example]}
${_scenarios}rules:
  - DOMAIN-SUFFIX,example.com,REJECT
  - PROCESS-NAME,org.example,Proxy
  - SUB-RULE,(DOMAIN,example.org),work
  - MATCH,Proxy
''';

void main() {
  group('with anchors in the scenarios', () {
    final m = RoutingModel.fromYaml(_file);

    final edits = <String, RoutingModel>{
      'a new rule': m.withNewRule(RuleAction.DOMAIN, 'a.example', toBlock)!,
      'a rule sent elsewhere': m.withRuleDestination(
        null,
        m.ruleRef(null, 0),
        toBypass,
      ),
      'a rule to a scenario': m.withRuleDestination(
        null,
        m.ruleRef(null, 0),
        const ToScenario('home'),
      ),
      'a deleted rule': m.withoutRule(null, m.ruleRef(null, 0)),
      'an app route': m.withAppRoute('org.other', toBlock),
      'an app to a scenario': m.withAppRoute(
        'org.other',
        const ToScenario('work'),
      ),
      'no app routes': m.withoutAppRoutes(),
      'everything else': m.withFallback(toBypass),
      'another tunnel mode': switchTunnelMode(
        current: m,
        stashInclude: const [],
        stashExclude: const [],
        newMode: TunnelMode.all,
      ).model,
    };
    for (final MapEntry(key: name, value: edited) in edits.entries) {
      test('$name is saved and leaves the scenarios as written', () {
        final next = edited.patchOnto(_file);
        expect(next, isNot(_file));
        expect(next, contains(_scenarios));
        expect(
          RoutingModel.fromYaml(next).globalRules,
          edited.globalRules,
          reason: next,
        );
      });
    }

    final refused = <String, RoutingModel Function()>{
      'a rule of a scenario': () => m.withRuleAdded(
        'work',
        const MatchRule(
          action: RuleAction.DOMAIN,
          value: 'a.example',
          dest: toBlock,
        ),
      ),
      'a deleted line they share': () =>
          m.withoutRule('work', m.ruleRef('work', 0)),
      'a scenario deleted': () => m.withoutScenario('home'),
    };
    for (final MapEntry(key: name, value: edit) in refused.entries) {
      test('$name is refused, without the file in the reason', () {
        expect(
          () => edit().patchOnto(_file),
          throwsA(
            isA<YamlSectionException>()
                .having((e) => e.section, 'section', 'sub-rules')
                .having((e) => '$e', 'text', isNot(contains('example'))),
          ),
        );
      });
    }

    test('a scenario renamed keeps the lines they share', () {
      final next = m.withScenarioRenamed('work', 'job').model.patchOnto(_file);
      expect(
        next,
        contains(_scenarios.replaceFirst('  work: *shared', '  job: *shared')),
      );
      expect(ProfileRulesDocument(next).ruleLines, [
        'DOMAIN-SUFFIX,example.com,REJECT',
        'PROCESS-NAME,org.example,Proxy',
        'SUB-RULE,(DOMAIN,example.org),job',
        'MATCH,Proxy',
      ]);
    });

    test('a list they use is renamed in their shared lines once', () {
      final list = m.lists.single;
      final renamed = RoutingList(
        id: 'advertising',
        name: 'advertising',
        kind: list.kind,
        behavior: list.behavior,
        payload: list.payload,
      );
      final next = patchModel(
        _file,
        (m) => saveList(m, renamed, originalId: 'ads'),
        renamedLists: const {'ads': 'advertising'},
      )!;
      expect(
        next,
        contains(
          _scenarios.replaceFirst('RULE-SET,ads', 'RULE-SET,advertising'),
        ),
      );
      expect(ProfileRulesDocument(next).ruleProviders.keys, ['advertising']);
    });
  });
}
