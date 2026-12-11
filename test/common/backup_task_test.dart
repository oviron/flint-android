import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'package:drift/native.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/backup_task.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/future.dart';
import 'package:flint/common/migration.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

import '../generated_migrations/schema_v12.dart' as v12;
import '../helpers/quick_start_fixtures.dart';

String _sub(List<String> rules) => jsonEncode({
  'proxy-groups': [
    {
      'name': 'PROXY',
      'type': 'select',
      'proxies': ['DIRECT'],
    },
  ],
  'rule-providers': {
    'ads-2': {'type': 'http', 'url': 'https://lists.test/ads'},
  },
  'sub-rules': {
    'mine': ['RULE-SET,ads-2,REJECT', 'MATCH,PROXY'],
  },
  'rules': rules,
});

void main() {
  // The subscription routes the app; the person left it to the rules.
  final theirs = _sub(['PROCESS-NAME,org.web,DIRECT', 'MATCH,PROXY']);
  final left = _sub(['MATCH,PROXY']);

  late Directory root;
  late String home;
  late int temps;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('backup');
    home = join(root.path, 'home');
    temps = 0;
  });

  tearDown(() => root.delete(recursive: true));

  File profileFile(String home, String name) =>
      File(join(home, 'profiles', name));

  Future<void> writeProfile() async {
    final db = Database(NativeDatabase(File(join(home, 'database.sqlite'))));
    await db.profiles.put(
      const Profile(
        id: 1,
        label: 'p1',
        url: 'https://subs.test/1',
        autoUpdateDuration: Duration(hours: 1),
      ).toCompanion(),
    );
    await db.close();
    await profileFile(home, '1.yaml').writeAsString(left);
    await profileFile(home, originalFileName('1')).create(recursive: true);
    await profileFile(home, originalFileName('1')).writeAsString(theirs);
    await recordReleasedApps(
      profileFile(home, releasedAppsFileName('1')),
      before: theirs,
      after: left,
    );
  }

  Future<String> backUp(
    Iterable<String> fileNames, {
    Map<String, dynamic> configMap = const {'version': preferencesVersion},
  }) async {
    final zip = join(root.path, 'backup.zip');
    await writeBackup(
      zip,
      homeDirPath: home,
      databasePath: join(home, 'database.sqlite'),
      configMap: configMap,
      fileNames: fileNames,
      tempFilePath: () async => join(root.path, 'temp${temps++}'),
    );
    return zip;
  }

  Database openAt(String dir, {String name = 'database.sqlite'}) =>
      Database(NativeDatabase(File(join(dir, name))));

  // Staged, then committed to [to] as the app does.
  Future<MigrationData> restoreTo(String zip, String to) async {
    final staging = join(to, 'restore');
    final data = await stageBackup(
      zip,
      stagingDirPath: staging,
      openDatabase: openAt,
    );
    await Directory(to).create(recursive: true);
    final db = openAt(to);
    try {
      await commitRestore(
        RestoreTarget(
          homeDirPath: to,
          stagingDirPath: staging,
          database: db,
          saveConfig: (_) async {},
          importPreferences: (_) async {},
          sync: (_) async {},
          openStaged: openAt,
        ),
        RestoreJournal(
          override: true,
          fromSibling: false,
          config: null,
          restoredAt: DateTime.utc(2026, 6),
        ),
        hold: SerialQueue(),
      );
    } finally {
      await db.close();
    }
    return data;
  }

  Future<void> restore(String zip, String to) async {
    final data = await restoreTo(zip, to);
    expect(data.profiles.map((item) => item.id), [1]);
  }

  // What the next update of the subscription makes of the restored profile.
  Future<List<String>> update(String home) async {
    final original = profileFile(home, originalFileName('1'));
    final result = reapplyAppRouting(
      previous: await profileFile(home, '1.yaml').readAsString(),
      fresh: theirs,
      original: original.existsSync() ? original.readAsStringSync() : null,
      released: await decodeReleasedApps(
        profileFile(home, releasedAppsFileName('1')),
      ),
    );
    return ProfileRulesDocument(result.content).ruleLines;
  }

  test('an app left to the rules stays so after a restore', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeProfile();
    final zip = await backUp(profileBackupFiles(1));
    final restored = join(root.path, 'restored');

    await restore(zip, restored);

    for (final name in profileBackupFiles(1)) {
      expect(
        profileFile(restored, name).readAsStringSync(),
        profileFile(home, name).readAsStringSync(),
        reason: name,
      );
    }
    final doc = ProfileRulesDocument(
      profileFile(restored, '1.yaml').readAsStringSync(),
    );
    expect(doc.subRules.keys, ['mine']);
    expect(doc.ruleProviders.keys, ['ads-2']);
    expect(await update(restored), ['MATCH,PROXY']);
  });

  test('a backup from before leaves none of the device\'s state', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeProfile();
    final zip = await backUp(['1.yaml']);

    // This device's last download and apps released apply to another file.
    await restore(zip, home);

    expect(profileFile(home, originalFileName('1')).existsSync(), isFalse);
    expect(profileFile(home, releasedAppsFileName('1')).existsSync(), isFalse);
    expect(await update(home), contains('PROCESS-NAME,org.web,DIRECT'));
  });

  test('a backup takes the database as it was at one moment, with the files '
      'of its rows', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeProfile();
    final live = openAt(home);
    final snapshot = join(root.path, 'snapshot.sqlite');

    final files = await snapshotDatabase(live, snapshot);
    // Added after the copy: neither its row nor its file goes in.
    await live.profiles.put(
      const Profile(
        id: 2,
        label: 'p2',
        url: 'https://subs.test/2',
        autoUpdateDuration: Duration(hours: 1),
      ).toCompanion(),
    );
    await live.close();

    expect(files, profileBackupFiles(1));
    expect(await databaseUserVersion(File(snapshot)), databaseSchemaVersion);
    final copy = openAt(dirname(snapshot), name: basename(snapshot));
    expect((await copy.profilesDao.all().get()).map((item) => item.id), [1]);
    await copy.close();
  });

  // A database as schema v12 kept it: profile [id]'s app set in its row.
  Future<void> writeV12Profile(int id, String acl) async {
    final db = v12.DatabaseAtV12(
      NativeDatabase(File(join(home, 'database.sqlite'))),
    );
    await db.customStatement(
      'INSERT INTO profiles (id, label, url, overwrite_type, '
      'auto_update_duration_millis, auto_update, selected_map, '
      'access_control_props) '
      "VALUES ($id, 'p$id', '', 'standard', 3600000, 1, '{}', '$acl')",
    );
    await db.close();
  }

  test('a backup with app sets in its rows brings each into its own file, '
      'in the restore folder before any working file is replaced', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeV12Profile(
      1,
      '{"enable":true,"mode":"rejectSelected","rejectList":["org.example.bank"]}',
    );
    await profileFile(home, '1.yaml').writeAsString('mode: rule\n');
    final zip = await backUp(['1.yaml'], configMap: const {'version': 3});
    final restored = join(root.path, 'restored');

    await restore(zip, restored);

    final doc = ProfileRulesDocument(
      profileFile(restored, '1.yaml').readAsStringSync(),
    );
    expect(doc.excludedPackages, ['org.example.bank']);
  });

  test('an app set whose profile file the backup lacks never goes into a '
      'file of this device', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeV12Profile(
      1,
      '{"enable":true,"mode":"rejectSelected","rejectList":["org.example.bank"]}',
    );
    final zip = await backUp(const [], configMap: const {'version': 3});
    final restored = join(root.path, 'restored');
    await profileFile(restored, '1.yaml').create(recursive: true);
    await profileFile(restored, '1.yaml').writeAsString('mode: rule\n');

    await restoreTo(zip, restored);

    expect(profileFile(restored, '1.yaml').readAsStringSync(), 'mode: rule\n');
  });

  // A local profile from a pasted link as versions before the fix wrote it:
  // Flint alone in the tunnel.
  String flintAlone() => flintAloneFile(quickStartEnvelope());

  Future<void> writeLocalProfile(String text) async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    final db = openAt(home);
    await db.profiles.put(
      const Profile(
        id: 1,
        label: 'p1',
        autoUpdateDuration: Duration(hours: 1),
      ).toCompanion(),
    );
    await db.close();
    await profileFile(home, '1.yaml').writeAsString(text);
  }

  test('a pasted link\'s profile from an older backup lets every app into '
      'the tunnel', () async {
    final text = flintAlone();
    await writeLocalProfile(text);
    final zip = await backUp(['1.yaml'], configMap: const {'version': 4});
    final restored = join(root.path, 'restored');

    await restore(zip, restored);

    final now = profileFile(restored, '1.yaml').readAsStringSync();
    expect(ProfileRulesDocument(now).includedPackages, isEmpty);
    expect(now, text.substring(0, text.indexOf('tun:')));
  });

  test('a backup written since is restored as it is', () async {
    final text = flintAlone();
    await writeLocalProfile(text);
    final zip = await backUp(['1.yaml']);
    final restored = join(root.path, 'restored');

    await restore(zip, restored);

    expect(profileFile(restored, '1.yaml').readAsStringSync(), text);
  });

  test('an empty whitelist an older version kept apart stays the person\'s '
      'choice', () async {
    await Directory(join(home, 'profiles')).create(recursive: true);
    await writeV12Profile(
      1,
      '{"enable":true,"mode":"acceptSelected","acceptList":[]}',
    );
    final text = flintAlone();
    await profileFile(home, '1.yaml').writeAsString(text);
    final zip = await backUp(['1.yaml'], configMap: const {'version': 3});
    final restored = join(root.path, 'restored');

    await restore(zip, restored);

    expect(
      ProfileRulesDocument(
        profileFile(restored, '1.yaml').readAsStringSync(),
      ).includedPackages,
      [runningPackageName],
    );
  });

  group('a backup no Flint release wrote is refused, not half restored', () {
    // In an isolate of its own, as restoreTask runs it: the app's strings
    // are not loaded there.
    // [noRoomAt]: where the device runs out of room (ENOSPC): 'mkdir' of
    // the restore folder, 'unpack' of the archive, or 'write' of a profile.
    Future<MigrationData> restoreApart(String zip, {String? noRoomAt}) {
      final restoreDir = join(root.path, 'restore');
      Database open(String dir) =>
          Database(NativeDatabase(File(join(dir, 'database.sqlite'))));
      Never full(String path) => throw FileSystemException(
        'Cannot write file',
        path,
        const OSError('No space left on device', 28),
      );
      return Isolate.run(
        () => switch (noRoomAt) {
          'mkdir' => stageBackup(
            zip,
            stagingDirPath: restoreDir,
            openDatabase: open,
            createDir: (dir) async => full(dir.path),
          ),
          'unpack' => stageBackup(
            zip,
            stagingDirPath: restoreDir,
            openDatabase: open,
            extract: (_, to) async {
              // Part of it out before the room runs out.
              await File(join(to, 'config.json')).writeAsString('{}');
              full(join(to, 'database.sqlite'));
            },
          ),
          'write' => stageBackup(
            zip,
            stagingDirPath: restoreDir,
            openDatabase: open,
            writeFile: (path, _) async => full(path),
          ),
          _ => stageBackup(zip, stagingDirPath: restoreDir, openDatabase: open),
        },
      );
    }

    final noRoom = throwsA(
      isA<BackupRefusedException>()
          .having((e) => e.reason, 'reason', BackupRefusal.storage)
          .having((e) => e.detail, 'detail', contains('No space')),
    );

    final refused = throwsA(
      isA<BackupRefusedException>().having(
        (e) => e.reason,
        'reason',
        BackupRefusal.unsupported,
      ),
    );

    test('a FlClash config: no version, 0 or 1', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeProfile();
      for (final config in [
        <String, dynamic>{'proxiesStyle': <String, dynamic>{}},
        <String, dynamic>{'version': 0},
        <String, dynamic>{'version': 1},
      ]) {
        final zip = await backUp(['1.yaml'], configMap: config);
        await expectLater(restoreApart(zip), refused, reason: '$config');
      }
    });

    test('a database older than the first Flint schema', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeProfile();
      // user_version, big-endian at offset 60 of the SQLite header.
      final file = File(join(home, 'database.sqlite'));
      final bytes = await file.readAsBytes();
      bytes.setRange(60, 64, [0, 0, 0, oldestDatabaseSchemaVersion - 1]);
      await file.writeAsBytes(bytes);
      final zip = await backUp(['1.yaml']);

      await expectLater(restoreApart(zip), refused);
    });

    test('a broken entry, before anything reaches the working files', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeProfile();
      final zip = await backUp(['1.yaml']);
      // The device moves on after the backup.
      await profileFile(home, '1.yaml').writeAsString('mixed-port: 7890\n');
      // The CRC the central directory keeps for the profile.
      final bytes = await File(zip).readAsBytes();
      final data = ByteData.sublistView(bytes);
      var entry = -1;
      for (var at = 0; at + 46 <= bytes.length; at++) {
        if (data.getUint32(at, Endian.little) != 0x02014b50) continue;
        final nameLength = data.getUint16(at + 28, Endian.little);
        final name = utf8.decode(bytes.sublist(at + 46, at + 46 + nameLength));
        if (name.endsWith('1.yaml')) entry = at;
      }
      expect(entry, isNot(-1));
      data.setUint32(entry + 16, data.getUint32(entry + 16) ^ 1);
      await File(zip).writeAsBytes(bytes);

      await expectLater(
        restoreApart(zip),
        throwsA(
          isA<BackupRefusedException>().having(
            (e) => e.reason,
            'reason',
            BackupRefusal.invalid,
          ),
        ),
      );
      expect(
        profileFile(home, '1.yaml').readAsStringSync(),
        'mixed-port: 7890\n',
      );
    });

    final invalid = throwsA(
      isA<BackupRefusedException>()
          .having((e) => e.reason, 'reason', BackupRefusal.invalid)
          .having((e) => e.detail, 'detail', isNotNull),
    );

    test('a cut-off archive', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeProfile();
      final zip = await backUp(['1.yaml']);
      final bytes = await File(zip).readAsBytes();
      await File(zip).writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));

      await expectLater(restoreApart(zip), invalid);
    });

    test('an app set that cannot move into its file (an anchor in tun) '
        'refuses the backup: nothing staged, nothing lost', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeV12Profile(
        1,
        '{"enable":true,"mode":"rejectSelected","rejectList":["org.example.bank"]}',
      );
      await profileFile(home, '1.yaml').writeAsString(
        'apps: &apps\n  - org.example.a\ntun:\n  include-package: *apps\n'
        'rules:\n  - MATCH,DIRECT\n',
      );
      final zip = await backUp(['1.yaml'], configMap: const {'version': 3});

      await expectLater(restoreApart(zip), invalid);
      expect(Directory(join(root.path, 'restore')).existsSync(), isFalse);
    });

    test('a pasted link\'s profile whose last download does not read '
        'refuses the backup: its repair would never run', () async {
      await writeLocalProfile(flintAloneFile(quickStartEnvelope()));
      final original = profileFile(home, originalFileName('1'));
      await original.create(recursive: true);
      await original.writeAsBytes([0xff, 0xfe, 0x00, 0xc3]);
      final zip = await backUp(
        ['1.yaml', originalFileName('1')],
        configMap: const {'version': 4},
      );

      await expectLater(restoreApart(zip), invalid);
      expect(Directory(join(root.path, 'restore')).existsSync(), isFalse);
    });

    test('no room to write the app set into its file is said as that, not '
        'as a bad backup: nothing staged', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeV12Profile(
        1,
        '{"enable":true,"mode":"rejectSelected","rejectList":["org.example.bank"]}',
      );
      await profileFile(home, '1.yaml').writeAsString('mode: rule\n');
      final zip = await backUp(['1.yaml'], configMap: const {'version': 3});

      await expectLater(restoreApart(zip, noRoomAt: 'write'), noRoom);
      expect(Directory(join(root.path, 'restore')).existsSync(), isFalse);
    });

    for (final at in ['mkdir', 'unpack']) {
      test('no room at the $at of the restore folder is said as that, with '
          'nothing left there', () async {
        await Directory(join(home, 'profiles')).create(recursive: true);
        await writeProfile();
        final zip = await backUp(['1.yaml']);

        await expectLater(restoreApart(zip, noRoomAt: at), noRoom);
        expect(Directory(join(root.path, 'restore')).existsSync(), isFalse);
      });
    }

    test('a profile file that is not text is a bad backup, not a full '
        'device', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeV12Profile(
        1,
        '{"enable":true,"mode":"rejectSelected","rejectList":["org.example.bank"]}',
      );
      // Not UTF-8: reading it as text fails, with no error of the system.
      await profileFile(home, '1.yaml').writeAsBytes([0xff, 0xfe, 0x00, 0xc3]);
      final zip = await backUp(['1.yaml'], configMap: const {'version': 3});

      await expectLater(restoreApart(zip), invalid);
      expect(Directory(join(root.path, 'restore')).existsSync(), isFalse);
    });

    test('a config that is not JSON', () async {
      final zip = join(root.path, 'backup.zip');
      final archive = Archive()
        ..addFile(ArchiveFile.string('config.json', 'not json {'));
      await File(zip).writeAsBytes(ZipEncoder().encode(archive));

      await expectLater(restoreApart(zip), invalid);
    });

    Future<String> zipWith(Map<String, List<int>> entries) async {
      final zip = join(root.path, 'backup.zip');
      final archive = Archive();
      entries.forEach(
        (name, bytes) => archive.addFile(ArchiveFile.bytes(name, bytes)),
      );
      await File(zip).writeAsBytes(ZipEncoder().encode(archive));
      return zip;
    }

    test('a config that is not UTF-8', () async {
      final zip = await zipWith({
        'config.json': [0x7B, 0xFF, 0xFE, 0x7D],
      });
      await expectLater(restoreApart(zip), invalid);
    });

    test('a config the app cannot read, before any data moves', () async {
      await Directory(join(home, 'profiles')).create(recursive: true);
      await writeProfile();
      final zip = await backUp(
        ['1.yaml'],
        configMap: const {'version': preferencesVersion, 'themeProps': 5},
      );
      await profileFile(home, '1.yaml').writeAsString('mixed-port: 7890\n');

      await expectLater(restoreApart(zip), invalid);
      expect(
        profileFile(home, '1.yaml').readAsStringSync(),
        'mixed-port: 7890\n',
      );
    });

    test('a database that is not one', () async {
      final zip = await zipWith({
        'config.json': utf8.encode(jsonEncode({'version': preferencesVersion})),
        'database.sqlite': List.filled(4096, 0x01)
          ..setRange(60, 64, [0, 0, 0, 0]),
      });
      await expectLater(restoreApart(zip), invalid);
    });

    test(
      'a database that does not open is an error, not a bad backup',
      () async {
        final zip = await zipWith({
          'config.json': utf8.encode(
            jsonEncode({'version': preferencesVersion}),
          ),
          'database.sqlite': List.filled(100, 0),
        });
        await expectLater(
          stageBackup(
            zip,
            stagingDirPath: join(root.path, 'restore'),
            openDatabase: (_) => throw SqliteException(
              extendedResultCode: 14,
              message: 'cannot open',
            ),
          ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('tells the person the refusal, not the parser', () async {
      await AppLocalizations.load(const Locale('en'));
      await expectLater(
        tellingRefusal<void>(
          () => throw const BackupRefusedException(
            BackupRefusal.invalid,
            detail: 'Unexpected character',
          ),
        ),
        throwsA(appLocalizations.invalidBackupFile),
      );
    });

    test('says why in the app\'s language', () async {
      await AppLocalizations.load(const Locale('en'));
      expect(
        const BackupRefusedException(BackupRefusal.unsupported).message,
        appLocalizations.backupUnsupported,
      );
    });
  });

  group('the archive of a restore is gone however it ends', () {
    late String zip;

    setUp(() async {
      zip = join(root.path, 'backup.zip');
      await File(zip).writeAsString('archive');
      await File(decryptedBackupPath(zip)).writeAsString('decrypted');
    });

    void expectGone() {
      expect(File(zip).existsSync(), isFalse);
      expect(File(decryptedBackupPath(zip)).existsSync(), isFalse);
    }

    test('restored', () async {
      expect(await withBackupArchive(zip, () async => true), isTrue);
      expectGone();
    });

    test('refused', () async {
      await expectLater(
        withBackupArchive<void>(
          zip,
          () => throw const BackupRefusedException(BackupRefusal.invalid),
        ),
        throwsA(isA<BackupRefusedException>()),
      );
      expectGone();
    });

    test('a file that does not delete leaves the failure as it was', () async {
      final locked = Directory(join(root.path, 'locked'))..createSync();
      final inside = join(locked.path, 'backup.zip');
      File(inside).writeAsStringSync('archive');
      await Process.run('chmod', ['500', locked.path]);
      addTearDown(() => Process.run('chmod', ['700', locked.path]));

      await expectLater(
        withBackupArchive<void>(inside, () => throw StateError('restore')),
        throwsA(isA<StateError>()),
      );
    }, testOn: '!windows');

    test('failed', () async {
      await expectLater(
        withBackupArchive<void>(
          zip,
          () => throw const FileSystemException('disk full'),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expectGone();
    });
  });
}
