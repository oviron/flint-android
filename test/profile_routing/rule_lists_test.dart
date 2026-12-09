import 'package:fake_async/fake_async.dart';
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
  'proxy': 'PROXY',
};

void main() {
  group('onDemandLists', () {
    test('GEOSITE and GEOIP rules become rule sets of the catalogue', () {
      final lists = onDemandLists(const [
        'GEOSITE,google,PROXY',
        'GEOIP,CN,DIRECT',
        'geosite,Category-Ads-All,REJECT',
        'GEOIP,ru,DIRECT,no-resolve',
        'GEOSITE,geolocation-!cn,PROXY',
        'GEOIP,LAN,DIRECT',
        'DOMAIN-SUFFIX,example.com,DIRECT',
        'GEOSITE,google,DIRECT',
      ], proxy: 'PROXY');

      expect(lists.rules, const [
        'RULE-SET,geosite-google,PROXY',
        'RULE-SET,geoip-cn,DIRECT,no-resolve',
        'RULE-SET,geosite-category-ads-all,REJECT',
        'RULE-SET,geoip-ru,DIRECT,no-resolve',
        'RULE-SET,geosite-geolocation-!cn,PROXY',
        // The core answers LAN itself; the catalogue has no such list.
        'GEOIP,LAN,DIRECT',
        'DOMAIN-SUFFIX,example.com,DIRECT',
        'RULE-SET,geosite-google,DIRECT',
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
        'geosite-geolocation-!cn': _list(
          'geosite',
          'geolocation-!cn',
          'domain',
        ),
      });
    });

    test('a provider of the profile under the same name keeps it', () {
      final lists = onDemandLists(
        const ['GEOSITE,google,PROXY', 'GEOIP,cn,DIRECT'],
        proxy: 'PROXY',
        taken: {
          'geosite-google': {'url': 'https://lists.example/google.yaml'},
          // The same list: shared, not renamed.
          'geoip-cn': {'url': '${_catalogue}geoip/cn.mrs'},
        },
      );
      expect(lists.rules, const [
        'RULE-SET,geosite-google-flint,PROXY',
        'RULE-SET,geoip-cn,DIRECT,no-resolve',
      ]);
      expect(lists.providers.keys, ['geosite-google-flint', 'geoip-cn']);
    });
  });

  group('what the core says about a list', () {
    test('one the catalogue lacks', () {
      expect(
        ruleListFailure(
          'initial rule provider geosite-no-such error: 404 Not Found',
        ),
        (
          provider: 'geosite-no-such',
          list: 'geosite-no-such',
          error: '404 Not Found',
          missing: true,
        ),
      );
    });

    test('one that did not download', () {
      expect(
        ruleListFailure(
          'initial rule provider geoip-ru-flint error: '
          'context deadline exceeded',
        ),
        (
          provider: 'geoip-ru-flint',
          list: 'geoip-ru',
          error: 'context deadline exceeded',
          missing: false,
        ),
      );
    });

    test('other lines are not about a list', () {
      expect(ruleListFailure('initial rule provider ads error: x'), isNull);
      expect(ruleListFailure('dial tcp: i/o timeout'), isNull);
    });

    test('a refresh that failed keeps the last copy and says nothing', () {
      expect(
        isRuleListRefreshFailure(
          '[Provider] geosite-google pull error: 503 Service Unavailable',
        ),
        isTrue,
      );
      expect(
        isRuleListRefreshFailure('[Provider] subs pull error: 503'),
        isFalse,
      );
    });
  });

  group('a list whose first download failed', () {
    test('is asked for again, further apart, until it loads', () {
      fakeAsync((async) {
        final answers = ['timeout', ''];
        final asked = <(String, Duration)>[];
        final retry = RuleListRetry((provider) async {
          asked.add((provider, async.elapsed));
          return answers.removeAt(0);
        });
        retry.failed('geosite-google');
        retry.failed('geosite-google');
        async.elapse(const Duration(hours: 1));
        expect(asked, [
          ('geosite-google', const Duration(seconds: 30)),
          ('geosite-google', const Duration(minutes: 2, seconds: 30)),
        ]);
      });
    });

    test('stops at a missing list, after the last try, or when told', () {
      fakeAsync((async) {
        var asked = 0;
        final missing = RuleListRetry((_) async {
          asked++;
          return '404 Not Found';
        });
        missing.failed('geosite-no-such');
        async.elapse(const Duration(hours: 1));
        expect(asked, 1);

        asked = 0;
        final down = RuleListRetry((_) async {
          asked++;
          return 'timeout';
        });
        down.failed('geoip-ru');
        async.elapse(const Duration(hours: 1));
        expect(asked, 3);

        asked = 0;
        down
          ..failed('geoip-cn')
          ..cancel();
        async.elapse(const Duration(hours: 1));
        expect(asked, 0);
      });
    });
  });

  group('the config built', () {
    Future<Map<String, dynamic>> build({required bool onDemand}) =>
        makeRealProfileTask(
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
              'rules': ['GEOSITE,youtube,Exit', 'MATCH,Exit'],
            },
            realPatchConfig: defaultClashConfig.copyWith(
              onDemandLists: onDemand,
            ),
            overrideDns: false,
            appendSystemDns: false,
            addedRules: const [
              Rule(id: 1, value: 'GEOSITE,google,@VPN'),
              Rule(id: 2, value: 'GEOIP,ru,DIRECT'),
            ],
            defaultUA: 'ua',
          ),
        );

    test('rewrites the user\'s rules, never the profile\'s', () async {
      final config = await build(onDemand: true);
      expect(config['rules'], [
        'RULE-SET,geosite-google,Exit',
        'RULE-SET,geoip-ru,DIRECT,no-resolve',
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

    test('off: the rules read the geo databases', () async {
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
