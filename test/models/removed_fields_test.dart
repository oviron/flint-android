import 'dart:convert';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// Preferences and backups written by earlier releases still carry fields
// that are gone: desktop hotkeys, the transparent proxy ports, the system
// proxy and DNS switches of the network settings, and the sort and filters
// of the old apps screen.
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

// An app set as the old apps screen saved it, as a database row before
// schema v13 still holds it.
const _oldAppSet = {
  'enable': true,
  'mode': 'acceptSelected',
  'acceptList': ['org.example.bank'],
  'rejectList': ['org.example.game'],
  'sort': 'name',
  'isFilterSystemApp': false,
  'isFilterNonInternetApp': true,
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

  test('an app set of the old apps screen reads its apps and mode', () {
    final acl = AccessControlProps.fromJson(_oldAppSet);

    expect(acl.enable, isTrue);
    expect(acl.mode, AccessControlMode.acceptSelected);
    expect(acl.acceptList, ['org.example.bank']);
    expect(acl.rejectList, ['org.example.game']);
    expect(jsonDecode(jsonEncode(acl)), {
      'enable': true,
      'mode': 'acceptSelected',
      'acceptList': ['org.example.bank'],
      'rejectList': ['org.example.game'],
    });
  });
}
