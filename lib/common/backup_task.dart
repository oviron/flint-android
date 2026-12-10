// Backup and restore isolate tasks: backupTask writes the archive,
// restoreTask reads it back.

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
import 'package:flint/enum/enum.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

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
// file and what the app keeps beside it, see [_restoreKeptBeside].
List<String> profileBackupFiles(int id) => [
  '$id.yaml',
  ..._keptBeside(id.toString()),
];

List<String> _keptBeside(String id) => [
  originalFileName(id),
  releasedAppsFileName(id),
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
enum BackupRefusal { invalid, unsupported, fromNewerApp }

class BackupRefusedException implements Exception {
  final BackupRefusal reason;

  /// What went wrong, for the log; the person is told [message] only.
  final String? detail;

  const BackupRefusedException(this.reason, {this.detail});

  String get message => switch (reason) {
    BackupRefusal.invalid => appLocalizations.invalidBackupFile,
    BackupRefusal.unsupported => appLocalizations.backupUnsupported,
    BackupRefusal.fromNewerApp => appLocalizations.backupFromNewerApp,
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

Future<MigrationData> restoreTask() => tellingRefusal(
  () => compute<RootIsolateToken, MigrationData>(
    _restoreTask,
    RootIsolateToken.instance!,
  ),
);

Future<MigrationData> _restoreTask(RootIsolateToken token) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  return restoreBackup(
    await appPath.backupFilePath,
    restoreDirPath: await appPath.restoreDirPath,
    homeDirPath: await appPath.homeDirPath,
  );
}

Database _openBackupDatabase(String dirPath) => Database(
  driftDatabase(
    name: 'database',
    native: DriftNativeOptions(
      databaseDirectory: () async => Directory(dirPath),
    ),
  ),
);

@visibleForTesting
Future<MigrationData> restoreBackup(
  String backupFilePath, {
  required String restoreDirPath,
  required String homeDirPath,
  Database Function(String dirPath) openDatabase = _openBackupDatabase,
}) async {
  // Each entry is checked against its size and CRC as it is written out, and
  // a broken one refuses the whole backup. Entries land in the restore
  // folder only, emptied first; the working files are copied over once every
  // entry has been read.
  final dir = Directory(restoreDirPath);
  if (await dir.exists()) await dir.delete(recursive: true);
  await dir.create(recursive: true);
  try {
    return await _readBackup(
      backupFilePath,
      restoreDirPath: restoreDirPath,
      homeDirPath: homeDirPath,
      openDatabase: openDatabase,
    );
  } on FormatException catch (e) {
    // A damaged archive, or a config that is not UTF-8 JSON: the parser's
    // words are for the log, not the person.
    throw _invalid(e);
  } on SqliteException catch (e) {
    if (!_damagedDatabase(e.resultCode)) rethrow;
    throw _invalid(e);
  }
}

BackupRefusedException _invalid(Object error) =>
    BackupRefusedException(BackupRefusal.invalid, detail: errorText(error));

// SQLITE_CORRUPT and SQLITE_NOTADB; a full disk or a file that does not
// open is a real error, not a bad backup.
bool _damagedDatabase(int resultCode) => resultCode == 11 || resultCode == 26;

Future<MigrationData> _readBackup(
  String backupFilePath, {
  required String restoreDirPath,
  required String homeDirPath,
  required Database Function(String dirPath) openDatabase,
}) async {
  final canonicalRestoreDir = canonicalize(restoreDirPath);
  final input = InputFileStream(backupFilePath);
  try {
    final archive = ZipDecoder().decodeStream(
      input,
      verify: true,
      throwOnError: true,
    );
    for (final file in archive.files) {
      final outPath = canonicalize(join(restoreDirPath, file.name));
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
  final restoreConfigFile = File(join(restoreDirPath, configJsonName));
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
  // The config the restore applies is checked before any data moves.
  migrateBackupConfig(restoreConfigMap);
  try {
    Config.fromJson(restoreConfigMap);
  } catch (e) {
    throw _invalid(e);
  }
  final migrationData = MigrationData(configMap: restoreConfigMap);
  final backupDatabaseFile = File(join(restoreDirPath, backupDatabaseName));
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
  final database = openDatabase(restoreDirPath);
  final List<List<Object>> results;
  // A database before schema v13 kept app sets in the profile rows; opening
  // it here migrated them out, to move into the archive's own files.
  final List<StoredAccessControl> storedAccessControl;
  try {
    results = await Future.wait([
      database.profilesDao.all().get(),
      database.scriptsDao.all().get(),
      database.rules.all().map((item) => item.toRule()).get(),
      database.profileRuleLinks.all().map((item) => item.toLink()).get(),
      database.networkRulesDao.watchAll().first,
    ]);
    storedAccessControl = await database.profilesDao.storedAccessControl();
  } finally {
    await database.close();
  }
  // Moved in the restore's own folder, before any of it replaces a working
  // file: a failure leaves this device's files as they were. A set whose
  // profile file the archive lacks goes nowhere, never into a file of this
  // device.
  await moveStoredAccessControl(
    storedAccessControl,
    readProfile: (id) async {
      final file = File(_getProfilePath(restoreDirPath, '$id'));
      return await file.exists() ? file.readAsString() : null;
    },
    writeProfile: (id, yaml) =>
        File(_getProfilePath(restoreDirPath, '$id')).writeAtomically(yaml),
    // The restored rows come from the profiles read above, without it.
    clear: (_, {required edited}) async {},
  );
  final profiles = results[0].cast<Profile>();
  final scripts = results[1].cast<Script>();
  final profilesMigration = profiles.map(
    (item) => VM2(
      _getProfilePath(restoreDirPath, item.id.toString()),
      _getProfilePath(homeDirPath, item.id.toString()),
    ),
  );
  final scriptsMigration = scripts.map(
    (item) => VM2(
      _getScriptPath(restoreDirPath, item.id.toString()),
      _getScriptPath(homeDirPath, item.id.toString()),
    ),
  );
  await _copyWithMapList([...profilesMigration, ...scriptsMigration]);
  for (final profile in profiles) {
    await _restoreKeptBeside(restoreDirPath, homeDirPath, profile.id);
  }
  return migrationData.copyWith(
    profiles: profiles,
    scripts: scripts,
    rules: results[2].cast<Rule>(),
    links: results[3].cast<ProfileRuleLink>(),
    networkRules: results[4].cast<NetworkRule>(),
  );
}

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

// A restored profile file comes with what the app kept beside it: the last
// download and the apps left to its rules. A backup without them, taken
// before they were kept, leaves none of this device's to apply to the file.
Future<void> _restoreKeptBeside(String from, String to, int id) async {
  for (final name in _keptBeside(id.toString())) {
    final source = File(join(from, profilesDirectoryName, name));
    final target = File(join(to, profilesDirectoryName, name));
    if (await source.exists()) {
      await target.parent.create(recursive: true);
      await source.copy(target.path);
    } else {
      await target.safeDelete();
    }
  }
}

Future<void> _copyWithMapList(List<VM2<String, String>> copyMapList) async {
  await Future.wait(
    copyMapList.map((item) => File(item.a).safeCopy(item.b)).toList(),
  );
}

String _getScriptPath(String root, String fileName) {
  return join(root, 'scripts', '$fileName.js');
}

String _getProfilePath(String root, String fileName) {
  return join(root, 'profiles', '$fileName.yaml');
}
