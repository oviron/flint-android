import 'dart:convert';
import 'dart:io';

import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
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
      String site = 'x.test',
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
          for (final l in lists) l: {'type': 'http', 'url': 'https://$site/$l'},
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
      Set<String> released = const {},
    }) {
      final result = reapplyAppRouting(
        previous: previous,
        fresh: fresh,
        original: original,
        released: released,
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
          expect(m.defaultRoute, toVpn);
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
            fresh: sub(
              rules: ['DOMAIN-SUFFIX,new.example,DIRECT', 'MATCH,PROXY'],
            ),
          );
          final doc = ProfileRulesDocument(result.content);
          expect(doc.ruleLines, [
            web,
            'DOMAIN-SUFFIX,new.example,DIRECT',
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

    group('an app left to the rules', () {
      final theirs = sub(rules: ['PROCESS-NAME,org.web,DIRECT', 'MATCH,PROXY']);
      final left = sub();

      test('stays so, update after update', () {
        final released = releasedApps(const {}, before: theirs, after: left);
        var previous = left;
        for (final original in [null, theirs, left, theirs]) {
          previous = update(
            original: original,
            previous: previous,
            fresh: theirs,
            released: released,
          ).content;
          expect(ProfileRulesDocument(previous).ruleLines, ['MATCH,PROXY']);
        }
        // Also once the subscription had dropped the route for a while.
        final without = update(
          original: theirs,
          previous: previous,
          fresh: left,
          released: released,
        ).content;
        expect(
          ProfileRulesDocument(
            update(
              original: left,
              previous: without,
              fresh: theirs,
              released: released,
            ).content,
          ).ruleLines,
          ['MATCH,PROXY'],
        );
      });

      test('is known from the last download when the YAML was edited', () {
        final result = update(original: theirs, previous: left, fresh: theirs);
        expect(ProfileRulesDocument(result.content).ruleLines, ['MATCH,PROXY']);
      });

      test('in the editor: released, given a route, undone', () {
        final m = RoutingModel.fromYaml(theirs);
        final none = m.withoutAppRoute('org.web').patchOnto(theirs);
        var released = releasedApps(const {}, before: theirs, after: none);
        expect(released, hasLength(1));
        // An edit of something else keeps it.
        released = releasedApps(
          released,
          before: none,
          after: RoutingModel.fromYaml(
            none,
          ).withAppRoute('org.mail', toBlock).patchOnto(none),
        );
        expect(released, hasLength(1));
        // A route of any kind, or «Отменить», takes it back.
        for (final dest in const [toVpn, toBlock, ToGroup('Work')]) {
          final again = RoutingModel.fromYaml(
            none,
          ).withAppRoute('org.web', dest).patchOnto(none);
          expect(releasedApps(released, before: none, after: again), isEmpty);
        }
      });

      test('is remembered in a file', () async {
        final dir = Directory.systemTemp.createTempSync('released');
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/originals/1.apps.json');
        expect(await decodeReleasedApps(file), isEmpty);
        await recordReleasedApps(file, before: left, after: left);
        expect(file.existsSync(), isFalse);
        await recordReleasedApps(file, before: theirs, after: left);
        final released = await decodeReleasedApps(file);
        expect(
          ProfileRulesDocument(
            update(previous: left, fresh: theirs, released: released).content,
          ).ruleLines,
          ['MATCH,PROXY'],
        );
        await recordReleasedApps(file, before: left, after: theirs);
        expect(await decodeReleasedApps(file), isEmpty);
        file.writeAsStringSync('{"broken": 1}');
        expect(await decodeReleasedApps(file), isEmpty);
        file.writeAsStringSync('broken');
        expect(await decodeReleasedApps(file), isEmpty);
      });
    });

    group('the order of the rules', () {
      const lan = 'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve';
      const late = 'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve';
      const address = 'DOMAIN,ads.example,REJECT';
      final theirs = sub(
        rules: [lan, address, 'GEOIP,RU,DIRECT', late, 'MATCH,PROXY'],
      );

      test('is the one the editor keeps', () {
        final saved = RoutingModel.fromYaml(
          theirs,
        ).withAppRoute('org.web', toVpn).patchOnto(theirs);
        final updated = update(
          original: theirs,
          previous: saved,
          fresh: theirs,
        ).content;
        // `late` stays below GEOIP,RU, which may take its addresses.
        expect(ProfileRulesDocument(updated).ruleLines, [
          lan,
          address,
          'PROCESS-NAME,org.web,PROXY',
          'GEOIP,RU,DIRECT',
          late,
          'MATCH,PROXY',
        ]);
        expect(
          ProfileRulesDocument(updated).ruleLines,
          ProfileRulesDocument(saved).ruleLines,
        );
        // Saved and updated again, it stays.
        expect(
          ProfileRulesDocument(
            RoutingModel.fromYaml(updated).patchOnto(updated),
          ).ruleLines,
          ProfileRulesDocument(saved).ruleLines,
        );
      });

      test('holds for a route the subscription has too', () {
        final fresh = sub(
          rules: ['PROCESS-NAME,org.web,DIRECT', lan, 'MATCH,PROXY'],
        );
        final result = update(
          original: fresh,
          previous: sub(
            rules: [lan, 'PROCESS-NAME,org.web,PROXY', 'MATCH,PROXY'],
          ),
          fresh: fresh,
        );
        expect(ProfileRulesDocument(result.content).ruleLines, [
          lan,
          'PROCESS-NAME,org.web,PROXY',
          'MATCH,PROXY',
        ]);
      });

      test('keeps a blocked app above a domain the subscription sends '
          'elsewhere', () {
        const domain = 'DOMAIN-SUFFIX,example.org,DIRECT';
        const chrome = 'com.android.chrome';
        final fresh = sub(
          rules: [domain, 'PROCESS-NAME,$chrome,DIRECT', 'MATCH,PROXY'],
        );
        final saved = RoutingModel.fromYaml(
          fresh,
        ).withAppRoute(chrome, toBlock).patchOnto(fresh);
        final blocked = ['PROCESS-NAME,$chrome,REJECT', domain, 'MATCH,PROXY'];
        expect(ProfileRulesDocument(saved).ruleLines, blocked);
        for (final original in [fresh, null]) {
          final result = update(
            original: original,
            previous: saved,
            fresh: fresh,
          );
          expect(ProfileRulesDocument(result.content).ruleLines, blocked);
        }
        // Also when the subscription blocks it too, but below the domain.
        final alike = sub(
          rules: [domain, 'PROCESS-NAME,$chrome,REJECT', 'MATCH,PROXY'],
        );
        expect(
          ProfileRulesDocument(
            update(original: fresh, previous: saved, fresh: alike).content,
          ).ruleLines,
          blocked,
        );
      });

      test('leaves what is below the MATCH there', () {
        final result = update(
          previous: sub(rules: ['PROCESS-NAME,org.web,PROXY', 'MATCH,PROXY']),
          fresh: sub(rules: ['MATCH,PROXY', lan, 'MATCH,DIRECT']),
        );
        expect(ProfileRulesDocument(result.content).ruleLines, [
          'PROCESS-NAME,org.web,PROXY',
          'MATCH,PROXY',
          lan,
          'MATCH,DIRECT',
        ]);
      });

      test("is the subscription's own without routes to carry over", () {
        final result = update(original: sub(), previous: sub(), fresh: theirs);
        expect(result.changed, isFalse);
      });
    });

    group('lists of a scenario made here', () {
      final previous = sub(
        site: 'mine.test',
        lists: ['ads', 'ads-3'],
        scenarios: {
          'mine': [
            'RULE-SET,ads,REJECT',
            'SUB-RULE,(RULE-SET,ads),deep',
            'AND,((RULE-SET,ads),(NETWORK,UDP)),PROXY',
            'AND,((OR,((RULE-SET,ads),(DOMAIN,a.example))),(NETWORK,UDP)),PROXY',
            'MATCH,PROXY',
          ],
          'deep': ['RULE-SET,ads,DIRECT', 'MATCH,PROXY'],
        },
        rules: ['SUB-RULE,(PROCESS-NAME,org.web),mine', 'MATCH,PROXY'],
      );

      test('are not swapped for others by the same name', () {
        final result = update(
          original: sub(),
          previous: previous,
          fresh: sub(
            site: 'theirs.test',
            lists: ['ads', 'ads-2'],
            rules: ['RULE-SET,ads,DIRECT', 'MATCH,PROXY'],
          ),
        );
        final doc = ProfileRulesDocument(result.content);
        expect(
          {for (final e in doc.ruleProviders.entries) e.key: e.value.url},
          {
            'ads': 'https://theirs.test/ads',
            'ads-2': 'https://theirs.test/ads-2',
            'ads-4': 'https://mine.test/ads',
          },
        );
        expect(serializeRoutingRules(doc.subRules['mine']!), [
          'RULE-SET,ads-4,REJECT',
          'SUB-RULE,(RULE-SET,ads-4),deep',
          'AND,((RULE-SET,ads-4),(NETWORK,UDP)),PROXY',
          'AND,((OR,((RULE-SET,ads-4),(DOMAIN,a.example))),(NETWORK,UDP)),PROXY',
          'MATCH,PROXY',
        ]);
        expect(
          serializeRoutingRules(doc.subRules['deep']!).first,
          'RULE-SET,ads-4,DIRECT',
        );
        // The subscription's own rule keeps its list.
        expect(doc.ruleLines, contains('RULE-SET,ads,DIRECT'));
      });

      test('keep their name when the subscription has the same one', () {
        final result = update(
          original: sub(),
          previous: previous,
          fresh: sub(site: 'mine.test', lists: ['ads']),
        );
        final doc = ProfileRulesDocument(result.content);
        expect(doc.ruleProviders.keys, ['ads']);
        expect(
          serializeRoutingRules(doc.subRules['mine']!).first,
          'RULE-SET,ads,REJECT',
        );
      });

      test('keep the new name from then on', () {
        final fresh = sub(site: 'theirs.test', lists: ['ads']);
        final once = update(
          original: sub(),
          previous: previous,
          fresh: fresh,
        ).content;
        final twice = update(
          original: fresh,
          previous: once,
          fresh: fresh,
        ).content;
        expect(
          ProfileRulesDocument(twice).ruleProviders.keys.toSet(),
          ProfileRulesDocument(once).ruleProviders.keys.toSet(),
        );
        expect(
          ProfileRulesDocument(twice).subRules['mine'],
          ProfileRulesDocument(once).subRules['mine'],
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

  group('a line for the UDP of an app, below the MATCH', () {
    String file(List<String> rules) => [
      'proxy-groups:',
      '  - {name: Proxy, type: select, proxies: [DIRECT]}',
      '  - {name: Work, type: select, proxies: [DIRECT]}',
      'rules:',
      for (final r in rules) '  - $r',
      '',
    ].join('\n');
    const route = 'PROCESS-NAME,org.example,Work';
    const below = ['MATCH,Proxy', 'PROCESS-NAME,org.example,REJECT'];
    final fresh = file([route, ...below]);
    List<String> rules(String yaml) => ProfileRulesDocument(yaml).ruleLines;

    test('does not bring back a route that was reset', () {
      final reset = file(below);
      final released = releasedApps(const {}, before: fresh, after: reset);
      expect(released, isNotEmpty);
      for (final original in [null, fresh]) {
        final updated = reapplyAppRouting(
          previous: reset,
          fresh: fresh,
          original: original,
          released: released,
        ).content;
        expect(rules(updated), below);
      }
    });

    test('stays when the route above it was changed', () {
      const mine = 'PROCESS-NAME,org.example,Proxy';
      final updated = reapplyAppRouting(
        previous: file([mine, ...below]),
        fresh: fresh,
        original: fresh,
      ).content;
      expect(rules(updated), [mine, ...below]);
    });

    test('changes nothing in an update that changes nothing', () {
      for (final original in [null, fresh]) {
        expect(
          reapplyAppRouting(
            previous: fresh,
            fresh: fresh,
            original: original,
          ).content,
          fresh,
        );
      }
    });
  });
}
