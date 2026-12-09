import 'dart:convert';

import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('old stored patch config defaults to enabled and keepProfile', () {
    final config = Config.fromJson({
      'patchClashConfig': {'mixed-port': 7891},
    });
    final saved = jsonDecode(jsonEncode(config)) as Map<String, dynamic>;
    final patch = saved['patchClashConfig'] as Map<String, dynamic>;

    expect(patch['mixed-port'], 7891);
    expect(patch['dns-override-keys'], unorderedEquals(allDnsKeys));
    expect(patch['sniffer']['policy'], 'keepProfile');
    expect(patch['sniffer']['config']['enable'], isTrue);
  });

  test('saved sniffer settings survive a JSON round trip', () {
    const settings = SnifferSettings(
      policy: SnifferPolicy.replace,
      config: Sniffer(
        enable: false,
        sniff: {
          'QUIC': SnifferConfig(ports: ['8443', '9000-9100']),
        },
        overrideDest: false,
        parsePureIp: false,
        forceDnsMapping: false,
        skipDomain: ['+.example'],
        skipDstAddress: ['192.0.2.0/24'],
      ),
    );
    final config = Config(
      themeProps: defaultThemeProps,
      patchClashConfig: defaultClashConfig.copyWith(sniffer: settings),
    );

    final saved = jsonDecode(jsonEncode(config)) as Map<String, dynamic>;

    expect(Config.fromJson(saved).patchClashConfig.sniffer, settings);
  });
}
