import 'dart:convert';
import 'dart:io';

import 'package:flint/common/accepted.dart';
import 'package:flint/common/preferences.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

VpnOptions _options({
  List<String> apps = const ['org.example.bank'],
  int port = 7890,
  bool ipv6 = false,
}) => VpnOptions(
  enable: true,
  port: port,
  ipv6: ipv6,
  dnsHijacking: true,
  accessControlProps: AccessControlProps(
    enable: true,
    mode: AccessControlMode.acceptSelected,
    acceptList: apps,
  ),
  allowBypass: false,
  systemProxy: false,
  bypassDomain: const [],
  stack: 'mixed',
);

// The warnings the app logs from here on.
List<String> loggedWarnings() {
  final logged = <String>[];
  commonPrint.attach((text, level) {
    if (level == LogLevel.warning) logged.add(text);
  });
  addTearDown(() => commonPrint.attach(null));
  return logged;
}

void main() {
  late Directory home;

  setUp(() async => home = await Directory.systemTemp.createTemp('accepted'));
  tearDown(() => home.delete(recursive: true));

  final snapshot = AcceptedSnapshot(
    profileId: 7,
    revision: 1700,
    profileName: 'Mobile',
    selectedMap: const {'VPN': 'mobile'},
    testUrl: 'https://check.example',
    vpnOptions: _options(),
  );

  Future<void> write(String name, String text) =>
      File(join(home.path, name)).writeAsString(text);

  test(
    'the snapshot is read back whole, as the Android side writes it',
    () async {
      // Gson's shape: the enum by its serialized name, no UI-only fields.
      await write(acceptedSnapshotFileName, '''
{"profileId":7,"revision":1700,"profileName":"Mobile",
 "selectedMap":{"VPN":"mobile"},"testUrl":"https://check.example",
 "vpnOptions":{"enable":true,"port":7890,"ipv6":false,"dnsHijacking":true,
  "accessControlProps":{"enable":true,"mode":"acceptSelected",
   "acceptList":["org.example.bank"],"rejectList":[]},
  "allowBypass":false,"systemProxy":false,"bypassDomain":[],"stack":"mixed",
  "routeAddress":[],"mtu":1400}}
''');
      expect(await readAcceptedSnapshot(home.path), snapshot);
      expect(
        AcceptedSnapshot.fromJson(json.decode(json.encode(snapshot))),
        snapshot,
      );
    },
  );

  test(
    'the applied profile is the snapshot\'s while what runs is known',
    () async {
      expect(await readAppliedProfileId(home.path), isNull);
      await write(acceptedSnapshotFileName, json.encode(snapshot));
      expect(await readAppliedProfileId(home.path), 7);

      // The core never answered an apply: the mark names it.
      await write(acceptedUnknownFileName, '42');
      expect(await readAppliedProfileId(home.path), isNull);
      expect(await readAcceptedSnapshot(home.path), snapshot);

      // An apply the core took drops the mark.
      await File(join(home.path, acceptedUnknownFileName)).delete();
      expect(await readAppliedProfileId(home.path), 7);
    },
  );

  test('a snapshot that does not read is none', () async {
    await write(acceptedSnapshotFileName, '{"profileId": ');
    expect(await readAcceptedSnapshot(home.path), isNull);
    expect(await readAppliedProfileId(home.path), isNull);
  });

  test('a snapshot or a tunnel\'s apps that do not read are logged', () async {
    final logged = loggedWarnings();
    await write(acceptedSnapshotFileName, '{"profileId": "seven"}');
    await write(tunnelAppsFileName, '{"enable": "yes"}');
    expect(await readAcceptedSnapshot(home.path), isNull);
    expect(await readTunnelApps(home.path), isNull);
    expect(logged, hasLength(2));
    expect(logged.first, startsWith('accepted snapshot unreadable'));
    expect(logged.last, startsWith('tunnel apps unreadable'));
  });

  test(
    'new settings keep the app set and the port accepted with the config',
    () {
      final next = snapshot.withSettings(
        options: _options(apps: ['org.example.other'], port: 7999, ipv6: true),
        testUrl: 'https://other.example',
      );
      expect(next.vpnOptions!.ipv6, isTrue);
      expect(next.vpnOptions!.accessControlProps.acceptList, [
        'org.example.bank',
      ]);
      expect(next.vpnOptions!.port, 7890);
      expect(next.testUrl, 'https://other.example');
      expect(next.profileId, 7);
      expect(next.selectedMap, {'VPN': 'mobile'});

      // A port the core took goes with the config.
      final moved = snapshot.withSettings(
        options: _options(),
        testUrl: snapshot.testUrl,
        port: 7891,
      );
      expect(moved.vpnOptions!.port, 7891);
      expect(
        snapshot.withSettings(options: _options(), testUrl: snapshot.testUrl),
        snapshot,
      );
    },
  );

  test('picks changed by hand follow the snapshot of their profile and '
      'revision only', () {
    AcceptedSnapshot withPicks(int? profileId, int? revision) =>
        snapshot.withSettings(
          options: _options(),
          testUrl: snapshot.testUrl,
          picks: (
            profileId: profileId,
            revision: revision,
            selectedMap: const {'VPN': 'picked'},
          ),
        );
    expect(withPicks(7, 1700).selectedMap, {'VPN': 'picked'});
    // Another revision of the profile, or another profile, runs other picks.
    expect(withPicks(7, 1800).selectedMap, {'VPN': 'mobile'});
    expect(withPicks(8, 1700).selectedMap, {'VPN': 'mobile'});
  });

  test(
    'the tunnel\'s apps are read from the file the Android side writes',
    () async {
      expect(await readTunnelApps(home.path), isNull);
      await write(
        tunnelAppsFileName,
        '{"enable":true,"mode":"rejectSelected","acceptList":[],'
        '"rejectList":["org.example.bank"]}',
      );
      final apps = await readTunnelApps(home.path);
      expect(apps?.mode, AccessControlMode.rejectSelected);
      expect(apps?.rejectList, ['org.example.bank']);
    },
  );

  test(
    'the app\'s settings are saved without what runs with config.yaml',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final store = (await preferences.sharedPreferencesCompleter.future)!;
      await preferences.saveShareState(
        SharedState(
          stopTip: 'Stopping',
          startTip: 'Starting',
          currentProfileName: 'Mobile',
          stopText: 'Stop',
          locale: 'ru',
          setupParams: const SetupParams(
            selectedMap: {'VPN': 'mobile'},
            testUrl: 'https://check.example',
          ),
          vpnOptions: _options(),
        ),
      );
      final saved = json.decode(store.getString('sharedState')!) as Map;
      expect(saved['locale'], 'ru');
      expect(saved['vpnOptions'], isNull);
      expect(saved['setupParams'], isNull);
    },
  );
}
