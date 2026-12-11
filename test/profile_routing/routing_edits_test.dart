import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_rule_presets.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = MatchRule(
  action: RuleAction.DOMAIN_SUFFIX,
  value: 'a.example',
  dest: toBypass,
);
const _b = MatchRule(
  action: RuleAction.DOMAIN_SUFFIX,
  value: 'b.example',
  dest: toVpn,
);
const _c = ListRule(listId: 'blocked', dest: ToScenario('browser'));

RoutingModel _model({
  TunnelMode mode = TunnelMode.whitelist,
  List<AppAssignment> apps = const [],
}) => RoutingModel(
  exitGroup: 'PROXY',
  lists: const [],
  scenarios: const [
    Scenario(name: 'browser', rules: [_a], defaultDest: toVpn),
    Scenario(name: 'idle', rules: []),
  ],
  apps: apps,
  globalRules: const [_a, _b, _c],
  tunnelMode: mode,
);

void main() {
  group('rule lists', () {
    // A fresh read of what [m] writes, as the editor makes after each edit.
    RoutingModel reread(RoutingModel m) =>
        RoutingModel.fromYaml(m.patchOnto('rules: []\n'));

    test('a removed rule comes back at its place on undo', () {
      final m = _model();
      final ref = m.ruleRef(null, 1);
      final spot = m.ruleSpot(null, 1);
      final removed = m.withoutRule(null, ref);
      expect(removed.globalRules, [_a, _c]);
      expect(removed.withRuleAt(null, spot, _b).globalRules, [_a, _b, _c]);
    });

    test('undo of a removal keeps a rule added in between', () {
      const added = MatchRule(
        action: RuleAction.DOMAIN,
        value: 'new.example',
        dest: toBlock,
      );
      final m = _model();
      final later = m
          .withoutRule(null, m.ruleRef(null, 0))
          .withRuleAdded(null, added);
      expect(later.withRuleAt(null, m.ruleSpot(null, 0), _a).globalRules, [
        _a,
        _b,
        _c,
        added,
      ]);
    });

    test('a moved rule moves back', () {
      final m = _model();
      final moved = m.withRuleMoved(
        null,
        m.ruleRef(null, 0),
        m.ruleSpot(null, 0, to: 2),
        _a,
      );
      expect(moved.globalRules, [_b, _c, _a]);
      final back = moved.withRuleMoved(
        null,
        moved.ruleRef(null, 2),
        m.ruleSpot(null, 0),
        _a,
      );
      expect(back.globalRules, m.globalRules);
    });

    test('a move lands by its neighbours, not by its index', () {
      const lan = CountryRule(countryCode: 'private', dest: toBypass);
      // The file puts the safety rule first; the screen still has it last.
      final shown = _model().copyWith(globalRules: const [_a, _b, _c, lan]);
      final onDisk = shown.copyWith(globalRules: const [lan, _a, _b, _c]);
      final moved = onDisk.withRuleMoved(
        null,
        shown.ruleRef(null, 2),
        shown.ruleSpot(null, 2, to: 0),
        _c,
      );
      expect(moved.globalRules.where((r) => r != lan), [_c, _a, _b]);
      final undone = reread(
        moved.withRuleMoved(
          null,
          (rule: _c, nth: 0),
          shown.ruleSpot(null, 2),
          _c,
        ),
      );
      expect(undone.globalRules, [lan, _a, _b, _c]);
    });

    test('in a scenario a safety rule is a neighbour like any other', () {
      const lan = CountryRule(countryCode: 'private', dest: toBypass);
      final m = _model().withRulesIn('browser', const [_a, lan, _b, _c]);
      final moved = m.withRuleMoved(
        'browser',
        m.ruleRef('browser', 3),
        m.ruleSpot('browser', 3, to: 2),
        _c,
      );
      expect(moved.rulesIn('browser'), [_a, lan, _c, _b]);
    });

    test('one of two equal rules is told from the other', () {
      final block = ruleWithDestination(_a, toBlock);
      final m = _model().copyWith(globalRules: [_a, block, _a]);
      final last = m.ruleRef(null, 2);
      expect(m.withoutRule(null, last).globalRules, [_a, block]);
      expect(m.withRuleDestination(null, last, toVpn).globalRules, [
        _a,
        block,
        ruleWithDestination(_a, toVpn),
      ]);
      expect(
        m
            .withoutRule(null, last)
            .withRuleAt(null, m.ruleSpot(null, 2), _a)
            .globalRules,
        m.globalRules,
      );
    });

    test('a rule that is gone changes nothing', () {
      final m = _model();
      final ref = m.ruleRef(null, 1);
      final without = m.withoutRule(null, ref);
      expect(without.withoutRule(null, ref), same(without));
      expect(without.withRuleDestination(null, ref, toBlock), same(without));
      expect(
        without.withRuleMoved(null, ref, m.ruleSpot(null, 1, to: 0), _b),
        same(without),
      );
    });

    test('scenario rules are edited apart from the chain', () {
      final m = _model().withRuleAdded('browser', _b);
      expect(m.rulesIn('browser'), [_a, _b]);
      expect(m.globalRules, [_a, _b, _c]);
      expect(
        m.withoutRule('browser', m.ruleRef('browser', 0)).rulesIn('browser'),
        [_b],
      );
    });

    test('changing a destination touches only that rule', () {
      final m = _model();
      final next = m.withRuleDestination(null, m.ruleRef(null, 1), toBlock);
      expect(ruleDestination(next.globalRules[1]), toBlock);
      expect(next.globalRules[0], _a);
    });

    test('an IP rule leaves a scenario with its DNS flag, not as a target', () {
      const ip = MatchRule(
        action: RuleAction.IP_CIDR,
        value: '192.0.2.0/24',
        dest: ToScenario('browser'),
        noResolve: true,
      );
      final m = reread(_model().copyWith(globalRules: const [ip]));
      expect(m.globalRules, [ip]);
      final out = m.withRuleDestination(null, m.ruleRef(null, 0), toBlock);
      expect(
        out.patchOnto('rules: []\n'),
        contains('IP-CIDR,192.0.2.0/24,REJECT,no-resolve'),
      );
    });

    test('«everything else» goes back to none and to a group', () {
      const none = RoutingModel(
        exitGroup: 'PROXY',
        lists: [],
        scenarios: [],
        apps: [],
      );
      expect(
        none.withFallback(toBlock).withFallbackOf(none).defaultRoute,
        isNull,
      );
      const group = RoutingModel(
        exitGroup: 'PROXY',
        lists: [],
        scenarios: [],
        apps: [],
        terminalRaw: TypedRule(
          action: RuleAction.MATCH,
          value: '',
          target: 'video',
        ),
      );
      final back = group.withFallback(toBlock).withFallbackOf(group);
      expect(back.fallbackTarget, 'video');
      expect(
        _model()
            .withScenarioDefault('browser', null)
            .scenarios
            .first
            .defaultDest,
        isNull,
      );
    });

    test('a preset reports only the rules it added', () {
      final once = _model().withPreset(RulePreset.lanDirect);
      expect(once.added, RulePreset.lanDirect.rules);
      final twice = once.model.withPreset(RulePreset.lanDirect);
      expect(twice.added, isEmpty);
      expect(twice.model.globalRules, once.model.globalRules);
    });
  });

  group('app routes', () {
    test('only routes that differ from the mode default are kept', () {
      final m = _model().withAppRoute('org.chat', toVpn);
      expect(m.apps.single.dest, toVpn);
      expect(m.withAppRoute('org.chat', toBypass).apps, isEmpty);
    });

    test('the default follows the mode', () {
      expect(_model().appDefault, toBypass);
      expect(_model(mode: TunnelMode.blacklist).appDefault, toVpn);
      expect(_model(mode: TunnelMode.all).appRoute('org.any'), toVpn);
    });

    test('undo of a route restores the earlier one', () {
      final m = _model(
        apps: const [
          AppAssignment(packageName: 'org.chat', dest: ToScenario('browser')),
        ],
      );
      final changed = m.withAppRoute('org.chat', toBlock);
      expect(changed.appRoute('org.chat'), toBlock);
      final undone = changed.withAppRoute(
        'org.chat',
        const ToScenario('browser'),
      );
      expect(undone.appRoute('org.chat'), const ToScenario('browser'));
    });

    test('undo of a reset keeps a route set since', () {
      const chat = AppAssignment(packageName: 'org.chat', dest: toVpn);
      final later = _model().withAppRoute('org.mail', toBlock);
      final undone = later.withAppRoutesRestored(const [chat]);
      expect(undone.appRoute('org.chat'), toVpn);
      expect(undone.appRoute('org.mail'), toBlock);
    });

    test('normalizing both lists keeps the apps that enter the VPN', () {
      final m = _model(
        apps: const [
          AppAssignment(packageName: 'org.in', dest: toVpn),
          AppAssignment(packageName: 'org.out', dest: toBypass),
        ],
      ).copyWith(degenerateBoth: true);
      final n = m.withBothListsNormalized();
      expect(n.degenerateBoth, isFalse);
      expect(n.tunnelMode, TunnelMode.whitelist);
      expect(n.apps.map((a) => a.packageName), ['org.in']);
    });
  });

  group('scenarios', () {
    final used = _model(
      apps: const [
        AppAssignment(packageName: 'org.chrome', dest: ToScenario('browser')),
      ],
    );

    test('users of a scenario are its apps and the rules sending to it', () {
      expect(used.appsUsing('browser'), ['org.chrome']);
      expect(used.rulesUsing('browser'), 1);
      expect(used.rulesUsing('idle'), 0);
    });

    test('a scenario in use is not removed', () {
      expect(used.withoutScenario('browser').scenarios.length, 2);
      expect(used.withoutScenario('idle').scenarios.map((s) => s.name), [
        'browser',
      ]);
    });

    test('a new scenario gets a unique key', () {
      final r = _model().withNewScenario('Browser');
      expect(r.name, 'browser-2');
      expect(r.model.scenarios.last.defaultDest, toVpn);
    });

    test('renaming a scenario carries its users along', () {
      final r = used.withScenarioRenamed('browser', 'Web');
      expect(r.name, 'web');
      expect(r.model.appsUsing('web'), ['org.chrome']);
      expect(r.model.rulesUsing('web'), 1);
    });

    test('lists report where they are used', () {
      final m = _model().withRuleAdded('browser', _c);
      final uses = listUses(m, 'blocked');
      expect([for (final u in uses) u.scenario], [null, 'browser']);
    });
  });

  group('names', () {
    test('a scenario named with no letters gets a fixed key', () {
      expect(_model().withNewScenario('!!!').name, 'scenario');
      expect(keyFromName('  ', orElse: 'scenario'), 'scenario');
    });

    test('unique names count up', () {
      expect(uniqueName('a', {'a', 'a-2'}), 'a-3');
    });

    test('a list URL tells its format', () {
      expect(listFormatFromUrl('https://x.test/a.MRS'), 'mrs');
      expect(listFormatFromUrl('https://x.test/a.txt'), 'text');
      expect(listFormatFromUrl('https://x.test/a'), 'yaml');
    });
  });

  group('rules above the app routes', () {
    // As Diagnostics writes a rule for one connection: right below the
    // safety rules.
    const diag = 'DOMAIN,ads.example.org,REJECT';
    const diagIp = 'IP-CIDR,198.51.100.7/32,REJECT,no-resolve';
    const file =
        'proxy-groups:\n'
        '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
        'tun: {include-package: [org.example.chat]}\n'
        'rules:\n'
        '  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve\n'
        '  - $diag\n'
        '  - $diagIp\n'
        '  - PROCESS-NAME,org.example.chat,PROXY\n'
        '  - DOMAIN,late.example.org,DIRECT\n'
        '  - GEOIP,RU,DIRECT\n'
        '  - MATCH,PROXY\n';

    List<String> rules(String yaml) =>
        serializeRoutingRules(ProfileRulesDocument(yaml).rules);

    group('whatever their new target', () {
      final grouped = file.replaceFirst(
        'tun:',
        '  - {name: Media, type: select, proxies: [DIRECT]}\ntun:',
      );
      const browser = 'sub-rules:\n  browser: ["MATCH,PROXY"]\n';
      final base = '$browser$grouped';

      RoutingModel saved(RoutingModel m, String yaml) =>
          RoutingModel.fromYaml(m.patchOnto(yaml));

      for (final dest in const <Destination>[
        toVpn,
        toBypass,
        toBlock,
        ToScenario('browser'),
        ToGroup('Media'),
      ]) {
        for (final at in const [1, 2]) {
          test('rule $at sent to ${dest.runtimeType} stays there', () {
            final m = RoutingModel.fromYaml(base);
            final ref = m.ruleRef(null, at);
            expect(ruleTier(ref.rule), RuleTier.priority);
            final spot = m.ruleSpot(null, at);
            final routedRef = m
                .withRuleDestination(null, ref, dest)
                .ruleRef(null, at);

            final yaml = m.withRuleDestination(null, ref, dest).patchOnto(base);
            final app = rules(
              yaml,
            ).indexOf('PROCESS-NAME,org.example.chat,PROXY');
            // Both, the rule in its new form too, are above the app.
            expect(app, 3, reason: yaml);

            // Read again and saved with another edit, it is still there.
            var again = RoutingModel.fromYaml(yaml);
            expect(again.globalRules, contains(routedRef.rule));
            again = again.withAppRoute('org.example.mail', toVpn);
            final later = rules(again.patchOnto(yaml));
            expect(later.indexOf('PROCESS-NAME,org.example.chat,PROXY'), 3);

            // Sent on to a group and to the VPN, it never drops below.
            var m2 = RoutingModel.fromYaml(yaml);
            for (final next in const <Destination>[ToGroup('Media'), toVpn]) {
              final i = m2.globalRules.indexWhere(
                (r) => ruleTier(r) != RuleTier.policy && isAddressRule(r),
              );
              final y = m2.patchOnto(yaml);
              m2 = saved(
                m2.withRuleDestination(null, m2.ruleRef(null, i), next),
                y,
              );
              expect(
                rules(
                  m2.patchOnto(y),
                ).indexOf('PROCESS-NAME,org.example.chat,PROXY'),
                3,
              );
            }

            final undone = RoutingModel.fromYaml(
              yaml,
            ).withRuleMoved(null, routedRef, spot, ref.rule);
            expect(rules(undone.patchOnto(yaml)), rules(base));
          });
        }
      }

      test('one below the apps is not lifted over them', () {
        final m = RoutingModel.fromYaml(base);
        final at = m.globalRules.indexWhere(
          (r) => r is MatchRule && r.value == 'late.example.org',
        );
        final yaml = m
            .withRuleDestination(
              null,
              m.ruleRef(null, at),
              const ToGroup('Media'),
            )
            .patchOnto(base);
        expect(
          rules(yaml).indexOf('DOMAIN,late.example.org,Media'),
          greaterThan(
            rules(yaml).indexOf('PROCESS-NAME,org.example.chat,PROXY'),
          ),
        );
      });

      test('one sent to a group may be dragged out of there', () {
        final m = RoutingModel.fromYaml(base);
        final yaml = m
            .withRuleDestination(
              null,
              m.ruleRef(null, 1),
              const ToGroup('Media'),
            )
            .patchOnto(base);
        final routed = RoutingModel.fromYaml(yaml);
        final i = routed.globalRules.indexWhere((r) => r is RawScenarioRule);
        expect(ruleTier(routed.globalRules[i]), RuleTier.priority);
        final last = routed.globalRules.length - 1;
        expect(ruleTier(routed.ruleMovedTo(null, i, last)), RuleTier.policy);
      });
    });

    test('keep their place through a new route and its undo', () {
      final m = RoutingModel.fromYaml(file);
      final ref = m.ruleRef(null, 1);
      final routed = RoutingModel.fromYaml(
        m.withRuleDestination(null, ref, toVpn).patchOnto(file),
      );
      expect(rules(routed.patchOnto(file))[1], 'DOMAIN,ads.example.org,PROXY');
      final undone = routed.withRuleMoved(
        null,
        routed.ruleRef(null, 1),
        m.ruleSpot(null, 1),
        ref.rule,
      );
      expect(rules(undone.patchOnto(file)), rules(file));
    });

    test('a single address may be dragged among them and out', () {
      final m = RoutingModel.fromYaml(file);
      RoutingModel drag(int from, int to) => m.withRuleMoved(
        null,
        m.ruleRef(null, from),
        m.ruleSpot(null, from, to: to),
        m.ruleMovedTo(null, from, to),
      );
      // Out: below an ordinary rule.
      expect(rules(drag(1, 4).patchOnto(file)), [
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        diagIp,
        'PROCESS-NAME,org.example.chat,PROXY',
        'DOMAIN,late.example.org,DIRECT',
        'GEOIP,RU,DIRECT',
        diag,
        'MATCH,PROXY',
      ]);
      // In: above one of them.
      expect(rules(drag(3, 1).patchOnto(file)).take(4), [
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        'DOMAIN,late.example.org,DIRECT',
        diag,
        diagIp,
      ]);
    });
  });

  group('drags across tiers', () {
    const file =
        'proxy-groups:\n'
        '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
        'rules:\n'
        '  - IP-CIDR,192.168.0.0/16,DIRECT\n'
        '  - IP-CIDR,10.0.0.0/8,DIRECT\n'
        '  - DOMAIN,first.example,REJECT\n'
        '  - DOMAIN-SUFFIX,a.example,DIRECT\n'
        '  - DOMAIN-SUFFIX,b.example,DIRECT\n'
        '  - MATCH,PROXY\n';
    List<String> rules(RoutingModel m) =>
        serializeRoutingRules(ProfileRulesDocument(m.patchOnto(file)).rules);

    test('undo brings back the dragged rule and no other', () {
      final m = RoutingModel.fromYaml(file);
      for (var from = 0; from < 5; from++) {
        for (var to = 0; to < 5; to++) {
          if (from == to) continue;
          final drag = m.ruleDrag(null, from, to);
          if (drag == null) continue;
          // Through the file, as the editor goes.
          final moved = RoutingModel.fromYaml(drag.change(m).patchOnto(file));
          expect(rules(moved).toSet(), rules(m).toSet());
          expect(
            rules(drag.undo(moved)),
            rules(m),
            reason: 'drag $from to $to',
          );
        }
      }
    });

    test('a rule dragged above the safety rules lands below them', () {
      final m = RoutingModel.fromYaml(file);
      expect(rules(m.ruleDrag(null, 4, 0)!.change(m)), [
        'IP-CIDR,192.168.0.0/16,DIRECT',
        'IP-CIDR,10.0.0.0/8,DIRECT',
        'DOMAIN,first.example,REJECT',
        'DOMAIN-SUFFIX,b.example,DIRECT',
        'DOMAIN-SUFFIX,a.example,DIRECT',
        'MATCH,PROXY',
      ]);
    });

    test('a drag that goes nowhere is none', () {
      final m = RoutingModel.fromYaml(file);
      expect(m.ruleDrag(null, 3, 0), isNull);
      expect(m.ruleDrag(null, 1, 4), isNull);
    });
  });

  group('undo of a mode switch', () {
    final before = _model(
      apps: const [
        AppAssignment(packageName: 'org.web', dest: ToScenario('browser')),
        AppAssignment(packageName: 'org.work', dest: ToGroup('Work')),
      ],
    ).withFallback(toBlock);
    RoutingModel switchTo(TunnelMode mode) => switchTunnelMode(
      current: before,
      stashInclude: const [],
      stashExclude: const ['org.bank'],
      newMode: mode,
    ).model;

    test('brings back the mode, the routes and everything else', () {
      for (final mode in [TunnelMode.all, TunnelMode.blacklist]) {
        final after = switchTo(mode);
        final undone = after.withModeUndone(before: before, after: after);
        expect(undone.tunnelMode, TunnelMode.whitelist);
        expect(undone.defaultRoute, toBlock);
        expect(
          {for (final a in undone.apps) a.packageName: a.dest},
          {for (final a in before.apps) a.packageName: a.dest},
        );
      }
    });

    test('brings back a MATCH to another group, as the file had it', () {
      const file =
          'proxy-groups:\n'
          '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
          '  - {name: Work, type: select, proxies: [DIRECT]}\n'
          'tun: {include-package: [org.web]}\n'
          'rules:\n'
          '  - PROCESS-NAME,org.web,PROXY\n'
          '  - DOMAIN-SUFFIX,a.example,DIRECT\n'
          '  - MATCH,Work\n';
      List<String> rules(String yaml) =>
          serializeRoutingRules(ProfileRulesDocument(yaml).rules);
      final m = RoutingModel.fromYaml(file);
      for (final mode in [TunnelMode.all, TunnelMode.blacklist]) {
        final yaml = switchTunnelMode(
          current: m,
          stashInclude: const [],
          stashExclude: const [],
          newMode: mode,
        ).model.patchOnto(file);
        // `MATCH,Work` names the exit group (`exitGroupOf`), so the one
        // MATCH left goes there.
        expect(rules(yaml).where((r) => r.startsWith('MATCH')), ['MATCH,Work']);
        final after = RoutingModel.fromYaml(yaml);
        final undone = after
            .withModeUndone(before: m, after: after)
            .patchOnto(yaml);
        expect(rules(undone), rules(file));
      }
    });

    test('keeps what was changed since', () {
      final after = switchTo(TunnelMode.all);
      final later = after
          .withAppRoute('org.new', toBlock)
          .withAppRoute('org.web', toBlock)
          .withFallback(toBypass);
      final undone = later.withModeUndone(before: before, after: after);
      expect(undone.appRoute('org.new'), toBlock);
      expect(undone.appRoute('org.web'), toBlock);
      expect(undone.appRoute('org.work'), const ToGroup('Work'));
      expect(undone.defaultRoute, toBypass);
    });
  });
}
