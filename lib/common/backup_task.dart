// Backup and restore isolate tasks: backupTask writes the archive,
// restoreTask stages and checks it for the restore's commit
// (restore_transaction.dart).

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart' show NativeDatabase, SqliteException;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/migration.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/print.dart';
import 'package:flint/common/quickstart_repair.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:yaml/yaml.dart';

typedef _BackupArgs = ({
  Map<String, dynamic> configMap,
  String databasePath,
  List<String> fileNames,
  RootIsolateToken token,
});

/// Writes the archive of [databasePath], a copy of the database
/// ([snapshotDatabase]), [configMap] and [fileNames] in an isolate; returns
/// where it is.
Future<String> backupTask(
  Map<String, dynamic> configMap,
  String databasePath,
  List<String> fileNames,
) => compute<_BackupArgs, String>(_backupTask, (
  configMap: configMap,
  databasePath: databasePath,
  fileNames: fileNames,
  token: RootIsolateToken.instance!,
));

Future<String> _backupTask(_BackupArgs args) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(args.token);
  final tempZipFilePath = await appPath.tempFilePath;
  await writeBackup(
    tempZipFilePath,
    homeDirPath: await appPath.homeDirPath,
    databasePath: args.databasePath,
    configMap: args.configMap,
    fileNames: args.fileNames,
    tempFilePath: () => appPath.tempFilePath,
  );
  return tempZipFilePath;
}

/// Copies [live] to [path] as SQLite sees it at one moment, so a write that
/// lands meanwhile is in the copy whole or not at all, and returns the files
/// a backup takes with the copy's rows, by path under the profiles and the
/// scripts folders: a profile added after the copy is in neither.
Future<List<String>> snapshotDatabase(Database live, String path) async {
  await live.customStatement('VACUUM INTO ?', [path]);
  final copy = Database(NativeDatabase(File(path)));
  try {
    final profiles = await copy.profilesDao.all().get();
    final scripts = await copy.scriptsDao.all().get();
    return [
      ...profiles.expand((item) => profileBackupFiles(item.id)),
      ...scripts.map((item) => item.fileName),
    ];
  } finally {
    await copy.close();
  }
}

// What a backup keeps of a profile, by path under the profiles folder: its
// file and what the app keeps beside it.
List<String> profileBackupFiles(int id) => [
  '$id.yaml',
  ...profileKeptBeside(id),
];

/// What the app keeps beside the file of profile [id], by path under the
/// profiles folder: the last download and the apps left to its rules. A
/// restored file comes with the archive's; a backup taken before they were
/// kept leaves none of this device's to apply to another file.
List<String> profileKeptBeside(int id) => [
  originalFileName('$id'),
  releasedAppsFileName('$id'),
];

// [fileNames] are paths under the profiles and the scripts folders.
@visibleForTesting
Future<void> writeBackup(
  String zipPath, {
  required String homeDirPath,
  required String databasePath,
  required Map<String, dynamic> configMap,
  required Iterable<String> fileNames,
  required Future<String> Function() tempFilePath,
}) async {
  final configStr = json.encode(configMap);
  final profilesDir = Directory(join(homeDirPath, profilesDirectoryName));
  final scriptsDir = Directory(join(homeDirPath, 'scripts'));
  final tempConfigFile = File(await tempFilePath());
  final encoder = ZipFileEncoder();
  encoder.create(zipPath);
  await tempConfigFile.writeAsString(configStr);
  await encoder.addFile(File(databasePath), backupDatabaseName);
  await encoder.addFile(tempConfigFile, configJsonName);
  for (final dir in [profilesDir, scriptsDir]) {
    if (!await dir.exists()) continue;
    await encoder.addDirectory(
      dir,
      filter: (file, _) {
        if (!fileNames.contains(relative(file.path, from: dir.path))) {
          return ZipFileOperation.skip;
        }
        return ZipFileOperation.include;
      },
    );
  }
  await encoder.close();
  await tempConfigFile.safeDelete();
}

/// Why a backup is not restored. Thrown from the restore isolate, where the
/// app's strings are not loaded; [restoreTask] turns it into the message.
enum BackupRefusal {
  invalid,
  unsupported,
  fromNewerApp,

