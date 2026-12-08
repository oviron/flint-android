import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/rule_place.dart';
import 'package:flutter_test/flutter_test.dart';

String _file(List<String> rules) => [
  'proxy-groups:',
  '  - {name: PROXY, type: select, proxies: [DIRECT]}',
  '  - {name: Work, type: select, proxies: [DIRECT]}',
  'rules:',
  for (final r in rules) '  - $r',
  '',
].join('\n');

List<String> _rules(RoutingModel m, String file) =>
    serializeRoutingRules(ProfileRulesDocument(m.toYaml(file)).rules);

void main() {
  // As an older version left it after a switch to «Все».
  final twice = _file([
    'DOMAIN-SUFFIX,a.example,DIRECT',
    'MATCH,PROXY',
    'MATCH,Work',
  ]);

  test('of two MATCH lines the first, the one that works, is kept', () {
    final m = RoutingModel.fromYaml(twice);
    expect(m.fallback, toVpn);
    expect(m.globalRules, hasLength(1));
    expect(_rules(m, twice), ['DOMAIN-SUFFIX,a.example,DIRECT', 'MATCH,PROXY']);
  });

  test('«everything else» changes the MATCH that works', () {
    final m = RoutingModel.fromYaml(twice);
    expect(_rules(m.withFallback(toBlock), twice), [
      'DOMAIN-SUFFIX,a.example,DIRECT',
      'MATCH,REJECT',
    ]);
  });

  test('the first is kept when it names a group, too', () {
    final file = _file(['MATCH,Work', 'MATCH,PROXY']);
    final m = RoutingModel.fromYaml(file);
    expect(m.fallbackTarget, 'Work');
    expect(_rules(m, file), ['MATCH,Work']);
  });

  test('rules below a MATCH stay below it', () {
    final file = _file([
      'MATCH,PROXY',
      'DOMAIN,dead.example,Work',
      'PROCESS-NAME,org.dead,DIRECT',
      'MATCH,DIRECT',
    ]);
    final m = RoutingModel.fromYaml(file);
    expect(m.globalRules, isEmpty);
    expect(m.appAssignment('org.dead'), isNull);
    expect(m.isReferencedByRule('Work'), isTrue);
    for (final edited in [
      m,
      m.copyWith(apps: const []),
      m.withFallback(toVpn),
      m.withFallback(toBlock).withFallbackOf(m),
    ]) {
      expect(_rules(edited, file), [
        'MATCH,PROXY',
        'DOMAIN,dead.example,Work',
        'PROCESS-NAME,org.dead,DIRECT',
      ]);
    }
  });

  test('a file without MATCH is left without', () {
    final file = _file(['DOMAIN,a.example,DIRECT']);
    expect(_rules(RoutingModel.fromYaml(file), file), [
      'DOMAIN,a.example,DIRECT',
    ]);
  });

  test('the editor points to the MATCH that works', () {
    expect(rulePlaceOf(twice, 1), const ChainPlace(0));
    expect(rulePlaceOf(twice, 2), isA<FallbackPlace>());
    expect(rulePlaceOf(twice, 3), isA<FallbackPlace>());
    expect(
      rulePlaceOf(_file(['MATCH,PROXY', 'DOMAIN,dead.example,DIRECT']), 2),
      isNull,
    );
  });
}
