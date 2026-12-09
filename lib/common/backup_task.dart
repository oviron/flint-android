// Backup / restore / v0→now migration isolate tasks.
// Split out of task.dart so the file shrinks to roughly one concern
// (profile-mutation isolate). These three functions form a single
// migration story: oldToNowTask + backupTask emit, restoreTask consumes.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/iterable.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/snowflake.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

Future<MigrationData> oldToNowTask(Map<String, Object?> data) async {
  final homeDir = await appPath.homeDirPath;
  return await compute<
    VM3<Map<String, Object?>, String, String>,
    MigrationData
  >(_oldToNowTask, VM3(data, homeDir, homeDir));
}

Future<MigrationData> _oldToNowTask(
  VM3<Map<String, Object?>, String, String> data,
) async {
  final configMap = data.a;
  final sourcePath = data.b;
  final targetPath = data.c;

  final accessControlMap = configMap['accessControl'];
  final isAccessControl = configMap['isAccessControl'];
  if (accessControlMap != null) {
    (accessControlMap as Map)['enable'] = isAccessControl;
    if (configMap['vpnProps'] != null) {
      final vpnPropsRaw = configMap['vpnProps'] as Map;
      vpnPropsRaw['accessControl'] = accessControlMap;
    }
  }
  if (configMap['vpnProps'] != null) {
    final vpnPropsRaw = configMap['vpnProps'] as Map;
    vpnPropsRaw['accessControlProps'] = vpnPropsRaw['accessControl'];
  }
  configMap['davProps'] = configMap['dav'];
  final appSettingProps = configMap['appSetting'] as Map? ?? {};
  appSettingProps['restoreStrategy'] = appSettingProps['recoveryStrategy'];
  configMap['appSettingProps'] = appSettingProps;
  configMap['proxiesStyleProps'] = configMap['proxiesStyle'];
  List<dynamic> rawScripts = configMap['scripts'] as List<dynamic>? ?? [];
  if (rawScripts.isEmpty) {
    final scriptPropsJson = configMap['scriptProps'] as Map<String, dynamic>?;
    if (scriptPropsJson != null) {
      rawScripts = scriptPropsJson['scripts'] as List<dynamic>? ?? [];
    }
  }
  final Map<String, int> idMap = {};
  final List<Script> scripts = [];
  for (final rawScript in rawScripts) {
    final id = rawScript['id'] as String?;
    final content = rawScript['content'] as String?;
    final label = rawScript['label'] as String?;
    if (id == null || content == null || label == null) {
      continue;
    }
    final newId = idMap.updateCacheValue(rawScript['id'], () => snowflake.id);
    final path = _getScriptPath(targetPath, newId.toString());
    final file = File(path);
    await file.safeWriteAsString(content);
    scripts.add(
      Script(id: newId, label: label, lastUpdateTime: DateTime.now()),
    );
  }
  final List<dynamic> rawRules = configMap['rules'] as List<dynamic>? ?? [];
  final List<Rule> rules = [];
  final List<ProfileRuleLink> links = [];
  for (final rawRule in rawRules) {
    final id = idMap.updateCacheValue(rawRule['id'], () => snowflake.id);
    rawRule['id'] = id;
    rules.add(Rule.fromJson(rawRule));
    links.add(ProfileRuleLink(ruleId: id));
  }
  final List<dynamic> rawProfiles =
      configMap['profiles'] as List<dynamic>? ?? [];
  final List<Profile> profiles = [];
  for (final rawProfile in rawProfiles) {
    final rawId = rawProfile['id'] as String?;
    if (rawId == null) {
      continue;
    }
    final profileId = idMap.updateCacheValue(rawId, () => snowflake.id);
    rawProfile['id'] = profileId;
    final overwrite = rawProfile['overwrite'] as Map?;
    if (overwrite != null) {
      final standardOverwrite = overwrite['standardOverwrite'] as Map?;
      if (standardOverwrite != null) {
        final addedRules = standardOverwrite['addedRules'] as List? ?? [];
        for (final addRule in addedRules) {
          final id = idMap.updateCacheValue(addRule['id'], () => snowflake.id);
          addRule['id'] = id;
          rules.add(Rule.fromJson(addRule));
          links.add(
            ProfileRuleLink(
              profileId: profileId,
              ruleId: id,
              scene: RuleScene.added,
            ),
          );
        }
        final disabledRuleIds = standardOverwrite['disabledRuleIds'] as List?;
        if (disabledRuleIds != null) {
          for (final disabledRuleId in disabledRuleIds) {
            final newDisabledRuleId = idMap[disabledRuleId];
            if (newDisabledRuleId != null) {
              links.add(
                ProfileRuleLink(
                  profileId: profileId,
                  ruleId: newDisabledRuleId,
                  scene: RuleScene.disabled,
                ),
              );
            }
          }
        }
      }
      final scriptOverwrite = overwrite['scriptOverwrite'] as Map?;
      if (scriptOverwrite != null) {
        final scriptId = scriptOverwrite['scriptId'] as String?;
        rawProfile['scriptId'] = scriptId != null ? idMap[scriptId] : null;
      }
      rawProfile['overwriteType'] = overwrite['type'];
    }

    final sourceFile = File(_getProfilePath(sourcePath, rawId));
    final targetFilePath = _getProfilePath(targetPath, profileId.toString());
    await sourceFile.safeCopy(targetFilePath);
    profiles.add(Profile.fromJson(rawProfile));
  }
  final currentProfileId = configMap['currentProfileId'];
  configMap['currentProfileId'] = currentProfileId != null
      ? idMap[currentProfileId]
      : null;
  return MigrationData(
    configMap: configMap,
    profiles: profiles,
    rules: rules,
    scripts: scripts,
    links: links,
  );
}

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

Future<MigrationData> restoreTask() async {
  return await compute<RootIsolateToken, MigrationData>(
    _restoreTask,
    RootIsolateToken.instance!,
  );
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
  final zipDecoder = ZipDecoder();
  final input = InputFileStream(backupFilePath);
  final archive = zipDecoder.decodeStream(input);
  final dir = Directory(restoreDirPath);
  await dir.create(recursive: true);
  for (final file in archive.files) {
    final outPath = canonicalize(join(restoreDirPath, file.name));
    final canonicalRestoreDir = canonicalize(restoreDirPath);
    if (!outPath.startsWith('$canonicalRestoreDir${Platform.pathSeparator}') &&
        outPath != canonicalRestoreDir) {
      throw 'Invalid zip entry: path traversal detected in "${file.name}"';
    }
    final parent = Directory(dirname(outPath));
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    final outputStream = OutputFileStream(outPath);
    file.writeContent(outputStream);
    await outputStream.close();
  }
  await input.close();
  final restoreConfigFile = File(join(restoreDirPath, configJsonName));
  if (!await restoreConfigFile.exists()) {
    throw appLocalizations.invalidBackupFile;
  }
  final restoreConfigMap =
      json.decode(await restoreConfigFile.readAsString())
          as Map<String, Object?>?;
  final version = restoreConfigMap?['version'] ?? 0;
  if (version == 0 && restoreConfigMap != null) {
    return _oldToNowTask(VM3(restoreConfigMap, restoreDirPath, homeDirPath));
  }
  MigrationData migrationData = MigrationData(configMap: restoreConfigMap);
  final backupDatabaseFile = File(join(restoreDirPath, backupDatabaseName));
  if (!await backupDatabaseFile.exists()) {
    return migrationData;
  }
  if (await databaseUserVersion(backupDatabaseFile) > databaseSchemaVersion) {
    throw appLocalizations.backupFromNewerApp;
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