  /// The backup is fine; this device could not write it out (no room).
  storage,
}

class BackupRefusedException implements Exception {
  final BackupRefusal reason;

  /// What went wrong, for the log; the person is told [message] only.
  final String? detail;

  const BackupRefusedException(this.reason, {this.detail});

  String get message => switch (reason) {
    BackupRefusal.invalid => appLocalizations.invalidBackupFile,
    BackupRefusal.unsupported => appLocalizations.backupUnsupported,
    BackupRefusal.fromNewerApp => appLocalizations.backupFromNewerApp,
    BackupRefusal.storage => appLocalizations.backupNoRoom,
  };

  @override
  String toString() =>
      ['BackupRefusedException(${reason.name})', ?detail].join(': ');
}

/// Runs [step] on the archive at [path], downloaded or picked for a restore,
/// and deletes the archive and its decrypted copy however it ends.
Future<T> withBackupArchive<T>(String path, Future<T> Function() step) async {
  try {
    return await step();
  } finally {
    // Each on its own, and never in place of what [step] threw.
    await _deleteQuietly(path);
    await _deleteQuietly(decryptedBackupPath(path));
  }
}

Future<void> _deleteQuietly(String path) async {
  try {
    await File(path).safeDelete();
  } catch (e) {
    commonPrint.log('backup cleanup: ${errorText(e)}');
  }
}

/// Runs [task] with a refusal turned into what the person is told; its
/// detail goes to the log.
Future<T> tellingRefusal<T>(Future<T> Function() task) async {
  try {
    return await task();
  } on BackupRefusedException catch (e) {
    if (e.detail != null) commonPrint.log('$e', logLevel: LogLevel.warning);
    throw e.message;
  }
}

/// Where the archive at [path] is decrypted to.
String decryptedBackupPath(String path) => '$path.dec';

/// Stages the downloaded or picked archive in the restore folder and checks
/// it; nothing of this device's data changes.
Future<MigrationData> restoreTask() => tellingRefusal(
  () => compute<RootIsolateToken, MigrationData>(
    _restoreTask,
    RootIsolateToken.instance!,
  ),
);

Future<MigrationData> _restoreTask(RootIsolateToken token) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  return stageBackup(
    await appPath.backupFilePath,
    stagingDirPath: await appPath.restoreDirPath,
  );
}

/// Opens the database a restore stages in [dirPath].
Database openStagedDatabase(String dirPath) => Database(
  driftDatabase(
    name: 'database',
    native: DriftNativeOptions(
      databaseDirectory: () async => Directory(dirPath),
    ),
  ),
);

/// Writes the archive at [backupFilePath] out into [stagingDirPath], emptied
/// first, and brings it to what this release keeps: the config migrated, the
/// database at this schema, the app sets of an older one moved into the
/// staged profile files. Refuses it unless every part reads: the config, the
/// database and every profile file the database names. Nothing outside
/// [stagingDirPath] changes, and a refused archive leaves nothing there; the
/// commit puts a staged one in place.
Future<MigrationData> stageBackup(
  String backupFilePath, {
  required String stagingDirPath,
  Database Function(String dirPath) openDatabase = openStagedDatabase,
  Future<void> Function(String path, String text) writeFile = _writeAtomically,
  Future<void> Function(String backupFilePath, String stagingDirPath) extract =
      _extract,
  Future<void> Function(Directory dir) createDir = _createDir,
}) async {
  final dir = Directory(stagingDirPath);
  try {
    if (await dir.exists()) await dir.delete(recursive: true);
    await createDir(dir);
    return await _refusingDamaged(
      () => _stageBackup(
        backupFilePath,
        stagingDirPath: stagingDirPath,
        openDatabase: openDatabase,
        writeFile: writeFile,
        extract: extract,
      ),
    );
  } catch (e) {
    await dir.safeDelete(recursive: true);
    // Wherever the device ran out of room (the folder, the unpacking, a
    // profile written), the backup is not what is wrong.
    if (_noRoom(e)) {
      throw BackupRefusedException(BackupRefusal.storage, detail: errorText(e));
    }
    rethrow;
  }
}

