import 'dart:convert';
import 'dart:io';

import 'package:flint/common/accepted.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/migration.dart';
import 'package:flint/common/preferences.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('isSupportedBackupConfig', () {
    test('takes a backup of any Flint release', () {
      for (final version in [oldestSupportedVersion, preferencesVersion]) {
        expect(isSupportedBackupConfig({'version': version}), isTrue);
      }
    });

    test('refuses a FlClash backup: no version, 0 or 1', () {
      for (final version in [null, 0, 1, '2']) {
        expect(
          isSupportedBackupConfig({'version': ?version}),
          isFalse,
          reason: 'version $version',
        );
      }
    });
  });

  group('migrateLegacyAccent', () {
    Map<String, Object?> config(int? accent, [List<int>? colors]) => {
      'themeProps': {'primaryColor': accent, 'primaryColors': ?colors},
    };

    Map<Object?, Object?> theme(Map<String, Object?> map) =>
        map['themeProps']! as Map<Object?, Object?>;

    test('moves the old default accent and swatch to coral', () {
      final map = config(legacyDefaultPrimaryColor, [
        0xFF795548,
        legacyDefaultPrimaryColor,
      ]);
      migrateLegacyAccent(map);
      expect(theme(map)['primaryColor'], defaultPrimaryColor);
      expect(theme(map)['primaryColors'], [0xFF795548, defaultPrimaryColor]);
    });

    test('keeps a picked accent and the wallpaper colour', () {
      final picked = config(0xFF03A9F4);
      migrateLegacyAccent(picked);
      expect(theme(picked)['primaryColor'], 0xFF03A9F4);

      final wallpaper = config(null);
      migrateLegacyAccent(wallpaper);
      expect(theme(wallpaper)['primaryColor'], isNull);
    });

    test('does not repeat coral in the swatches', () {
      final map = config(legacyDefaultPrimaryColor, [
        defaultPrimaryColor,
        legacyDefaultPrimaryColor,
      ]);
      migrateLegacyAccent(map);
      expect(theme(map)['primaryColors'], [defaultPrimaryColor]);
    });

    test('a backup written before version 3 gets it, a newer one does not', () {
      final old = {'version': 2, ...config(legacyDefaultPrimaryColor)};
      migrateBackupConfig(old);
      expect(theme(old)['primaryColor'], defaultPrimaryColor);

      final fresh = {'version': 3, ...config(legacyDefaultPrimaryColor)};
      migrateBackupConfig(fresh);
      expect(theme(fresh)['primaryColor'], legacyDefaultPrimaryColor);
    });
  });

  group('moveStoredAccessControl', () {
    late Map<int, String> files;
    late List<int> cleared;

    setUp(() {
      files = {};
      cleared = [];
    });

    Future<void> move(
      List<StoredAccessControl> stored, {
      int? crashAfterWrite,
    }) => moveStoredAccessControl(
      stored,
      // As at a launch.
      passByFailures: true,
      readProfile: (id) async => files[id],
      writeProfile: (id, yaml) async {
        files[id] = yaml;
        if (id == crashAfterWrite) {
          throw const FileSystemException('power loss');
        }
      },
      clear: (id, {required edited}) async => cleared.add(id),
    );

    AccessControlProps? resolved(int id) =>
        aclFromTunYaml(Map<String, dynamic>.from(loadYaml(files[id]!) as Map));

    test('an app set that was on becomes the file\'s whitelist, over the '
        'lists the file had', () async {
      files[1] =
          'tun:\n  enable: true\n  exclude-package:\n    - org.example.old\n'
          'rules:\n  - MATCH,DIRECT\n';
      await move([
        (
          profileId: 1,
          acl: const AccessControlProps(
            enable: true,
            mode: AccessControlMode.acceptSelected,
            acceptList: ['org.example.bank', 'org.example.maps'],
          ),
        ),
      ]);
      final acl = resolved(1)!;
      expect(acl.mode, AccessControlMode.acceptSelected);
      expect(acl.acceptList, ['org.example.bank', 'org.example.maps']);
      expect(ProfileRulesDocument(files[1]!).excludedPackages, isEmpty);
      expect(files[1], contains('MATCH,DIRECT'));
      expect(cleared, [1]);
    });

    test('a blacklist that was on becomes tun.exclude-package', () async {
      files[2] = 'tun:\n  include-package:\n    - org.example.old\n';
      await move([
        (
          profileId: 2,
          acl: const AccessControlProps(
            enable: true,
            rejectList: ['org.example.bank'],
          ),
        ),
      ]);
      final acl = resolved(2)!;
      expect(acl.mode, AccessControlMode.rejectSelected);
      expect(acl.rejectList, ['org.example.bank']);
      expect(ProfileRulesDocument(files[2]!).includedPackages, isEmpty);
    });

    test('a whitelist with no apps keeps only Flint in the tunnel', () async {
      files[3] = 'mode: rule\n';
      await move([
        (
          profileId: 3,
          acl: const AccessControlProps(
            enable: true,
            mode: AccessControlMode.acceptSelected,
          ),
        ),
      ]);
      expect(resolved(3)!.acceptList, [runningPackageName]);
    });

    test('an empty blacklist tunnels every app, as it did', () async {
      files[4] = 'tun:\n  exclude-package:\n    - org.example.old\n';
      await move([(profileId: 4, acl: const AccessControlProps(enable: true))]);
      expect(resolved(4), isNull);
    });

    test('a set that was off leaves the file and is cleared', () async {
      const text = 'tun:\n  exclude-package:\n    - org.example.kept\n';
      files[5] = text;
      await move([
        (
          profileId: 5,
          acl: const AccessControlProps(acceptList: ['org.example.ignored']),
        ),
      ]);
      expect(files[5], text);
      expect(cleared, [5]);
    });

    test(
      'a profile whose file is missing keeps its set for a later try',
      () async {
        await move([
          (profileId: 6, acl: const AccessControlProps(enable: true)),
        ]);
        expect(files, isEmpty);
        expect(cleared, isEmpty);
      },
    );

    test('a crash between the file and the clear moves the set again to the '
        'same file', () async {
      files[1] = 'tun:\n  enable: true\nrules:\n  - MATCH,DIRECT\n';
      const stored = (
        profileId: 1,
        acl: AccessControlProps(
          enable: true,
          mode: AccessControlMode.acceptSelected,
          acceptList: ['org.example.bank'],
        ),
      );
      // The launch goes on; the set stays for the next one.
      await move(const [stored], crashAfterWrite: 1);
      expect(cleared, isEmpty);
      final first = files[1];

      await move(const [stored]);
      expect(files[1], first);
      expect(cleared, [1]);
    });

    test('a profile file that does not read is passed by and kept for the '
        'next launch, the others moved', () async {
      final dir = await Directory.systemTemp.createTemp('unreadable');
      addTearDown(() => dir.delete(recursive: true));
      // Not UTF-8.
      final broken = File(join(dir.path, '1.yaml'))
        ..writeAsBytesSync([0xff, 0xfe, 0x00, 0xc3]);
      files[2] = 'rules:\n  - MATCH,DIRECT\n';
      final lines = <String>[];
      commonPrint.attach((text, _) => lines.add(text));
      addTearDown(() => commonPrint.attach(null));
      const acl = AccessControlProps(
        enable: true,
        mode: AccessControlMode.acceptSelected,
        acceptList: ['org.example.bank'],
      );

      await moveStoredAccessControl(
        const [(profileId: 1, acl: acl), (profileId: 2, acl: acl)],
        passByFailures: true,
        readProfile: (id) async => id == 1 ? broken.readAsString() : files[id],
        writeProfile: (id, yaml) async => files[id] = yaml,
        clear: (id, {required edited}) async => cleared.add(id),
      );

      expect(cleared, [2]);
      expect(resolved(2)!.acceptList, ['org.example.bank']);
      expect(broken.readAsBytesSync(), [0xff, 0xfe, 0x00, 0xc3]);
      expect(lines.single, startsWith('app set of profile 1 not moved'));
    });

    group('a profile whose tun the editor will not change (an anchor)', () {
      const acl = AccessControlProps(
        enable: true,
        mode: AccessControlMode.acceptSelected,
        acceptList: ['org.example.bank'],
      );
      setUp(
        () => files[1] =
            'apps: &apps\n  - org.example.a\ntun:\n  include-package: *apps\n'
            'rules:\n  - MATCH,DIRECT\n',
      );

      test('at a launch, is passed by and its set kept for the next', () async {
        await move(const [(profileId: 1, acl: acl)]);
        expect(cleared, isEmpty);
      });

      test('elsewhere (a restore), stops the move with its set kept', () async {
        await expectLater(
          moveStoredAccessControl(
            const [(profileId: 1, acl: acl)],
            readProfile: (id) async => files[id],
            writeProfile: (id, yaml) async => files[id] = yaml,
            clear: (id, {required edited}) async => cleared.add(id),
          ),
          throwsA(isA<Exception>()),
        );
        expect(cleared, isEmpty);
      });
    });

    test('a file put in place whole or not at all: a failed write leaves the '
        'one there', () async {
      final dir = await Directory.systemTemp.createTemp('atomic');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(join(dir.path, '1.yaml'))..writeAsStringSync('old');
      await file.writeAtomically('new');
      expect(file.readAsStringSync(), 'new');
      // A rename that cannot happen (the target is a directory) leaves the
      // target and no temporary file.
      final blocked = Directory(join(dir.path, '2.yaml'))..createSync();
      await expectLater(
        File(blocked.path).writeAtomically('x'),
        throwsA(isA<FileSystemException>()),
      );
      expect(dir.listSync().map((e) => basename(e.path)).toSet(), {
        '1.yaml',
        '2.yaml',
      });
    });
  });

  group('migrateStoredConfig', () {
    late SharedPreferences store;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      store = (await preferences.sharedPreferencesCompleter.future)!;
    });

    setUp(() async => store.clear());

    test('seeds once, from a version before 4', () async {
      await store.setInt('version', 3);
      await store.setInt('appliedProfileId', 7);
      await store.setString('tunnelAccessControl', '{"enable":false}');
      var seeds = 0;
      Future<void> seed() async => seeds++;

      await migrateStoredConfig({}, seedAccepted: seed);
      expect(seeds, 1);
      expect(store.getInt('version'), preferencesVersion);
      // The Android side's own state left these preferences for its files.
      expect(store.containsKey('appliedProfileId'), isFalse);
      expect(store.containsKey('tunnelAccessControl'), isFalse);

      await migrateStoredConfig({}, seedAccepted: seed);
      expect(seeds, 1);
    });

    test('the first snapshot is seeded from what older builds kept, before '
        'it goes', () async {
      await store.setInt('version', 3);
      await store.setInt('appliedProfileId', 7);
      AcceptedSnapshot? seeded;
      await migrateStoredConfig(
        {},
        seedAccepted: () async {
          final legacy = await preferences.legacyStartState();
          expect(legacy.appliedProfileId, 7);
          seeded = legacyAcceptedSnapshot(
            sharedState: _legacySharedState,
            appliedProfileId: legacy.appliedProfileId,
            revisionOf: (id) => id == 7 ? 1700 : null,
          );
        },
      );
      expect(seeded?.profileId, 7);
      expect(seeded?.revision, 1700);
      expect(store.containsKey('appliedProfileId'), isFalse);
    });

    test('a seed that fails is tried again at the next launch', () async {
      await store.setInt('version', 3);
      await store.setInt('appliedProfileId', 7);
      await expectLater(
        migrateStoredConfig(
          {},
          seedAccepted: () async => throw const FileSystemException(),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(store.getInt('version'), 3);
    });

    test(
      'repairs pasted links\' profiles once, from a version before 5',
      () async {
        await store.setInt('version', 4);
        var repairs = 0;
        Future<bool> repair() async {
          repairs++;
          return true;
        }

        await migrateStoredConfig({}, repairProfiles: repair);
        expect(repairs, 1);
        expect(store.getInt('version'), preferencesVersion);

        await migrateStoredConfig({}, repairProfiles: repair);
        expect(repairs, 1);
      },
    );

    test('a repair that fails does not stop the launch and is tried '
        'again at the next', () async {
      await store.setInt('version', 4);
      final config = await migrateStoredConfig(
        {},
        repairProfiles: () async => throw const FileSystemException(),
      );
      expect(config, isA<Config>());
      expect(store.getInt('version'), 4);
    });

    test('a repair that left a profile unread is tried again at the next '
        'launch', () async {
      await store.setInt('version', 4);
      var repairs = 0;
      Future<bool> repair() async => ++repairs > 1;

      await migrateStoredConfig({}, repairProfiles: repair);
      expect(store.getInt('version'), 4);

      await migrateStoredConfig({}, repairProfiles: repair);
      expect(repairs, 2);
      expect(store.getInt('version'), preferencesVersion);
    });
  });

  group('legacyAcceptedSnapshot', () {
    test('takes the shared state older builds saved, whole', () {
      final snapshot = legacyAcceptedSnapshot(
        sharedState: _legacySharedState,
        appliedProfileId: 7,
        revisionOf: (_) => 1700,
      )!;
      expect(snapshot.profileName, 'Mobile');
      expect(snapshot.selectedMap, {'VPN': 'mobile'});
      expect(snapshot.testUrl, 'https://check.example');
      expect(snapshot.vpnOptions?.accessControlProps.acceptList, [
        'org.example.bank',
      ]);
    });

    test('a state that does not read is logged', () {
      final logged = <String>[];
      commonPrint.attach((text, level) {
        if (level == LogLevel.warning) logged.add(text);
      });
      addTearDown(() => commonPrint.attach(null));
      legacyAcceptedSnapshot(
        sharedState: '{"broken": ',
        appliedProfileId: 7,
        revisionOf: (_) => null,
      );
      expect(logged.single, startsWith('legacy shared state unreadable'));
    });

    test('nothing to seed without VPN options or a state that reads', () {
      for (final state in [null, '{"broken": ', '{"currentProfileName":"x"}']) {
        expect(
          legacyAcceptedSnapshot(
            sharedState: state,
            appliedProfileId: 7,
            revisionOf: (_) => null,
          ),
          isNull,
          reason: state,
        );
      }
    });
  });

  test('the global app filter leaves the stored config', () {
    final config = Config.realFromJson({
      'vpnProps': {
        'ipv6': true,
        'accessControlProps': {
          'enable': true,
          'acceptList': ['org.example'],
        },
      },
    });
    final vpn = json.decode(json.encode(config.toJson()))['vpnProps'] as Map;
    expect(vpn['ipv6'], isTrue);
    expect(vpn.containsKey('accessControlProps'), isFalse);
  });
}

// The shared state a build before version 4 saved, VPN options and all.
const _legacySharedState = '''
{"stopTip":"Stopping","startTip":"Starting","currentProfileName":"Mobile",
 "stopText":"Stop","setupParams":{"selected-map":{"VPN":"mobile"},
  "test-url":"https://check.example"},
 "vpnOptions":{"enable":true,"port":7890,"ipv6":false,"dnsHijacking":true,
  "accessControlProps":{"enable":true,"mode":"acceptSelected",
   "acceptList":["org.example.bank"]},
  "allowBypass":false,"systemProxy":false,"bypassDomain":[],"stack":"mixed"}}
''';
