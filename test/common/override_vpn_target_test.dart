import 'package:flint/common/task.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_targets.dart';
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

  test('without any group the rule is left out, not sent nowhere', () async {
    final rules = await _rules(
      {
        'rules': ['MATCH,DIRECT'],
      },
      [vpnRule],
    );
    expect(rules.join('\n'), isNot(contains('a.example')));
  });

  test('the exit group follows the all-via-VPN scenario, then file order', () {
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'hidden', 'hidden': true},
          {'name': 'shown'},
          {'name': 'main'},
        ],
        'sub-rules': {
          'all': ['MATCH,main'],
        },
      }),
      'main',
    );
    // Hiding a group does not move «Через VPN».
    expect(
      exitGroupOfConfig({
        'proxy-groups': [
          {'name': 'VPN', 'hidden': true},
          {'name': 'Other'},
        ],
      }),
      'VPN',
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
}