/// Whether [error] is the device out of room: ENOSPC, or EDQUOT (122 on
/// Linux and Android), as the system reported it. A file error without the
/// system's word, such as text that does not decode, is not.
bool _noRoom(Object error) =>
    error is FileSystemException &&
    const {28, 122}.contains(error.osError?.errorCode);

Future<T> _refusingDamaged<T>(Future<T> Function() read) async {
  try {
    return await read();
  } on FormatException catch (e) {
    // A damaged archive, or a config that is not UTF-8 JSON: the parser's
    // words are for the log, not the person.
    throw _invalid(e);
  } on SqliteException catch (e) {
    if (!_damagedDatabase(e.resultCode)) rethrow;
    throw _invalid(e);
  }
}

Future<void> _refusingUnmoved(Future<void> Function() move) async {
  try {
    await move();
  } on BackupRefusedException {
    rethrow;
  } on Exception catch (e) {
    // No room is the device's, said by stageBackup.
    if (_noRoom(e)) rethrow;
    // A profile file that does not read as one (text that does not decode
    // comes as a file error too), or a tun the editor will not change: the
    // backup's.
    throw BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'an app set does not move into its profile: ${errorText(e)}',
    );
  }
}

Future<void> _createDir(Directory dir) => dir.create(recursive: true);

Future<void> _writeAtomically(String path, String text) =>
    File(path).writeAtomically(text);

BackupRefusedException _invalid(Object error) =>
    BackupRefusedException(BackupRefusal.invalid, detail: errorText(error));

// SQLITE_CORRUPT and SQLITE_NOTADB; a full disk or a file that does not
// open is a real error, not a bad backup.
bool _damagedDatabase(int resultCode) => resultCode == 11 || resultCode == 26;

Future<MigrationData> _stageBackup(
  String backupFilePath, {
  required String stagingDirPath,
  required Database Function(String dirPath) openDatabase,
  required Future<void> Function(String path, String text) writeFile,
  required Future<void> Function(String backupFilePath, String stagingDirPath)
  extract,
}) async {
  await extract(backupFilePath, stagingDirPath);
  final restoreConfigFile = File(join(stagingDirPath, configJsonName));
  if (!await restoreConfigFile.exists()) {
    throw const BackupRefusedException(BackupRefusal.invalid);
  }
  // Bytes, not readAsString: text that is not UTF-8 is a damaged backup,
  // not a file error.
  final restoreConfigMap = json.decode(
    utf8.decode(await restoreConfigFile.readAsBytes()),
  );
  if (restoreConfigMap is! Map<String, Object?>) {
    throw const BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'config is not a JSON object',
    );
  }
  if (!isSupportedBackupConfig(restoreConfigMap)) {
    throw const BackupRefusedException(BackupRefusal.unsupported);
  }
  migrateBackupConfig(restoreConfigMap);
  try {
    Config.fromJson(restoreConfigMap);
  } catch (e) {
    throw _invalid(e);
  }
  final migrationData = MigrationData(configMap: restoreConfigMap);
  final backupDatabaseFile = File(join(stagingDirPath, backupDatabaseName));
  if (!await backupDatabaseFile.exists()) {
    return migrationData;
  }
  final schema = await databaseUserVersion(backupDatabaseFile);
  if (schema > databaseSchemaVersion) {
    throw const BackupRefusedException(BackupRefusal.fromNewerApp);
  }
  // 0: an empty file, as the backup of a database never opened.
  if (schema != 0 && schema < oldestDatabaseSchemaVersion) {
    throw const BackupRefusedException(BackupRefusal.unsupported);
  }
  // Opening it runs this release's migrations, in the staging folder.
  final database = openDatabase(stagingDirPath);
  try {
    // A database before schema v13 kept app sets in the profile rows; the
    // migration took them out, and they move into the staged files here, so
    // the staged rows and files are what the commit puts in place as they
    // are. A set whose profile file the archive lacks goes nowhere, never
    // into a file of this device.
    // A set that cannot move refuses the backup: the staged rows would lose
    // it, and nothing tries it again after the commit.
    final stored = await database.profilesDao.storedAccessControl();
    await _refusingUnmoved(
      () => moveStoredAccessControl(
        stored,
        readProfile: (id) async {
          final file = File(profileFileUnder(stagingDirPath, id));
          return await file.exists() ? file.readAsString() : null;
        },
        writeProfile: (id, yaml) =>
            writeFile(profileFileUnder(stagingDirPath, id), yaml),
        clear: (id, {required edited}) => database.profilesDao
            .clearAccessControl(id, editedAt: edited ? DateTime.now() : null),
      ),
    );
    // Before its edit times become the restore's, which hide that a
    // profile was never edited.
    if ((restoreConfigMap['version'] as int) < quickStartTunnelVersion) {
      await repairQuickStartTunnels(
        database.profilesDao,
        profilePath: (id) async => profileFileUnder(stagingDirPath, id),
      );
    }
    final rows = await readRestoreRows(database);
    for (final profile in rows.profiles) {
      await _checkProfileFile(stagingDirPath, profile.id);
    }
    return migrationData.copyWith(
      profiles: rows.profiles,
      scripts: rows.scripts,
      rules: rows.rules,
      links: rows.links,
      networkRules: rows.networkRules,
    );
  } finally {
    await database.close();
  }
}

