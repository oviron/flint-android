import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

// An app sent to a group other than the profile's exit.
const _file =
    'proxy-groups:\n'
    '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
    '  - {name: Work, type: select, proxies: [DIRECT]}\n'
    'tun: {include-package: [org.example.mail, org.example.chat]}\n'
    'rules:\n'
    '  - PROCESS-NAME,org.example.mail,Work\n'
    '  - PROCESS-NAME,org.example.chat,PROXY\n'
    '  - PROCESS-NAME,org.example.ads,REJECT-DROP\n'
    '  - MATCH,PROXY\n';

List<String> _rules(RoutingModel m) =>
    serializeRoutingRules(ProfileRulesDocument(m.patchOnto(_file)).rules);

void main() {
  final model = RoutingModel.fromYaml(_file);

  test('an app sent to a group stays with it when the profile is saved', () {
    expect(
      _rules(model),
      serializeRoutingRules(ProfileRulesDocument(_file).rules),
    );
    expect(
      _rules(model.withAppRoute('org.example.chat', toBlock)),
      contains('PROCESS-NAME,org.example.mail,Work'),
    );
  });

  test('it enters the tunnel like any app sent through the VPN', () {
    final yaml = model
        .withAppRoute('org.example.chat', toBypass)
        .patchOnto(_file);
    final packages = ProfileRulesDocument(yaml).includedPackages;
    expect(packages, contains('org.example.mail'));
    expect(packages, isNot(contains('org.example.chat')));
  });

  test('a mode switch keeps it', () {
    for (final from in [TunnelMode.whitelist, TunnelMode.all]) {
      var m = model.copyWith(tunnelMode: from);
      for (final to in [TunnelMode.all, TunnelMode.whitelist]) {
        m = switchTunnelMode(
          current: m,
          stashInclude: const [],
          stashExclude: const [],
          newMode: to,
        ).model;
        expect(_rules(m), contains('PROCESS-NAME,org.example.mail,Work'));
      }
    }
  });

  test('renaming the group carries the app along', () {
    expect(
      _rules(model.renameGroup('Work', 'Office')),
      contains('PROCESS-NAME,org.example.mail,Office'),
    );
  });

  test('the group counts as used while an app goes to it', () {
    expect(model.isReferencedByRule('Work'), isTrue);
    expect(
      model.withAppRoute('org.example.mail', toVpn).isReferencedByRule('Work'),
      isFalse,
    );
  });
}
