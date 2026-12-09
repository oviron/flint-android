import 'package:flint/common/task.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Map<String, dynamic>> _build(
  Map<String, dynamic> rawConfig, {
  bool appendSystemDns = false,
  ClashConfig realPatchConfig = defaultClashConfig,
  GeoUpdateInterval geoUpdateInterval = GeoUpdateInterval.off,
  bool overrideDns = false,
}) {
  return makeRealProfileTask(
    MakeRealProfileState(
      profilesPath: '/profiles',
      rawConfig: rawConfig,
      realPatchConfig: realPatchConfig,
      overrideDns: overrideDns,
      appendSystemDns: appendSystemDns,
      addedRules: const [],
      defaultUA: 'ua',
      geoUpdateInterval: geoUpdateInterval,
    ),
  );
}

void main() {
  group('geox-url', () {
    // What the core's RawConfig carries: mihomo's address for every database.
    const coreDefaults = {
      'geox-url': {
        'geoip': 'https://core.example/geoip.dat',
        'mmdb': 'https://core.example/geoip.metadb',
        'asn': 'https://core.example/asn.mmdb',
        'geosite': 'https://core.example/geosite.dat',
      },
    };

    test('a profile without it gets the app\'s addresses', () async {
      final config = await _build(
        dropCoreDefaults(coreDefaults, 'mode: rule\n'),
      );
      expect(config['geox-url'], defaultGeoXUrl.toJson());
    });

    test('an address the profile gives wins, field by field', () async {
      const yaml = '''
geox-url:
  mmdb: https://profile.example/country.mmdb
  geosite: ""
''';
      final config = await _build(
        dropCoreDefaults({
          'geox-url': {
            ...coreDefaults['geox-url']!,
            'mmdb': 'https://profile.example/country.mmdb',
            'geosite': '',
          },
        }, yaml),
      );
      expect(config['geox-url'], {
        ...defaultGeoXUrl.toJson(),
        'mmdb': 'https://profile.example/country.mmdb',
      });
    });
  });

  group('keys the core fills in when the profile leaves them out', () {
    const coreDefaults = {
      'find-process-mode': 'strict',
      'global-ua': 'clash.meta/1.10.0',
    };
    final patch = defaultClashConfig.copyWith(
      findProcessMode: FindProcessMode.always,
    );

    test('give way to the app settings', () async {
      final config = await _build(
        dropCoreDefaults(coreDefaults, 'mode: rule\nproxies: []\n'),
        realPatchConfig: patch,
      );

      expect(config['find-process-mode'], 'always');
      expect(config['global-ua'], 'ua');
    });

    test('stay when the profile sets them', () async {
      const yaml = '''
mode: rule
find-process-mode: strict
"global-ua": clash.meta/1.10.0
''';
      final config = await _build(
        dropCoreDefaults(coreDefaults, yaml),
        realPatchConfig: patch,
      );

      expect(config['find-process-mode'], 'strict');
      expect(config['global-ua'], 'clash.meta/1.10.0');
    });

    test('a byte-order mark or CRLF line ends do not hide a key', () async {
      for (final yaml in [
        '\uFEFFfind-process-mode: strict\r\nmode: rule\r\n',
        'mode: rule\r\nfind-process-mode: strict\r\n',
      ]) {
        final config = await _build(
          dropCoreDefaults(coreDefaults, yaml),
          realPatchConfig: patch,
        );
        expect(config['find-process-mode'], 'strict');
      }
    });

    test('a commented-out key does not count', () async {
      final config = await _build(
        dropCoreDefaults(coreDefaults, '# find-process-mode: strict\n'),
        realPatchConfig: patch,
      );

      expect(config['find-process-mode'], 'always');
    });

    test('a nested key of the same name does not count', () async {
      const yaml = '''
tun:
  find-process-mode: off
''';
      final config = await _build(
        dropCoreDefaults(coreDefaults, yaml),
        realPatchConfig: patch,
      );

      expect(config['find-process-mode'], 'always');
    });
  });

  test('a DNS mode the core does not take is sent as fake-ip', () async {
    final config = await _build(
      {'mode': 'rule'},
      realPatchConfig: defaultClashConfig.copyWith(
        dns: defaultDns.copyWith(enhancedMode: DnsMode.hosts),
      ),
    );
    expect((config['dns'] as Map)['enhanced-mode'], 'fake-ip');
  });

  group('an emptied DNS server list', () {
    final profileDns = {
      'dns': {
        'enable': true,
        'nameserver': ['https://profile.example/dns-query'],
        'default-nameserver': ['192.0.2.53'],
      },
    };

    test('a partial override keeps the profile\'s list', () async {
      final config = await _build(
        profileDns,
        overrideDns: true,
        realPatchConfig: defaultClashConfig.copyWith(
          dns: defaultDns.copyWith(defaultNameserver: const []),
          dnsOverrideKeys: {'default-nameserver', 'nameserver'},
        ),
      );
      final dns = config['dns'] as Map;
      expect(dns['default-nameserver'], ['192.0.2.53']);
      expect(dns['nameserver'], defaultDns.nameserver);
    });

    test('a full override falls back to Flint\'s default', () async {
      final config = await _build(
        profileDns,
        overrideDns: true,
        realPatchConfig: defaultClashConfig.copyWith(
          dns: defaultDns.copyWith(nameserver: const []),
          dnsOverrideKeys: {...allDnsKeys},
        ),
      );
      expect((config['dns'] as Map)['nameserver'], defaultDns.nameserver);
    });

    test('a profile without DNS never gets an empty list', () async {
      final config = await _build(
        {'mode': 'rule'},
        realPatchConfig: defaultClashConfig.copyWith(
          dns: defaultDns.copyWith(nameserver: const []),
        ),
      );
      expect((config['dns'] as Map)['nameserver'], [
        ...defaultDns.nameserver,
        'system://',
      ]);
    });
  });

  group('sniffer patch', () {
    final replace = ClashConfig.fromJson({
      'sniffer': {
        'policy': 'replace',
        'config': {
          'override-destination': false,
          'parse-pure-ip': false,
          'force-dns-mapping': false,
          'skip-domain': ['+.example'],
          'skip-dst-address': ['192.0.2.0/24'],
          'sniff': {
            'HTTP': {
              'ports': [81, '8000-8100'],
              'override-destination': true,
            },
          },
        },
      },
    });

    test('injects defaults when the source YAML omits sniffer', () async {
      final config = await _build(
        dropCoreDefaults({
          'sniffer': {'enable': false},
        }, '# sniffer: {}\nmode: rule\n'),
      );

      final sniffer = config['sniffer'] as Map<String, dynamic>;
      expect(sniffer['enable'], isTrue);
      expect(sniffer['sniff'], {
        'HTTP': {
          'ports': ['80', '8080-8880'],
          'override-destination': true,
        },
        'TLS': {
          'ports': ['443', '8443'],
        },
        'QUIC': {
          'ports': ['443', '8443'],
        },
      });
    });

    test(
      'keepProfile preserves an explicit sniffer and normalizes ports',
      () async {
        final config = await _build(
          dropCoreDefaults(
            {
              'sniffer': {
                'enable': false,
                'sniff': {
                  'TLS': {
                    'ports': [443, '8443'],
                  },
                },
              },
            },
            '{"sniffer": {enable: false, sniff: {TLS: {ports: [443, 8443]}}}}',
          ),
        );

        expect(config['sniffer'], {
          'enable': false,
          'sniff': {
            'TLS': {
              'ports': ['443', '8443'],
            },
          },
        });
      },
    );

    test(
      'replace sends the saved sniffer settings in place of the profile',
      () async {
        final config = await _build({
          'sniffer': {
            'enable': false,
            'skip-domain': ['+.profile.example'],
          },
        }, realPatchConfig: replace);

        final sniffer = config['sniffer'] as Map<String, dynamic>;
        expect(sniffer['enable'], isTrue);
        expect(sniffer['override-destination'], isFalse);
        expect(sniffer['parse-pure-ip'], isFalse);
        expect(sniffer['force-dns-mapping'], isFalse);
        expect(sniffer['skip-domain'], ['+.example']);
        expect(sniffer['skip-dst-address'], ['192.0.2.0/24']);
        expect(sniffer['sniff'], {
          'HTTP': {
            'ports': ['81', '8000-8100'],
            'override-destination': true,
          },
        });
        expect(sniffer, isNot(contains('policy')));
      },
    );

    test('a protocol switched off does not reach the core', () async {
      final config = await _build(
        {'mode': 'rule'},
        realPatchConfig: ClashConfig.fromJson({
          'sniffer': {
            'policy': 'replace',
            'off-protocols': ['QUIC'],
          },
        }),
      );
      final sniff = (config['sniffer'] as Map<String, dynamic>)['sniff'] as Map;
      expect(sniff.keys, unorderedEquals(['HTTP', 'TLS']));
    });

    test('disabled leaves a present or absent profile sniffer alone', () async {
      final disabled = ClashConfig.fromJson({
        'sniffer': {
          'policy': 'replace',
          'config': {'enable': false},
        },
      });
      final config = await _build(
        dropCoreDefaults({
          'sniffer': {'enable': false},
        }, 'mode: rule\n'),
        realPatchConfig: disabled,
      );
      expect(config, isNot(contains('sniffer')));

      final present = await _build({
        'sniffer': {
          'enable': true,
          'skip-domain': ['+.profile.example'],
        },
      }, realPatchConfig: disabled);
      expect(present['sniffer'], {
        'enable': true,
        'skip-domain': ['+.profile.example'],
      });
    });
  });

  test('mips is left out of the config an older core would refuse', () async {
    final config = await _build({
      'tun': <String, dynamic>{'stack': 'mips'},
    }, realPatchConfig: defaultClashConfig.copyWith.tun(stack: TunStack.mips));

    expect((config['tun'] as Map).containsKey('stack'), isFalse);
  });

  test('another stack is written for the core', () async {
    final config = await _build(
      {},
      realPatchConfig: defaultClashConfig.copyWith.tun(stack: TunStack.gvisor),
    );

    expect(config['tun']['stack'], 'gvisor');
  });

  group('a mistyped field from a subscription or script', () {
    test('tun that is not a map is replaced', () async {
      final config = await _build({'tun': true});

      expect(config['tun'], isA<Map<dynamic, dynamic>>());
      expect(config['tun']['stack'], defaultClashConfig.tun.stack.name);
    });

    test('profile and hosts that are not maps are replaced', () async {
      final config = await _build({
        'profile': 'yes',
        'hosts': ['a.example'],
      });

      expect(config['profile'], {'store-selected': false});
      expect(config['hosts'], isA<Map<dynamic, dynamic>>());
    });

    test('sniffer shapes that are not maps are left alone', () async {
      for (final sniffer in [
        true,
        {'sniff': 'HTTP'},
        {
          'sniff': ['HTTP'],
        },
      ]) {
        final config = await _build({'sniffer': sniffer});
        expect(config['sniffer'], sniffer);
      }
    });

    test('sniff ports are still normalized next to a bad entry', () async {
      final config = await _build({
        'sniffer': {
          'sniff': {
            'HTTP': 'bad',
            'TLS': {
              'ports': [443, '8443'],
            },
          },
        },
      });

      expect(config['sniffer']['sniff'], {
        'HTTP': 'bad',
        'TLS': {
          'ports': ['443', '8443'],
        },
      });
    });

    test('providers that are not maps are skipped', () async {
      final config = await _build({
        'proxy-providers': ['a'],
        'rule-providers': {
          'bad': 'oops',
          'numeric-url': {'type': 'http', 'url': 42},
        },
      });

      expect(config['proxy-providers'], ['a']);
      expect(config['rule-providers'], {
        'bad': 'oops',
        'numeric-url': {'type': 'http', 'url': 42, 'proxy': 'DIRECT'},
      });
    });

    test('dns that is not a map falls back to the app DNS', () async {
      final config = await _build({'dns': true});

      expect(config['dns'], isA<Map<dynamic, dynamic>>());
      expect(config['dns']['proxy-server-nameserver'], contains('system://'));
    });

    test('nameserver lists keep only their string entries', () async {
      final config = await _build({
        'dns': {
          'enable': true,
          'proxy-server-nameserver': '8.8.8.8',
          'nameserver': [1, 'tls://1.1.1.1'],
        },
      }, appendSystemDns: true);

      expect(config['dns']['proxy-server-nameserver'], ['system://']);
      expect(config['dns']['nameserver'], ['tls://1.1.1.1', 'system://']);
    });

    test('rules keep only their string entries', () async {
      final scalar = await _build({'rules': 'MATCH,DIRECT'});
      expect(scalar['rules'], ['IN-TYPE,INNER,DIRECT']);

      final mixed = await _build({
        'rules': [
          'MATCH,DIRECT',
          42,
          {'x': 1},
        ],
      });
      expect(mixed['rules'], ['IN-TYPE,INNER,DIRECT', 'MATCH,DIRECT']);
    });
  });

  group('the Geo update schedule', () {
    const coreDefaults = {'geo-auto-update': false, 'geo-update-interval': 24};

    test(
      'reaches the core so the databases stay fresh while app is closed',
      () async {
        final config = await _build(
          dropCoreDefaults(coreDefaults, 'mode: rule\n'),
          geoUpdateInterval: GeoUpdateInterval.weekly,
        );

        expect(config['geo-auto-update'], isTrue);
        expect(config['geo-update-interval'], 168);
      },
    );

    test('leaves no interval behind when it is off', () async {
      final config = await _build(
        dropCoreDefaults(coreDefaults, 'mode: rule\n'),
      );

      expect(config['geo-auto-update'], isFalse);
      expect(config.containsKey('geo-update-interval'), isFalse);
    });

    test('gives way to a profile that schedules it itself', () async {
      const yaml = 'geo-auto-update: true\ngeo-update-interval: 12\n';
      final config = await _build(
        dropCoreDefaults({
          'geo-auto-update': true,
          'geo-update-interval': 12,
        }, yaml),
        geoUpdateInterval: GeoUpdateInterval.off,
      );

      expect(config['geo-auto-update'], isTrue);
      expect(config['geo-update-interval'], 12);
    });
  });

  group('the TLS fingerprint', () {
    Map<String, dynamic> node(String type, [Map<String, dynamic>? more]) => {
      'name': type,
      'type': type,
      'server': 's.example',
      'port': 443,
      ...?more,
    };

    test('goes on each TLS node, not to the key the core dropped', () async {
      final config = await _build({
        'proxies': [
          node('vless', {'tls': true}),
          node('vmess'),
          node('trojan', {'client-fingerprint': 'firefox'}),
          node('ss'),
        ],
      });
      expect(config.containsKey('global-client-fingerprint'), isFalse);
      final fps = [
        for (final p in config['proxies'] as List) p['client-fingerprint'],
      ];
      expect(fps, ['chrome', null, 'firefox', null]);
    });

    test("a profile's own global fingerprint becomes the nodes'", () async {
      final config = await _build({
        'global-client-fingerprint': 'safari',
        'proxies': [
          node('trojan'),
          node('vless', {
            'reality-opts': {'public-key': 'k'},
          }),
        ],
      });
      expect(config.containsKey('global-client-fingerprint'), isFalse);
      expect(
        [for (final p in config['proxies'] as List) p['client-fingerprint']],
        ['safari', 'safari'],
      );
    });
  });

  test('a profile\'s transparent proxy ports never reach the core', () async {
    final config = await _build({
      'mode': 'rule',
      'redir-port': 7892,
      'tproxy-port': 7893,
    });

    expect(config.containsKey('redir-port'), isFalse);
    expect(config.containsKey('tproxy-port'), isFalse);
  });
}
