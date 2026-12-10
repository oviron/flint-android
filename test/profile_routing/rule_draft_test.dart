import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/profile_routing/rule_draft.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _empty = RoutingModel(
  exitGroup: 'PROXY',
  lists: [],
  scenarios: [Scenario(name: 'browser', rules: [])],
  apps: [],
);

void main() {
  test('sources group the rule types the sheet offers', () {
    expect(ruleSourceOf(RuleAction.DOMAIN_SUFFIX), RuleSource.address);
    expect(ruleSourceOf(RuleAction.GEOSITE), RuleSource.address);
    expect(ruleSourceOf(RuleAction.GEOIP), RuleSource.ip);
    expect(ruleSourceOf(RuleAction.DST_PORT), RuleSource.ip);
    expect(ruleSourceOf(RuleAction.PROCESS_NAME), RuleSource.app);
    expect(ruleSourceOf(RuleAction.RULE_SET), RuleSource.list);
  });

  test('an address is saved at the end of the chain', () {
    final m = withRuleDraft(
      _empty,
      const RuleDraft(
        source: RuleSource.address,
        type: RuleAction.DOMAIN_SUFFIX,
        input: 'Example.COM',
        dest: toBypass,
      ),
    );
    expect(
      m!.globalRules.single,
      const MatchRule(
        action: RuleAction.DOMAIN_SUFFIX,
        value: 'example.com',
        dest: toBypass,
      ),
    );
  });

  test('an IP rule keeps the no-resolve choice', () {
    final row = ruleDraftRow(
      const RuleDraft(
        source: RuleSource.ip,
        type: RuleAction.IP_CIDR,
        input: '10.0.0.0/8',
        noResolve: false,
      ),
    );
    expect((row! as MatchRule).noResolve, isFalse);
  });

  test('an app in the chain becomes the app route', () {
    final m = withRuleDraft(
      _empty,
      const RuleDraft(
        source: RuleSource.app,
        type: RuleAction.PROCESS_NAME,
        input: 'org.example.chat',
        dest: ToScenario('browser'),
      ),
    );
    expect(m!.globalRules, isEmpty);
    expect(m.apps.single.packageName, 'org.example.chat');
    expect(m.apps.single.dest, const ToScenario('browser'));
  });

  test('a rule saved in a scenario goes to that scenario', () {
    final m = withRuleDraft(
      _empty,
      const RuleDraft(source: RuleSource.list, listId: 'blocked', dest: toVpn),
      scenario: 'browser',
    );
    expect(m!.globalRules, isEmpty);
    expect(
      m.scenarios.single.rules.single,
      const ListRule(listId: 'blocked', dest: toVpn),
    );
  });

  test('a port and a network turn the rule into an AND', () {
    final row = ruleDraftRow(
      const RuleDraft(
        source: RuleSource.address,
        type: RuleAction.DOMAIN,
        input: 'example.com',
        port: '443',
        network: 'UDP',
        dest: toBlock,
      ),
    );
    expect(
      row,
      const LogicRule(
        op: RuleAction.AND,
        clauses: [
          LogicalClause(action: RuleAction.DOMAIN, params: 'example.com'),
          LogicalClause(action: RuleAction.DST_PORT, params: '443'),
          LogicalClause(action: RuleAction.NETWORK, params: 'UDP'),
        ],
        dest: toBlock,
      ),
    );
  });

  test('a combined rule cannot send traffic to a scenario', () {
    const draft = RuleDraft(
      source: RuleSource.address,
      type: RuleAction.DOMAIN,
      input: 'example.com',
      port: '443',
      dest: ToScenario('browser'),
    );
    expect(draft.isLogic, isTrue);
    expect(ruleDraftRow(draft), isNull);
  });

  test('a bad port or a missing part leaves the draft incomplete', () {
    expect(
      ruleDraftRow(
        const RuleDraft(
          source: RuleSource.address,
          type: RuleAction.DOMAIN,
          input: 'example.com',
          port: 'abc',
        ),
      ),
      isNull,
    );
    expect(ruleDraftRow(const RuleDraft(source: RuleSource.list)), isNull);
    expect(
      ruleDraftRow(const RuleDraft(source: RuleSource.address, input: 'x')),
      isNull,
    );
  });

  test('composite rules need conditions, NOT exactly one', () {
    const one = LogicalClause(action: RuleAction.NETWORK, params: 'UDP');
    const two = LogicalClause(action: RuleAction.DST_PORT, params: '443');
    expect(ruleDraftRow(const RuleDraft(source: RuleSource.composite)), isNull);
    expect(
      ruleDraftRow(
        const RuleDraft(
          source: RuleSource.composite,
          op: RuleAction.NOT,
          clauses: [one, two],
        ),
      ),
      isNull,
    );
    expect(
      ruleDraftRow(
        const RuleDraft(
          source: RuleSource.composite,
          op: RuleAction.OR,
          clauses: [one, two],
          dest: toBlock,
        ),
      ),
      const LogicRule(op: RuleAction.OR, clauses: [one, two], dest: toBlock),
    );
  });

  test('a condition is typed from its text or the chosen type', () {
    expect(
      ruleClause('1.2.3.4'),
      const LogicalClause(action: RuleAction.IP_CIDR, params: '1.2.3.4/32'),
    );
    expect(
      ruleClause('example.com', type: RuleAction.DOMAIN),
      const LogicalClause(action: RuleAction.DOMAIN, params: 'example.com'),
    );
    expect(ruleClause('not a value'), isNull);
  });

  test('a narrowed IP rule keeps the no-resolve choice in the file', () {
    for (final noResolve in [true, false]) {
      final m = withRuleDraft(
        _empty,
        RuleDraft(
          source: RuleSource.ip,
          type: RuleAction.IP_CIDR,
          input: '10.0.0.0/8',
          port: '443',
          noResolve: noResolve,
          dest: toBlock,
        ),
      )!;
      final yaml = m.patchOnto('rules: []\n');
      final ip = noResolve ? '10.0.0.0/8,no-resolve' : '10.0.0.0/8';
      expect(yaml, contains('AND,((IP-CIDR,$ip),(DST-PORT,443)),REJECT'));
      expect(RoutingModel.fromYaml(yaml).globalRules, m.globalRules);
    }
  });

  test('a pasted link is saved as its host', () {
    for (final type in [RuleAction.DOMAIN_SUFFIX, RuleAction.DOMAIN]) {
      final m = withRuleDraft(
        _empty,
        RuleDraft(
          source: RuleSource.address,
          type: type,
          input: 'https://example.org/path?x=1',
        ),
      )!;
      expect(
        m.patchOnto('rules: []\n'),
        contains('${type.value},example.org,PROXY'),
      );
    }
  });

  test('an app outside the VPN needs no route of its own', () {
    const draft = RuleDraft(
      source: RuleSource.app,
      type: RuleAction.PROCESS_NAME,
      input: 'org.example.chat',
      dest: toBypass,
    );
    expect(withRuleDraft(_empty, draft)!.apps, isEmpty);
    expect(
      withRuleDraft(
        _empty.copyWith(tunnelMode: TunnelMode.all),
        draft,
      )!.apps.single.dest,
      toBypass,
    );
  });

  test('«via VPN» for an app is a rule where every app uses the VPN', () {
    // It is not redundant there: it overrides the rules of the chain.
    final m = withRuleDraft(
      _empty.copyWith(
        tunnelMode: TunnelMode.all,
        globalRules: const [
          MatchRule(
            action: RuleAction.DOMAIN_SUFFIX,
            value: 'example.org',
            dest: toBypass,
          ),
        ],
      ),
      const RuleDraft(
        source: RuleSource.app,
        type: RuleAction.PROCESS_NAME,
        input: 'org.example.chat',
      ),
    )!;
    final yaml = m.patchOnto('rules: []\n');
    expect(
      yaml.indexOf('PROCESS-NAME,org.example.chat,PROXY'),
      lessThan(yaml.indexOf('DOMAIN-SUFFIX,example.org,DIRECT')),
    );
    expect(yaml, contains('PROCESS-NAME,org.example.chat,PROXY'));
  });

  test('a network alone is a rule', () {
    expect(
      ruleDraftRow(
        const RuleDraft(
          source: RuleSource.ip,
          type: RuleAction.NETWORK,
          input: 'udp',
          dest: toBlock,
        ),
      ),
      const MatchRule(action: RuleAction.NETWORK, value: 'UDP', dest: toBlock),
    );
    expect(ruleClause('tcp')!.serialize(), 'NETWORK,TCP');
  });

  test('every IP type has the choice of no-resolve', () {
    for (final (type, input) in [
      (RuleAction.IP_CIDR, '10.0.0.0/8'),
      (RuleAction.IP_CIDR6, '2001:db8::/32'),
      (RuleAction.IP_SUFFIX, '8.8.8.8/24'),
      (RuleAction.IP_ASN, '13335'),
      (RuleAction.GEOIP, 'RU'),
    ]) {
      expect(ipMatchTypes, contains(type));
      for (final noResolve in [true, false]) {
        final yaml = withRuleDraft(
          _empty,
          RuleDraft(
            source: RuleSource.ip,
            type: type,
            input: input,
            noResolve: noResolve,
            dest: toBlock,
          ),
        )!.patchOnto('rules: []\n');
        expect(
          yaml,
          contains(
            '${type.value},$input,REJECT${noResolve ? ',no-resolve' : ''}"',
          ),
        );
      }
    }
  });
}
