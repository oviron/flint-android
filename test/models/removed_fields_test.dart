import 'dart:convert';

import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// Preferences and backups written by earlier releases still carry fields
// that are gone: desktop hotkeys, the transparent proxy ports, and the system
// proxy and DNS switches of the network settings.
Map<String, Object?> _savedByEarlierRelease() => {
  'version': 3,
  'currentProfileId': 7,
  'overrideDns': true,
  'hotKeyActions': [
    {
      'action': 'start',
      'key': 4294969871,
      'modifiers': ['control', 'shift'],
    },
  ],
  'themeProps': {'primaryColor': 0xFFFF9A69},
  'patchClashConfig': {
    'mixed-port': 7891,
    'redir-port': 7892,
    'tproxy-port': 7893,
  },
  'networkProps': {
    'systemProxy': true,
    'bypassDomain': ['localhost'],
    'routeMode': 'config',
    'autoSetSystemDns': true,
    'appendSystemDns': true,
  },
};

void main() {
  test('a config with removed fields still loads', () {
    final config = Config.realFromJson(_savedByEarlierRelease());

    expect(config.currentProfileId, 7);
    expect(config.overrideDns, isTrue);
    expect(config.patchClashConfig.mixedPort, 7891);
    expect(config.networkProps.appendSystemDns, isTrue);
    expect(config.networkProps.bypassDomain, ['localhost']);
  });

  test('saving it again leaves the removed fields out', () {
    final config = Config.realFromJson(_savedByEarlierRelease());
    final saved = jsonDecode(jsonEncode(config)) as Map<String, Object?>;
    final patch = saved['patchClashConfig']! as Map<String, Object?>;

    expect(saved.containsKey('hotKeyActions'), isFalse);
    expect(patch.containsKey('redir-port'), isFalse);
    expect(patch.containsKey('tproxy-port'), isFalse);
    final network = saved['networkProps']! as Map<String, Object?>;
    expect(network.containsKey('systemProxy'), isFalse);
    expect(network.containsKey('autoSetSystemDns'), isFalse);
    expect(network['appendSystemDns'], isTrue);
  });
}
