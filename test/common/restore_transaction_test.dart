import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flint/common/backup_task.dart';
import 'package:flint/common/future.dart';
import 'package:flint/common/migration.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

// A cut at any point of a restore leaves this device's data as it was, or,
// once the restore is committed, is finished by the next launch: never the
// profile rows of one side with the profile files of the other.
void main() {
  late Directory root;
  late String home;
  late String source;
  late Map<String, Object?>? savedConfig;
  late Map<String, Object?>? imported;
  late List<String> synced;

  // Each simulated process opens the same files anew.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('restore');
    home = join(root.path, 'home');
    source = join(root.path, 'source');
    savedConfig = null;
    imported = null;
    synced = [];
  });

  tearDown(() => root.delete(recursive: true));

  File file(String dir, String path) => File(join(dir, path));

  Database openAt(String dir) =>
      Database(NativeDatabase(File(join(dir, 'database.sqlite'))));

  Profile profile(int id, String label) => Profile(
    id: id,
    label: label,
    url: 'https://subs.test/$id',
    // The same on both sides: the archive's profile 1 has the revision of
    // this device's.
    lastUpdateDate: DateTime.utc(2026),
    autoUpdateDuration: const Duration(hours: 1),
  );

  Future<void> writeHome(
    String dir,
    Map<int, String> profiles, {
    Map<int, String> scripts = const {},
  }) async {
    final db = openAt(dir);
    for (final MapEntry(:key, :value) in profiles.entries) {
      await db.profiles.put(profile(key, value).toCompanion());
      final yaml = file(dir, 'profiles/$key.yaml');
      await yaml.create(recursive: true);
      await yaml.writeAsString('# $value\nmode: rule\n');
    }
    for (final MapEntry(:key, :value) in scripts.entries) {
      await db.scripts.put(
        Script(
          id: key,
          label: value,
          lastUpdateTime: DateTime.utc(2026),
        ).toCompanion(),
      );
      final js = file(dir, 'scripts/$key.js');
      await js.create(recursive: true);
      await js.writeAsString('// $value');
    }
    await db.close();
  }

  // This device: profile 1 «old» and a stray file of a profile it dropped.
  Future<void> writeDevice() async {
    await writeHome(home, {1: 'old'}, scripts: {7: 'old-script'});
    await file(home, 'profiles/9.yaml').writeAsString('stray');
  }

  // The archive: profiles 1 «new» and 2 «two», and for a transfer what the
  // other build hands over beside them.
  Future<String> writeArchive({
    Map<String, Object?> config = const {
      'version': preferencesVersion,
      'currentProfileId': 2,
    },
  }) async {
    await writeHome(source, {1: 'new', 2: 'two'}, scripts: {8: 'new-script'});
    await file(source, 'transfer.json').writeAsString(
      jsonEncode({
        'prefs': {'happHwid': 'hw-test'},
      }),
    );
    await file(source, 'GeoIP.dat').writeAsString('geo');
    final zip = join(root.path, 'backup.zip');
    var temps = 0;
    await writeBackup(
      zip,
      databasePath: join(source, 'database.sqlite'),
      configMap: config,
      fileNames: [
        ...[1, 2].expand(profileBackupFiles),
        '8.js',
      ],
      homeDirPath: source,
      tempFilePath: () async => join(root.path, 'temp${temps++}'),
    );
    // What only a transfer carries, at the archive's root.
    final archive = ZipDecoder().decodeBytes(await File(zip).readAsBytes());
    archive
      ..addFile(
        ArchiveFile.string(
          'transfer.json',
          file(source, 'transfer.json').readAsStringSync(),
        ),
      )
      ..addFile(ArchiveFile.string('GeoIP.dat', 'geo'));
    await File(zip).writeAsBytes(ZipEncoder().encode(archive));
    return zip;
  }

  String staging() => join(home, 'restore');

  RestoreTarget target(Database db) => RestoreTarget(
    homeDirPath: home,
    stagingDirPath: staging(),
    database: db,
    saveConfig: (config) async => savedConfig = config.toJson(),
    importPreferences: (values) async => imported = values,
    sync: (paths) async => synced.addAll(paths),
    openStaged: openAt,
  );

  Future<MigrationData> stage(String zip) =>
      stageBackup(zip, stagingDirPath: staging(), openDatabase: openAt);

  // Not the defaults, so the journal's copy is seen to carry them.
  const restored = Config(
    currentProfileId: 2,
    overrideDns: true,
    themeProps: defaultThemeProps,
  );

  RestoreJournal journalOf({bool fromSibling = false}) => RestoreJournal(
    override: true,
    fromSibling: fromSibling,
    config: restored,
    restoredAt: DateTime.utc(2026, 6),
  );

  Future<Map<int, String>> rows() async {
    final db = openAt(home);
    try {
      return {
        for (final item in await db.profilesDao.all().get())
          item.id: item.label,
      };
    } finally {
      await db.close();
    }
  }

  Future<void> expectDevice() async {
    expect(await rows(), {1: 'old'});
    expect(file(home, 'profiles/1.yaml').readAsStringSync(), contains('old'));
    expect(file(home, 'profiles/2.yaml').existsSync(), isFalse);
    expect(savedConfig, isNull);
    expect(file(home, restoreJournalName).existsSync(), isFalse);
    expect(Directory(staging()).existsSync(), isFalse);
  }

  Future<void> expectRestored({bool fromSibling = false}) async {
    expect(await rows(), {1: 'new', 2: 'two'});
    expect(file(home, 'profiles/1.yaml').readAsStringSync(), contains('new'));
    expect(file(home, 'profiles/2.yaml').readAsStringSync(), contains('two'));
    expect(file(home, 'scripts/8.js').readAsStringSync(), '// new-script');
    expect(savedConfig, restored.toJson());
    expect(file(home, restoreJournalName).existsSync(), isFalse);
    expect(Directory(staging()).existsSync(), isFalse);
    if (fromSibling) {
      expect(imported, {'happHwid': 'hw-test'});
      expect(file(home, 'GeoIP.dat').readAsStringSync(), 'geo');
      // What the other build did not have goes.
      expect(file(home, 'profiles/9.yaml').existsSync(), isFalse);
      expect(file(home, 'scripts/7.js').existsSync(), isFalse);
    } else {
      expect(imported, isNull);
      expect(file(home, 'profiles/9.yaml').existsSync(), isTrue);
    }
  }

  test('a restore puts the archive in place whole', () async {
    await writeDevice();
    final zip = await writeArchive();
    await stage(zip);
    final db = openAt(home);
    await commitRestore(target(db), journalOf(), hold: SerialQueue());
    await db.close();

    await expectRestored();
    // Staged before the journal, placed before it goes.
    expect(synced, contains(file(staging(), 'profiles/2.yaml').path));
    expect(synced, contains(file(home, 'profiles/2.yaml').path));
  });

  test('staging alone changes nothing on the device, and a launch after a '
      'cut there drops it', () async {
    await writeDevice();
    final zip = await writeArchive();
    await stage(zip);

    expect(await rows(), {1: 'old'});
    expect(file(home, 'profiles/1.yaml').readAsStringSync(), contains('old'));

    final db = openAt(home);
    expect(await completeInterruptedRestore(target(db)), isFalse);
    await db.close();
    await expectDevice();
  });

  for (final fromSibling in [false, true]) {
    final kind = fromSibling ? 'transfer' : 'restore';
    for (final step in RestoreStep.values) {
      test(
        'a $kind cut after ${step.name} is finished by the next launch',
        () async {
          await writeDevice();
          final zip = await writeArchive();
          await stage(zip);
          var db = openAt(home);
          await expectLater(
            commitRestore(
              target(db),
              journalOf(fromSibling: fromSibling),
              hold: SerialQueue(),
              afterStep: (done) {
                if (done == step) throw const _Cut();
              },
            ),
            throwsA(isA<_Cut>()),
          );
          await db.close();

          // The process is gone; the next one starts with what is on disk.
          db = openAt(home);
          await completeInterruptedRestore(target(db));
          await db.close();
          await expectRestored(fromSibling: fromSibling);
        },
      );

      // A launch finds the journal written; it goes on from there.
      if (step == RestoreStep.journal) continue;
      test('a $kind cut again after ${step.name} at launch is finished by the '
          'launch after', () async {
        await writeDevice();
        final zip = await writeArchive();
        await stage(zip);
        var db = openAt(home);
        await expectLater(
          commitRestore(
            target(db),
            journalOf(fromSibling: fromSibling),
            hold: SerialQueue(),
            afterStep: (done) {
              if (done == RestoreStep.journal) throw const _Cut();
            },
          ),
          throwsA(isA<_Cut>()),
        );
        await db.close();
        db = openAt(home);
        await expectLater(
          completeInterruptedRestore(
            target(db),
            afterStep: (done) {
              if (done == step) throw const _Cut();
            },
          ),
          throwsA(isA<_Cut>()),
        );
        await db.close();

        db = openAt(home);
        await completeInterruptedRestore(target(db));
        await db.close();
        await expectRestored(fromSibling: fromSibling);
      });
    }
  }

  test(
    'a restore finished at launch has the startup check apply the '
    'restored file, though the archive had the revision this device runs',
    () async {
      await writeDevice();
      final zip = await writeArchive();
      await stage(zip);
      var db = openAt(home);
      final running = (await db.profilesDao.all().get()).single.revision;
      await expectLater(
        commitRestore(
          target(db),
          journalOf(),
          hold: SerialQueue(),
          afterStep: (done) {
            if (done == RestoreStep.journal) throw const _Cut();
          },
        ),
        throwsA(isA<_Cut>()),
      );
      await db.close();

      db = openAt(home);
      await completeInterruptedRestore(target(db));
      final restoredProfile = (await db.profilesDao.all().get()).firstWhere(
        (item) => item.id == 1,
      );
      await db.close();

      SetupState setupAt(int? revision) => SetupState(
        profileId: 1,
        profileLastUpdateDate: revision,
        overwriteType: OverwriteType.standard,
        addedRules: const [],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: const {},
      );
      expect(running, isNotNull);
      expect(
        setupAt(restoredProfile.revision).needSetup(setupAt(running)),
        isTrue,
      );
      expect(file(home, 'profiles/1.yaml').readAsStringSync(), contains('new'));
    },
  );

  test('only profiles: the device keeps its settings', () async {
    await writeDevice();
    final zip = await writeArchive();
    await stage(zip);
    final db = openAt(home);
    await commitRestore(
      target(db),
      RestoreJournal(
        override: true,
        fromSibling: false,
        config: null,
        restoredAt: DateTime.utc(2026, 6),
      ),
      hold: SerialQueue(),
    );
    await db.close();

    expect(await rows(), {1: 'new', 2: 'two'});
    expect(savedConfig, isNull);
  });

  test('no profile write or apply runs in the middle of a commit', () async {
    await writeDevice();
    final zip = await writeArchive();
    await stage(zip);
    final hold = SerialQueue();
    final db = openAt(home);
    final midway = Completer<void>();
    final release = Completer<void>();
    final commit = commitRestore(
      target(db),
      journalOf(),
      hold: hold,
      afterStep: (done) {
        if (done != RestoreStep.files) return null;
        midway.complete();
        // The commit's turn goes on once the writer has asked for one.
        return release.future;
      },
    );
    await midway.future;
    var sawJournal = true;
    final writer = hold.run(() async {
      sawJournal = file(home, restoreJournalName).existsSync();
    });
    release.complete();
    await commit;
    await writer;
    await db.close();

    expect(sawJournal, isFalse);
    await expectRestored();
  });

  group('the archive is checked whole before anything is put in place', () {
    test('a profile file that is not a YAML map', () async {
      await writeDevice();
      await writeHome(source, {1: 'new'});
      await file(source, 'profiles/1.yaml').writeAsString('- just\n- a list\n');
      final zip = join(root.path, 'backup.zip');
      var temps = 0;
      await writeBackup(
        zip,
        databasePath: join(source, 'database.sqlite'),
        configMap: const {'version': preferencesVersion},
        fileNames: profileBackupFiles(1),
        homeDirPath: source,
        tempFilePath: () async => join(root.path, 'temp${temps++}'),
      );

      await expectLater(
        stage(zip),
        throwsA(
          isA<BackupRefusedException>().having(
            (e) => e.reason,
            'reason',
            BackupRefusal.invalid,
          ),
        ),
      );
      await expectDevice();
    });

    test('a profile the core refuses', () async {
      await writeDevice();
      final zip = await writeArchive();
      final data = await stage(zip);

      await expectLater(
        checkStagedProfiles(
          staging(),
          data.profiles,
          validate: (path) async =>
              basename(path) == '2.yaml' ? 'unknown field' : '',
        ),
        throwsA(
          isA<BackupRefusedException>()
              .having((e) => e.reason, 'reason', BackupRefusal.invalid)
              .having((e) => e.detail, 'detail', contains('unknown field')),
        ),
      );
    });
  });
}

class _Cut implements Exception {
  const _Cut();
}
