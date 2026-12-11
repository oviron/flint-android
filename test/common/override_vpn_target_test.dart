import 'package:flint/common/task.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> _rules(Map<String, dynamic> raw, List<Rule> added) async {
  final config = await makeRealProfileTask(
    MakeRealProfileState(
      profilesPath: '/profiles',
      rawConfig: raw,
      realPatchConfig: defaultClashConfig,
      overrideDns: false,
      appendSystemDns: false,
      addedRules: added,
      defaultUA: 'ua',
    ),
  );
  return [for (final r in config['rules'] as List) r.toString()];
}

void main() {
  const vpnRule = Rule(id: 1, value: 'DOMAIN,a.example,$overrideVpnTarget');

  test(
    '«Через VPN» goes to the exit group of the config being built',
    () async {
      // The subscription renamed the group the rule was made for.
      final rules = await _rules(
        {
          'proxy-groups': [
            {
              'name': 'Proxy',
              'type': 'select',
              'proxies': ['n'],
            },
            {
              'name': 'auto',
              'type': 'url-test',
              'proxies': ['n'],
            },
          ],
          'rules': ['MATCH,Proxy'],
        },
        [vpnRule],
      );
      expect(rules.first, 'DOMAIN,a.example,Proxy');
      expect(rules.join('\n'), isNot(contains(overrideVpnTarget)));
    },
  );

  test('without any group the build is refused, not run without the rule', () {
    // Left out, the rule would let its traffic fall to MATCH,DIRECT.
    expect(
      _rules(
        {
          'rules': ['MATCH,DIRECT'],
        },
        [vpnRule],
      ),
      throwsA(
        isA<NoExitGroupException>().having(
          (e) => '$e',
          'text',
          contains('no proxy group'),
        ),
      ),
    );
  });

  test('without any group a config with no rule via VPN is built', () async {
    const direct = Rule(id: 2, value: 'DOMAIN,a.example,DIRECT');
    final rules = await _rules(
      {
        'rules': ['MATCH,DIRECT'],
      },
      [direct],
    );
    expect(rules, contains('DOMAIN,a.example,DIRECT'));
  });

  test('the exit group: MATCH target, scenario, visible selector, first', () {
    // A hidden auto group listed first, and the profile's MATCH to VPN.
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'Auto', 'type': 'url-test', 'hidden': true},
          {'name': 'VPN', 'type': 'select'},
          {'name': 'Other', 'type': 'select'},
        ],
        'rules': ['DOMAIN,a.example,DIRECT', 'MATCH,VPN'],
      }),
      'VPN',
    );
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'shown', 'type': 'select'},
          {'name': 'main', 'type': 'select'},
        ],
        'sub-rules': {
          'all': ['MATCH,main'],
        },
        'rules': ['MATCH,DIRECT'],
      }),
      'main',
    );
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'Auto', 'type': 'url-test'},
          {'name': 'hidden', 'type': 'select', 'hidden': true},
          {'name': 'VPN', 'type': 'select'},
        ],
      }),
      'VPN',
    );
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'Auto', 'type': 'url-test', 'hidden': true},
        ],
      }),
      'Auto',
    );
    expect(exitGroupOfConfig({}), isNull);
  });

  test(
    'a domain with «src» in it keeps its value through «Через VPN»',
    () async {
      final rules = await _rules(
        {
          'proxy-groups': [
            {
              'name': 'Proxy',
              'type': 'select',
              'proxies': ['n'],
            },
          ],
          'rules': ['MATCH,Proxy'],
        },
        [const Rule(id: 2, value: 'DOMAIN,src.example.com,$overrideVpnTarget')],
      );
      expect(rules.first, 'DOMAIN,src.example.com,Proxy');
    },
  );

  test('a spare MATCH below the first is not the exit', () {
    const groups = [
      {
        'name': 'PROXY',
        'type': 'select',
        'proxies': ['DIRECT'],
      },
      {
        'name': 'Main',
        'type': 'select',
        'proxies': ['DIRECT'],
      },
      {
        'name': 'Spare',
        'type': 'select',
        'proxies': ['DIRECT'],
      },
    ];
    for (final spare in ['MATCH,Spare', 'MATCH,DIRECT']) {
      final config = {
        'proxy-groups': groups,
        'rules': ['DOMAIN,a.example,DIRECT', 'MATCH,Main', spare],
      };
      expect(exitGroupOfConfig(config), 'Main');
      final yaml = [
        'proxy-groups:',
        for (final g in groups)
          '  - {name: ${g['name']}, type: select, proxies: [DIRECT]}',
        'rules:',
        for (final r in config['rules'] as List) '  - $r',
      ].join('\n');
      expect(RoutingModel.fromYaml(yaml).exitGroup, 'Main');
    }
  });
}
