import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

    test('stay there when the editor writes the profile', () {
      final m = RoutingModel.fromYaml(file);
      expect(rules(m.patchOnto(file)), rules(file));

      // Any edit, also one that adds an app.
      final app = m.withAppRoute('org.example.mail', toBlock).patchOnto(file);
      expect(rules(app), [
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        diag,
        diagIp,
        'PROCESS-NAME,org.example.chat,PROXY',
        'PROCESS-NAME,org.example.mail,REJECT',
        'DOMAIN,late.example.org,DIRECT',
        'GEOIP,RU,DIRECT',
        'MATCH,PROXY',
      ]);
    });

    test('are there before the first app gets a route', () {
      const plain =
          'proxy-groups:\n'
          '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
          'rules:\n'
          '  - $diag\n'
          '  - GEOIP,RU,DIRECT\n'
          '  - MATCH,PROXY\n';
      final m = RoutingModel.fromYaml(plain);
      expect(rules(m.withAppRoute('org.x', toBlock).patchOnto(plain)), [
        diag,
        'PROCESS-NAME,org.x,REJECT',
        'GEOIP,RU,DIRECT',
        'MATCH,PROXY',
      ]);
    });

    test('broader rules above app routes stay above them', () {
      const broad =
          'proxy-groups:\n'
          '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
          'rules:\n'
          '  - GEOIP,RU,DIRECT\n'
          '  - $diag\n'
          '  - PROCESS-NAME,org.x,PROXY\n'
          '  - MATCH,PROXY\n';
      // An edit moves no line it is not about.
      final m = RoutingModel.fromYaml(broad);
      expect(rules(m.withAppRoute('org.y', toBlock).patchOnto(broad)), [
        'GEOIP,RU,DIRECT',
        diag,
        'PROCESS-NAME,org.x,PROXY',
        'PROCESS-NAME,org.y,REJECT',
        'MATCH,PROXY',
      ]);
    });
  });
}
