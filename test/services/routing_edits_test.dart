import 'package:flint/enum/enum.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';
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
    test('a removed rule comes back at its place on undo', () {
      final m = _model();
      final removed = m.withoutRuleAt(null, 1);
      expect(removed.globalRules, [_a, _c]);
      expect(removed.withRuleAt(null, 1, _b).globalRules, [_a, _b, _c]);
    });

    test('undo of a removal keeps a rule added in between', () {
      const added = MatchRule(
        action: RuleAction.DOMAIN,
        value: 'new.example',
        dest: toBlock,
      );
      final m = _model().withoutRuleAt(null, 0);
      final later = m.withRuleAt(null, 2, added);
      expect(later.withRuleAt(null, 0, _a).globalRules, [_a, _b, _c, added]);
    });

    test('a moved rule moves back by value', () {
      final moved = _model().withRuleMoved(null, 0, 2);
      expect(moved.globalRules, [_b, _c, _a]);
      expect(moved.withRuleMovedBack(null, _a, 0).globalRules, [_a, _b, _c]);
    });

    test('scenario rules are edited apart from the chain', () {
      final m = _model().withRuleAt('browser', 1, _b);
      expect(m.rulesIn('browser'), [_a, _b]);
      expect(m.globalRules, [_a, _b, _c]);
      expect(m.withoutRule('browser', _a).rulesIn('browser'), [_b]);
    });

    test('changing a destination touches only that rule', () {
      final m = _model().withRuleDestination(null, _b, toBlock);
      expect(ruleDestination(m.globalRules[1]), toBlock);
      expect(m.globalRules[0], _a);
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
      final m = _model().withRuleAt('browser', 0, _c);
      final users = m.listUsers('blocked');
      expect(users.chain, isTrue);
      expect(users.scenarios, ['browser']);
    });
  });

  group('names', () {
    test('slugs keep letters of any script', () {
      expect(routingSlug('Мои сайты!'), 'мои-сайты');
      expect(routingSlug('  '), startsWith('list-'));
    });

    test('unique names count up', () {
      expect(uniqueRoutingName('a', {'a', 'a-2'}), 'a-3');
    });

    test('a list URL tells its format', () {
      expect(listFormatFromUrl('https://x.test/a.MRS'), 'mrs');
      expect(listFormatFromUrl('https://x.test/a.txt'), 'text');
      expect(listFormatFromUrl('https://x.test/a'), 'yaml');
    });
  });
}