// Each entry is checked against its size and CRC as it is written out, and a
// broken one refuses the whole backup.
Future<void> _extract(String backupFilePath, String stagingDirPath) async {
  final canonicalRestoreDir = canonicalize(stagingDirPath);
  final input = InputFileStream(backupFilePath);
  try {
    final archive = ZipDecoder().decodeStream(
      input,
      verify: true,
      throwOnError: true,
    );
    for (final file in archive.files) {
      final outPath = canonicalize(join(stagingDirPath, file.name));
      if (!outPath.startsWith(
            '$canonicalRestoreDir${Platform.pathSeparator}',
          ) &&
          outPath != canonicalRestoreDir) {
        throw BackupRefusedException(
          BackupRefusal.invalid,
          detail: 'Zip entry outside the restore folder: "${file.name}"',
        );
      }
      final parent = Directory(dirname(outPath));
      if (!await parent.exists()) {
        await parent.create(recursive: true);
      }
      final outputStream = OutputFileStream(outPath);
      try {
        file.writeContent(outputStream);
      } finally {
        await outputStream.close();
      }
    }
  } finally {
    await input.close();
  }
}

// A profile file that is not a YAML map would replace a working one with
// something no apply can read. One the archive lacks is not put in place.
Future<void> _checkProfileFile(String stagingDirPath, int id) async {
  final file = File(profileFileUnder(stagingDirPath, id));
  if (!await file.exists()) return;
  final Object? doc;
  try {
    doc = loadYaml(utf8.decode(await file.readAsBytes()));
  } on YamlException catch (e) {
    throw BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'profile $id: ${e.message}',
    );
  }
  if (doc is! Map) {
    throw BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'profile $id is not a YAML map',
    );
  }
}

/// The rows a restore puts in place.
typedef RestoreRows = ({
  List<Profile> profiles,
  List<Script> scripts,
  List<Rule> rules,
  List<ProfileRuleLink> links,
  List<NetworkRule> networkRules,
});

/// The rows a restore puts in place, as [database] holds them.
Future<RestoreRows> readRestoreRows(Database database) async => (
  profiles: await database.profilesDao.all().get(),
  scripts: await database.scriptsDao.all().get(),
  rules: await database.rules.all().map((item) => item.toRule()).get(),
  links: await database.profileRuleLinks
      .all()
      .map((item) => item.toLink())
      .get(),
  networkRules: await database.networkRulesDao.watchAll().first,
);

/// The schema version drift keeps in the SQLite header, read without opening it.
Future<int> databaseUserVersion(File database) async {
  final file = await database.open();
  try {
    await file.setPosition(60);
    final bytes = await file.read(4);
    return bytes.length < 4 ? 0 : ByteData.sublistView(bytes).getInt32(0);
  } finally {
    await file.close();
  }
}

/// The file of profile [id] under [root], the data folder or a staging one.
String profileFileUnder(String root, int id) =>
    join(root, profilesDirectoryName, '$id.yaml');

/// The file of script [id] under [root].
String scriptFileUnder(String root, int id) => join(root, 'scripts', '$id.js');
