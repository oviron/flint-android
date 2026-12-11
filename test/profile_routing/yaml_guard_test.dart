import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _secret = 's3cr3t-k3y';

// Every section shares something with the next one through an anchor, so
// none can be written without the others.
const _file =
    '''
proxies:
  - &node {name: a, type: trojan, server: 192.0.2.1, port: 443, password: $_secret}
  - {name: b, type: trojan, server: 192.0.2.2, port: 443, password: $_secret}
proxy-groups:
  - {name: Proxy, type: select, proxies: &names [a, b]}
  - {name: Copy, type: select, proxies: *names, keep: *node}
proxy-providers:
  sub: &sub {type: http, url: "https://example.com/$_secret"}
rule-providers:
  ads: {<<: *sub, type: inline, behavior: domain, payload: &ads [ads.example]}
sub-rules:
  work: &lines
    - DOMAIN,example.com,REJECT
  home: *lines
tun: &tun {include-package: &apps [org.example]}
keep: [*node, *names, *sub, *ads, *lines, *apps, *tun, *rules0]
rules: &rules
  - &rules0 DOMAIN,example.org,REJECT
  - MATCH,Proxy
again: *rules
''';

void main() {
  // [_file] with «again» and «keep» after what they refer to.
  final file = [
    for (final line in _file.split('\n'))
      if (!line.startsWith('keep:')) line,
    'keep: [*node, *names, *sub, *ads, *lines, *apps, *tun, *rules0]',
    '',
  ].join('\n');
  final doc = ProfileRulesDocument(file);

  Matcher refuses(String section) => throwsA(
    isA<YamlSectionException>()
        .having((e) => e.section, 'section', section)
        .having((e) => e.anchors, 'anchors', isTrue)
        .having((e) => '$e', 'text', isNot(contains(_secret)))
        .having((e) => e.message, 'message', isNot(contains('example'))),
  );

  test('the file itself is fine', () {
    expect(doc.proxies, hasLength(2));
    expect(doc.rules, hasLength(2));
  });

  final writes = <String, void Function()>{
    'proxies': () => doc.withProxies([
      {'name': 'c', 'type': 'direct'},
    ]),
    'proxy-groups': () => doc.withProxyGroups([
      const GroupSpec({'name': 'Proxy', 'type': 'select'}),
    ]),
    'proxy-providers': () => doc.withProxyProviders(const {}),
    'rule-providers': () =>
        doc.withRuleProviders({'other': ProviderSpec.create(type: 'http')}),
    'sub-rules': () => doc.withSubRules({
      'work': [RoutingRule.parse('MATCH,DIRECT')],
    }),
    'rules': () => doc.withRules([RoutingRule.parse('MATCH,DIRECT')]),
    'tun': () => doc.withIncludedPackages(['org.other']),
  };
  for (final MapEntry(key: section, value: write) in writes.entries) {
    test('$section shared through an anchor is refused by name', () {
      expect(write, refuses(section));
    });
  }

  test('what would not change is not written', () {
    expect(doc.withProxies(doc.proxies), file);
    expect(doc.withProxyGroups(doc.proxyGroups), file);
    expect(doc.withRules(doc.rules), file);
  });

  test('a patch is refused by the section it could not write', () {
    final m = RoutingModel.fromYaml(file);
    final without = m.copyWith(servers: m.servers.skip(1).toList());
    expect(
      () => patchProfile(
        file,
        before: 'proxies: [{name: a}, {name: b}]',
        after: 'proxies: [{name: b}]',
      ),
      refuses('proxies'),
    );
    expect(() => without.sectionsToYaml(file), refuses('proxies'));
    expect(without.servers, isNotEmpty);
  });

  test('a copy of a node is, too', () {
    const aliased =
        '''
proxies: &all
  - {name: a, type: trojan, password: $_secret}
nodes: *all
more: {proxies: *all}
''';
    // Whatever comes of it, no key leaves with an error.
    try {
      duplicateNodeYaml(aliased, 'a');
    } on Object catch (e) {
      expect(e, isA<YamlSectionException>());
      expect('$e', isNot(contains(_secret)));
    }
  });

  test('a rule line with a wildcard is no anchor', () {
    expect(
      () => writingSection<void>(
        'proxies: []\nrules: ["${RuleAction.DOMAIN_WILDCARD.value},*.x,DIRECT"]\n',
        'proxies',
        () => throw const FormatException('any'),
      ),
      throwsA(
        isA<YamlSectionException>()
            .having((e) => e.section, 'section', 'proxies')
            .having((e) => e.anchors, 'anchors', isFalse),
      ),
    );
  });

  test('a file of another shape is refused as the section', () {
    expect(
      () => writingSection<void>(
        '- a\n- b\n',
        'rules',
        () => (const <Object>[] as Object) as Map,
      ),
      throwsA(isA<YamlSectionException>()),
    );
  });

  test('a mistake of the app is not taken for the file', () {
    expect(
      () => writingSection<void>(
        'rules: []\n',
        'rules',
        () => throw StateError('a bug'),
      ),
      throwsStateError,
    );
  });
}
