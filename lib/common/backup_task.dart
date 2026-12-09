// Backup and restore isolate tasks: backupTask writes the archive,
// restoreTask reads it back.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/migration.dart';
import 'package:flint/common/path.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

Future<String> backupTask(
  Map<String, dynamic> configMap,
  Iterable<String> fileNames,
) async {
  return await compute<
    VM3<Map<String, dynamic>, Iterable<String>, RootIsolateToken>,
    String
  >(_backupTask, VM3(configMap, fileNames, RootIsolateToken.instance!));
}

Future<String> _backupTask<T>(
  VM3<Map<String, dynamic>, Iterable<String>, RootIsolateToken> args,
) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(args.c);
  final tempZipFilePath = await appPath.tempFilePath;
  await writeBackup(
    tempZipFilePath,
    homeDirPath: await appPath.homeDirPath,
    configMap: args.a,
    fileNames: args.b,
    tempFilePath: () => appPath.tempFilePath,
  );
  return tempZipFilePath;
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
  required Map<String, dynamic> configMap,
  required Iterable<String> fileNames,
  required Future<String> Function() tempFilePath,
}) async {
  final configStr = json.encode(configMap);
  final profilesDir = Directory(join(homeDirPath, profilesDirectoryName));
  final scriptsDir = Directory(join(homeDirPath, 'scripts'));
  final tempDBFile = File(await tempFilePath());
  final tempConfigFile = File(await tempFilePath());
  final dbFile = File(join(homeDirPath, backupDatabaseName));
  if (await dbFile.exists()) {
    await dbFile.copy(tempDBFile.path);
  }
  final encoder = ZipFileEncoder();
  encoder.create(zipPath);
  await tempConfigFile.writeAsString(configStr);
  await encoder.addFile(tempDBFile, backupDatabaseName);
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
  await tempDBFile.safeDelete();
}

/// Why a backup is not restored. Thrown from the restore isolate, where the
/// app's strings are not loaded; [restoreTask] turns it into the message.
enum BackupRefusal { invalid, unsupported, fromNewerApp }

class BackupRefusedException implements Exception {
  final BackupRefusal reason;

  const BackupRefusedException(this.reason);

  String get message => switch (reason) {
    BackupRefusal.invalid => appLocalizations.invalidBackupFile,
    BackupRefusal.unsupported => appLocalizations.backupUnsupported,
    BackupRefusal.fromNewerApp => appLocalizations.backupFromNewerApp,
  };

  @override
  String toString() => 'BackupRefusedException(${reason.name})';
}

Future<MigrationData> restoreTask() async {
  try {
    return await compute<RootIsolateToken, MigrationData>(
      _restoreTask,
      RootIsolateToken.instance!,
    );
  } on BackupRefusedException catch (e) {
    throw e.message;
  }
}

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
        throw 'Invalid zip entry: path traversal detected in "${file.name}"';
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
  } on ArchiveException {
    throw const BackupRefusedException(BackupRefusal.invalid);
  } finally {
    await input.close();
  }
  final restoreConfigFile = File(join(restoreDirPath, configJsonName));
  if (!await restoreConfigFile.exists()) {
    throw const BackupRefusedException(BackupRefusal.invalid);
  }
  final restoreConfigMap =
      json.decode(await restoreConfigFile.readAsString())
          as Map<String, Object?>?;
  if (restoreConfigMap == null || !isSupportedBackupConfig(restoreConfigMap)) {
    throw const BackupRefusedException(BackupRefusal.unsupported);
  }
  MigrationData migrationData = MigrationData(configMap: restoreConfigMap);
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
  final results = await Future.wait([
    database.profilesDao.all().get(),
    database.scriptsDao.all().get(),
    database.rules.all().map((item) => item.toRule()).get(),
    database.profileRuleLinks.all().map((item) => item.toLink()).get(),
    database.networkRulesDao.watchAll().first,
  ]);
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
  migrationData = migrationData.copyWith(
    profiles: profiles,
    scripts: scripts,
    rules: results[2].cast<Rule>(),
    links: results[3].cast<ProfileRuleLink>(),
    networkRules: results[4].cast<NetworkRule>(),
  );
  await database.close();
  return migrationData;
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
