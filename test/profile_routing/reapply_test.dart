import 'dart:convert';

import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

String _doc(List<String> rules) =>
    'mixed-port: 7890\nrules:\n${rules.map((r) => '  - $r').join('\n')}\n';

List<String> _rulesOf(String content) =>
    serializeRoutingRules(ProfileRulesDocument(content).rules);

void main() {
  test('no prior app rules leaves fresh untouched', () {
    final fresh = _doc(['DOMAIN-SUFFIX,a.com,DIRECT', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: _doc(['MATCH,Proxy']), fresh: fresh);
    expect(r.changed, false);
    expect(r.content, fresh);
  });

  test('dropped user app rule is re-added at the front', () {
    final previous = _doc(['PROCESS-NAME,com.a,GrpA', 'MATCH,Proxy']);
    final fresh = _doc(['DOMAIN-SUFFIX,a.com,DIRECT', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.overlaid, 1);
    expect(r.conflicts, 0);
    expect(_rulesOf(r.content).first, 'PROCESS-NAME,com.a,GrpA');
  });

  test('conflict keeps the user target (prefer-user)', () {
    final previous = _doc(['PROCESS-NAME,com.a,GrpA', 'MATCH,Proxy']);
    final fresh = _doc(['PROCESS-NAME,com.a,GrpB', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.conflicts, 1);
    expect(r.overlaid, 0);
    final rules = _rulesOf(r.content);
    expect(rules.contains('PROCESS-NAME,com.a,GrpA'), true);
    expect(rules.contains('PROCESS-NAME,com.a,GrpB'), false);
  });

  test('identical app rule is a no-op', () {
    final same = _doc(['PROCESS-NAME,com.a,GrpA', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: same, fresh: same);
    expect(r.changed, false);
  });

  test('UID rule is treated as an app intent', () {
    final previous = _doc(['UID,10086,DIRECT', 'MATCH,Proxy']);
    final fresh = _doc(['MATCH,Proxy']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.overlaid, 1);
    expect(_rulesOf(r.content).first, 'UID,10086,DIRECT');
  });

  test('non-app rule edits are not carried over', () {
    final previous = _doc(['DOMAIN-SUFFIX,a.com,GrpA', 'MATCH,Proxy']);
    final fresh = _doc(['DOMAIN-SUFFIX,a.com,GrpB', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.changed, false);
    expect(_rulesOf(r.content).contains('DOMAIN-SUFFIX,a.com,GrpB'), true);
  });

  test('mix of overlaid and conflict counts both, preserves other config', () {
    final previous = _doc([
      'PROCESS-NAME,com.a,GrpA',
      'PROCESS-NAME,com.b,GrpB',
      'MATCH,Proxy',
    ]);
    final fresh = _doc(['PROCESS-NAME,com.a,GrpX', 'MATCH,Proxy']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.conflicts, 1); // com.a target differs -> user GrpA wins
    expect(r.overlaid, 1); // com.b dropped -> re-added
    expect(r.content, contains('mixed-port: 7890'));
    final rules = _rulesOf(r.content);
    expect(rules.contains('PROCESS-NAME,com.a,GrpA'), true);
    expect(rules.contains('PROCESS-NAME,com.b,GrpB'), true);
  });

  test('app->sub-rule route is re-added when fresh lacks it', () {
    final previous = _doc([
      'SUB-RULE,(PROCESS-NAME,com.app),vpn-route',
      'MATCH,DIRECT',
    ]);
    final fresh = _doc(['MATCH,DIRECT']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.overlaid, 1);
    expect(
      _rulesOf(r.content),
      contains('SUB-RULE,(PROCESS-NAME,com.app),vpn-route'),
    );
  });

  test('app->sub-rule route conflict prefers the user route', () {
    final previous = _doc([
      'SUB-RULE,(PROCESS-NAME,com.app),vpn-route',
      'MATCH,DIRECT',
    ]);
    final fresh = _doc(['PROCESS-NAME,com.app,DIRECT', 'MATCH,DIRECT']);
    final r = reapplyAppRouting(previous: previous, fresh: fresh);
    expect(r.conflicts, 1);
    final rules = _rulesOf(r.content);
    expect(rules.contains('SUB-RULE,(PROCESS-NAME,com.app),vpn-route'), true);
    expect(rules.contains('PROCESS-NAME,com.app,DIRECT'), false);
  });

  group('what the person set up on the device', () {
    // A subscription, with [edits] on top of it.
    String sub({
      List<String> groups = const ['PROXY', 'Work'],
      List<String> include = const [],
      List<String> exclude = const [],
      List<String> rules = const ['MATCH,PROXY'],
      Map<String, List<String>> scenarios = const {},
      List<String> lists = const [],
    }) => jsonEncode({
      'proxy-groups': [
        for (final name in groups)
          {
            'name': name,
            'type': 'select',
            'proxies': ['DIRECT'],
          },
      ],
      if (lists.isNotEmpty)
        'rule-providers': {
          for (final l in lists)
            l: {'type': 'http', 'url': 'https://x.test/$l'},
        },
      if (scenarios.isNotEmpty) 'sub-rules': scenarios,
      if (include.isNotEmpty || exclude.isNotEmpty)
        'tun': {
          if (include.isNotEmpty) 'include-package': include,
          if (exclude.isNotEmpty) 'exclude-package': exclude,
        },
      'rules': rules,
    });

    // Every update ends in a config the core takes.
    ReapplyResult update({
      required String previous,
      required String fresh,
      String? original,
    }) {
      final result = reapplyAppRouting(
        previous: previous,
        fresh: fresh,
        original: original,
      );
      final doc = ProfileRulesDocument(result.content);
      final rules = [...doc.rules, for (final r in doc.subRules.values) ...r];
      expect(danglingTargets(rules, configTargets(result.content)), isEmpty);
      expect(
        rules.expand(listsOfRule).toSet().difference({
          ...doc.ruleProviders.keys,
        }),
        isEmpty,
      );
      expect(
        rules.map(subRuleOf).nonNulls.toSet().difference({
          ...doc.subRules.keys,
        }),
        isEmpty,
      );
      return result;
    }

    group('the tunnel mode', () {
      RoutingModel after({
        required String previous,
        required String fresh,
        String? original,
      }) => RoutingModel.fromYaml(
        update(previous: previous, fresh: fresh, original: original).content,
      );

      for (final known in [true, false]) {
        final original = known ? sub() : null;

        test('«Кроме» keeps its exceptions (original known: $known)', () {
          final m = after(
            original: original,
            previous: sub(exclude: ['org.bank']),
            fresh: sub(rules: ['DOMAIN,new.example,DIRECT', 'MATCH,PROXY']),
          );
          expect(m.tunnelMode, TunnelMode.blacklist);
          expect(m.appRoute('org.bank'), toBypass);
        });

        test('«Выбранные» keeps its apps (original known: $known)', () {
          final m = after(
            original: original,
            previous: sub(
              include: ['org.chat', 'org.web'],
              rules: ['PROCESS-NAME,org.chat,PROXY', 'MATCH,PROXY'],
            ),
            fresh: sub(),
          );
          expect(m.tunnelMode, TunnelMode.whitelist);
          expect(m.apps.map((a) => a.packageName).toSet(), {
            'org.chat',
            'org.web',
          });
        });
      }

      test(
        '«Все» stays, and the rest is not blocked by what was meant for a few',
        () {
          // The subscription lets a few apps in and blocks the rest.
          final original = sub(
            include: ['org.chat'],
            rules: ['PROCESS-NAME,org.chat,PROXY', 'MATCH,REJECT'],
          );
          final result = update(
            original: original,
            previous: sub(
              rules: ['PROCESS-NAME,org.chat,PROXY', 'MATCH,PROXY'],
            ),
            fresh: original,
          );
          final m = RoutingModel.fromYaml(result.content);
          expect(m.tunnelMode, TunnelMode.all);
          expect(m.fallback, toVpn);
        },
      );

      test('a mode nobody touched follows the subscription', () {
        final original = sub(include: ['org.a']);
        final m = after(
          original: original,
          previous: original,
          fresh: sub(exclude: ['org.bank']),
        );
        expect(m.tunnelMode, TunnelMode.blacklist);
      });

      test('both sides add and remove apps', () {
        final m = after(
          original: sub(include: ['org.a', 'org.b', 'org.c']),
          // The person took org.a out and let org.mine in.
          previous: sub(include: ['org.b', 'org.c', 'org.mine']),
          // The subscription dropped org.b and brought org.theirs.
          fresh: sub(include: ['org.a', 'org.c', 'org.theirs']),
        );
        expect(m.apps.map((a) => a.packageName).toSet(), {
          'org.c',
          'org.theirs',
          'org.mine',
        });
      });

      test('a list never ends up empty, which would let every app in', () {
        final m = after(
          original: sub(include: ['org.a', 'org.b']),
          previous: sub(include: ['org.b']),
          fresh: sub(include: ['org.a']),
        );
        expect(m.tunnelMode, TunnelMode.whitelist);
        expect(m.apps.map((a) => a.packageName), ['org.b']);
      });
    });

    group('scenarios', () {
      const web = 'SUB-RULE,(PROCESS-NAME,org.web),mine';
      final mine = sub(
        lists: ['ads', 'unused'],
        scenarios: {
          'mine': [
            'RULE-SET,ads,REJECT',
            'DOMAIN,w.example,Work',
            'MATCH,PROXY',
          ],
        },
        rules: [web, 'MATCH,PROXY'],
      );

      for (final original in [sub(), null]) {
        test('one made here survives with its lists '
            '(original known: ${original != null})', () {
          final result = update(
            original: original,
            previous: mine,
            fresh: sub(rules: ['DOMAIN,new.example,DIRECT', 'MATCH,PROXY']),
          );
          final doc = ProfileRulesDocument(result.content);
          expect(doc.ruleLines, [
            web,
            'DOMAIN,new.example,DIRECT',
            'MATCH,PROXY',
          ]);
          expect(serializeRoutingRules(doc.subRules['mine']!), [
            'RULE-SET,ads,REJECT',
            'DOMAIN,w.example,Work',
            'MATCH,PROXY',
          ]);
          expect(doc.ruleProviders.keys, ['ads']);
          expect(result.rerouted, 0);
          // And the next one.
          final again = update(
            original: sub(),
            previous: result.content,
            fresh: sub(),
          );
          expect(
            ProfileRulesDocument(again.content).subRules.keys,
            contains('mine'),
          );
        });
      }

      test('one made here that nothing uses yet survives too', () {
        final result = update(
          original: sub(),
          previous: sub(
            scenarios: {
              'draft': ['MATCH,PROXY'],
            },
          ),
          fresh: sub(),
        );
        expect(ProfileRulesDocument(result.content).subRules.keys, ['draft']);
      });

      test("the subscription's own are the subscription's", () {
        final result = update(
          original: sub(
            scenarios: {
              'theirs': ['MATCH,PROXY'],
              'dropped': ['MATCH,PROXY'],
            },
          ),
          previous: sub(
            scenarios: {
              'theirs': ['DOMAIN,edited.example,DIRECT', 'MATCH,PROXY'],
              'dropped': ['MATCH,PROXY'],
            },
            rules: ['SUB-RULE,(PROCESS-NAME,org.web),theirs', 'MATCH,PROXY'],
          ),
          fresh: sub(
            scenarios: {
              'theirs': ['DOMAIN,new.example,DIRECT', 'MATCH,PROXY'],
            },
          ),
        );
        final doc = ProfileRulesDocument(result.content);
        expect(doc.subRules.keys, ['theirs']);
        expect(
          serializeRoutingRules(doc.subRules['theirs']!).first,
          'DOMAIN,new.example,DIRECT',
        );
        expect(doc.ruleLines.first, 'SUB-RULE,(PROCESS-NAME,org.web),theirs');
      });

      test('one whose name the subscription took gives way, with a word', () {
        final result = update(
          original: sub(),
          previous: mine,
          fresh: sub(
            scenarios: {
              'mine': ['MATCH,DIRECT'],
            },
          ),
        );
        final doc = ProfileRulesDocument(result.content);
        expect(doc.ruleLines.first, 'PROCESS-NAME,org.web,PROXY');
        expect(serializeRoutingRules(doc.subRules['mine']!), ['MATCH,DIRECT']);
        expect(result.rerouted, 1);
        expect(result.exit, 'PROXY');
      });

      test('one that goes on to another brings it along', () {
        final result = update(
          original: sub(),
          previous: sub(
            scenarios: {
              'a': ['SUB-RULE,(NETWORK,UDP),b', 'MATCH,PROXY'],
              'b': ['MATCH,DIRECT'],
            },
            rules: ['SUB-RULE,(PROCESS-NAME,org.web),a', 'MATCH,PROXY'],
          ),
          fresh: sub(),
        );
        expect(ProfileRulesDocument(result.content).subRules.keys.toSet(), {
          'a',
          'b',
        });
      });

      test('what it needs and is gone is left out or goes through the VPN', () {
        final result = update(
          original: sub(),
          previous: sub(
            lists: ['there'],
            scenarios: {
              'mine': [
                'RULE-SET,lost,REJECT',
                'RULE-SET,there,Work',
                'SUB-RULE,(NETWORK,UDP),nowhere',
                'AND,((OR,((RULE-SET,lost),(DOMAIN,a.example))),(NETWORK,UDP)),PROXY',
                'AND,((DOMAIN,b.example),(NETWORK,UDP)),Work',
                'MATCH,Work',
              ],
            },
            rules: [web, 'MATCH,PROXY'],
          ),
          fresh: sub(groups: ['Renamed'], rules: ['MATCH,Renamed']),
        );
        expect(
          serializeRoutingRules(
            ProfileRulesDocument(result.content).subRules['mine']!,
          ),
          [
            'RULE-SET,there,Renamed',
            'AND,((DOMAIN,b.example),(NETWORK,UDP)),Renamed',
            'MATCH,Renamed',
          ],
        );
      });
    });

    test('an app sent to a group that is gone goes through the VPN', () {
      final result = update(
        original: sub(),
        previous: sub(
          rules: [
            'PROCESS-NAME,org.work,Work',
            'PROCESS-NAME,org.bank,DIRECT',
            'MATCH,PROXY',
          ],
        ),
        fresh: sub(groups: ['Renamed'], rules: ['MATCH,Renamed']),
      );
      expect(ProfileRulesDocument(result.content).ruleLines, [
        'PROCESS-NAME,org.work,Renamed',
        'PROCESS-NAME,org.bank,DIRECT',
        'MATCH,Renamed',
      ]);
      expect(result.rerouted, 1);
      expect(result.exit, 'Renamed');
    });

    test('an update without edits is taken as it is', () {
      final original = sub(
        include: ['org.a'],
        scenarios: {
          's': ['MATCH,PROXY'],
        },
      );
      final fresh = sub(include: ['org.a', 'org.b']);
      final result = update(
        original: original,
        previous: original,
        fresh: fresh,
      );
      expect(result.changed, isFalse);
      expect(result.content, fresh);
    });
  });
}
