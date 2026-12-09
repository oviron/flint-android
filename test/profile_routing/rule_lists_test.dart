import 'package:flint/common/task.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_lists.dart';
import 'package:flutter_test/flutter_test.dart';

const _catalogue =
    'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/';

Map<String, Object?> _list(String kind, String name, String behavior) => {
  'type': 'http',
  'behavior': behavior,
  'format': 'mrs',
  'url': '$_catalogue$kind/$name.mrs',
  'interval': 86400,
  'proxy': 'Exit',
};

void main() {
  group('onDemandLists', () {
    test('a list goes before each GEOSITE and GEOIP rule, which stays', () {
      final lists = onDemandLists(const [
        'GEOSITE,google,PROXY',
        'GEOIP,CN,DIRECT',
        'geosite,Category-Ads-All,REJECT',
        'GEOIP,ru,DIRECT,no-resolve',
        'GEOIP,LAN,DIRECT',
        'AND,((GEOSITE,google),(NETWORK,UDP)),REJECT',
        'DOMAIN-SUFFIX,example.com,DIRECT',
        'GEOSITE,google,DIRECT',
      ], exit: 'Exit');

      expect(lists.rules, const [
        'RULE-SET,geosite-google,PROXY',
        'GEOSITE,google,PROXY',
        'RULE-SET,geoip-cn,DIRECT,no-resolve',
        'GEOIP,CN,DIRECT',
        'RULE-SET,geosite-category-ads-all,REJECT',
        // An empty list falls through to the database rule, not to MATCH.
        'geosite,Category-Ads-All,REJECT',
        'RULE-SET,geoip-ru,DIRECT,no-resolve',
        'GEOIP,ru,DIRECT,no-resolve',
        // The core answers LAN itself; the catalogue has no such list.
        'GEOIP,LAN,DIRECT',
        // Conditions inside logic rules are left as written.
        'AND,((GEOSITE,google),(NETWORK,UDP)),REJECT',
        'DOMAIN-SUFFIX,example.com,DIRECT',
        'RULE-SET,geosite-google,DIRECT',
        'GEOSITE,google,DIRECT',
      ]);
      expect(lists.providers, {
        'geosite-google': _list('geosite', 'google', 'domain'),
        'geoip-cn': _list('geoip', 'cn', 'ipcidr'),
        'geosite-category-ads-all': _list(
          'geosite',
          'category-ads-all',
          'domain',
        ),
        'geoip-ru': _list('geoip', 'ru', 'ipcidr'),
      });
    });

    test('a name the profile uses is never taken, whatever it holds', () {
      final lists = onDemandLists(
        const ['GEOSITE,google,PROXY', 'GEOIP,cn,DIRECT'],
        exit: 'Exit',
        taken: const ['geosite-google', 'geosite-google-flint', 'geoip-cn'],
      );
      expect(lists.rules, const [
        'RULE-SET,geosite-google-flint-flint,PROXY',
        'GEOSITE,google,PROXY',
        'RULE-SET,geoip-cn-flint,DIRECT,no-resolve',
        'GEOIP,cn,DIRECT',
      ]);
      expect(lists.providers.keys, [
        'geosite-google-flint-flint',
        'geoip-cn-flint',
      ]);
    });

    test('without an exit group to download through, no list', () {
      for (final exit in [null, 'REJECT', 'DIRECT', 'reject-drop']) {
        final lists = onDemandLists(const ['GEOSITE,google,PROXY'], exit: exit);
        expect(lists.rules, const ['GEOSITE,google,PROXY'], reason: exit);
        expect(lists.providers, isEmpty, reason: exit);
      }
    });
  });

  group('the core\'s word on a list', () {
    test('failure lines of a list are not shown as they are', () {
      expect(
        isRuleListFailure(
          'initial rule provider geosite-no-such error: 404 Not Found',
        ),
        isTrue,
      );
      expect(
        isRuleListFailure(
          '[Provider] geosite-google pull error: 503 Service Unavailable',
        ),
        isTrue,
      );
      expect(isRuleListFailure('initial rule provider ads error: x'), isFalse);
      expect(isRuleListFailure('[Provider] subs pull error: 503'), isFalse);
    });

    test('an empty list is asked for once more, others are not', () async {
      final asked = <String>[];
      final left = await retryEmptyLists(
        const [
          (name: 'geosite-google', vehicleType: 'HTTP', count: 0),
          (name: 'geosite-no-such', vehicleType: 'HTTP', count: 0),
          (name: 'geoip-ru', vehicleType: 'HTTP', count: 120),
          (name: 'ads', vehicleType: 'HTTP', count: 0),
          (name: 'geosite-own', vehicleType: 'File', count: 0),
        ],
        (name) async {
          asked.add(name);
          return name == 'geosite-no-such' ? '404 Not Found' : '';
        },
      );
      expect(asked, ['geosite-google', 'geosite-no-such']);
      expect(left, [(name: 'geosite-no-such', error: '404 Not Found')]);
      expect(isMissingList(left.single.error), isTrue);
      expect(isMissingList('context deadline exceeded'), isFalse);
    });
  });

  group('the config built', () {
    Future<Map<String, dynamic>> build({
      bool onDemand = true,
      Map<String, Object?>? ruleProviders,
    }) => makeRealProfileTask(
      MakeRealProfileState(
        profilesPath: '/profiles',
        rawConfig: {
          'proxies': [
            {'name': 'node', 'type': 'socks5'},
          ],
          'proxy-groups': [
            {
              'name': 'Exit',
              'type': 'select',
              'proxies': ['node'],
            },
          ],
          'rule-providers': ?ruleProviders,
          'rules': ['GEOSITE,youtube,Exit', 'MATCH,Exit'],
        },
        realPatchConfig: defaultClashConfig.copyWith(onDemandLists: onDemand),
        overrideDns: false,
        appendSystemDns: false,
        addedRules: const [
          Rule(id: 1, value: 'GEOSITE,google,@VPN'),
          Rule(id: 2, value: 'GEOIP,ru,DIRECT'),
        ],
        defaultUA: 'ua',
      ),
    );

    test('adds lists to the user\'s rules, never the profile\'s', () async {
      final config = await build();
      expect(config['rules'], [
        'RULE-SET,geosite-google,Exit',
        'GEOSITE,google,Exit',
        'RULE-SET,geoip-ru,DIRECT,no-resolve',
        'GEOIP,ru,DIRECT',
        'IN-TYPE,INNER,DIRECT',
        'GEOSITE,youtube,Exit',
        'MATCH,Exit',
      ]);
      final providers = config['rule-providers'] as Map;
      expect(providers.keys, ['geosite-google', 'geoip-ru']);
      final google = providers['geosite-google'] as Map;
      expect(google['proxy'], 'Exit');
      expect(google['url'], '${_catalogue}geosite/google.mrs');
      // In the cache every profile shares, keyed by the request.
      expect(google['path'], startsWith('/profiles/providers/rules/'));
    });

    test('a provider of the profile keeps its name and content', () async {
      final config = await build(
        ruleProviders: {
          'geoip-ru': {
            'type': 'http',
            'behavior': 'ipcidr',
            'url': 'https://lists.example/ru.yaml',
          },
        },
      );
      final providers = config['rule-providers'] as Map;
      expect(
        (providers['geoip-ru'] as Map)['url'],
        'https://lists.example/ru.yaml',
      );
      expect(
        (providers['geoip-ru-flint'] as Map)['url'],
        '${_catalogue}geoip/ru.mrs',
      );
      expect(
        config['rules'],
        contains('RULE-SET,geoip-ru-flint,DIRECT,no-resolve'),
      );
    });

    test('off: the rules read the geo databases alone', () async {
      final config = await build(onDemand: false);
      expect(config['rules'], [
        'GEOSITE,google,Exit',
        'GEOIP,ru,DIRECT',
        'IN-TYPE,INNER,DIRECT',
        'GEOSITE,youtube,Exit',
        'MATCH,Exit',
      ]);
      expect(config.containsKey('rule-providers'), isFalse);
    });
  });
}
