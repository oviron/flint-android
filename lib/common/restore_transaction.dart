// A restore as one recoverable transaction. The archive is staged and checked
// whole in the restore folder first (stageBackup), which changes nothing of
// this device's data. The commit then writes a journal into the data folder
// and puts the staged files, rows and settings in place, each step from the
// staged copy and safe to run again; the journal goes once every step is done.
// So a restore cut off at any point either never began, its staging dropped by
// the next launch, or is finished by it: never the profile rows of one side
// with the profile files of the other.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/backup_task.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/future.dart';
import 'package:flint/common/geo.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/preferences.dart';
import 'package:flint/common/provider_cache.dart';
import 'package:flint/common/task.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/plugins/app.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';

/// The journal of a committed restore, in the data folder: while it is there,
/// the staged restore is what this device's data is to become.
const restoreJournalName = 'restore.json';

/// The data a restore replaces, and how it is kept.
class RestoreTarget {
  const RestoreTarget({
    required this.homeDirPath,
    required this.stagingDirPath,
    required this.database,
    required this.saveConfig,
    required this.importPreferences,
    required this.sync,
    this.openStaged = openStagedDatabase,
  });

  final String homeDirPath;

  /// Where the archive is staged ([stageBackup]).
  final String stagingDirPath;

  final Database database;

  /// Opens the database staged in a folder.
  final Database Function(String dirPath) openStaged;

  /// Keeps the settings; throws when they are not kept.
  final Future<void> Function(Config config) saveConfig;

  /// Takes in the device values a transfer hands over.
  final Future<void> Function(Map<String, Object?> values) importPreferences;

  /// Puts the files and folders at these paths on disk, for a power loss.
  final Future<void> Function(List<String> paths) sync;

  String get journalPath => join(homeDirPath, restoreJournalName);
}

/// The app's own data, its files and settings.
Future<RestoreTarget> appRestoreTarget() async => RestoreTarget(
  homeDirPath: await appPath.homeDirPath,
  stagingDirPath: await appPath.restoreDirPath,
  database: database,
  saveConfig: (config) async {
    if (!await preferences.saveConfig(config)) throw 'config not saved';
  },
  importPreferences: preferences.importTransferred,
  sync: (paths) async => app?.syncFiles(paths),
);

/// What a commit puts in place besides the staged rows and files.
class RestoreJournal {
  const RestoreJournal({
    required this.override,
    required this.fromSibling,
    required this.config,
    required this.restoredAt,
  });

  factory RestoreJournal.fromJson(Map<String, Object?> json) => RestoreJournal(
    override: json['override'] == true,
    fromSibling: json['fromSibling'] == true,
    config: switch (json['config']) {
      final Map<String, Object?> config => Config.fromJson(config),
      _ => null,
    },
    restoredAt: DateTime.fromMillisecondsSinceEpoch(
      (json['restoredAt'] as num).toInt(),
    ),
  );

  /// The archive's rows replace this device's, else they are merged in.
  final bool override;

  /// The other local build's data: what only a transfer carries comes too,
  /// and the files of what that build did not have go.
  final bool fromSibling;

  /// The settings to keep; null keeps this device's.
  final Config? config;

  /// When the restore was committed. Each restored profile counts as edited
  /// then, so its revision moves on even when the archive had the one this
  /// device runs: the next apply check rebuilds the core's config from the
  /// restored file, and nothing keyed on the old revision is taken for it.
  /// Kept here, so every run of the commit stamps the same.
  final DateTime restoredAt;

  // Through a JSON round trip, as preferences keep a config.
  Map<String, Object?> toJson() => {
    'override': override,
    'fromSibling': fromSibling,
    'config': config == null ? null : json.decode(json.encode(config)),
    'restoredAt': restoredAt.millisecondsSinceEpoch,
  };

  // Later than [restoredAt] and than the profile's own revision, which a
  // clock ahead on the other device may have put past it.
  Profile _restored(Profile profile) {
    final revision = profile.revision ?? 0;
    final at = restoredAt.millisecondsSinceEpoch > revision
        ? restoredAt
        : DateTime.fromMillisecondsSinceEpoch(revision + 1000);
    return profile.copyWith(editedAt: at);
  }
}

/// What a commit has done so far, for the tests that cut it there.
enum RestoreStep {
  journal,
  files,
  extras,
  database,
  preferences,
  sweep,
  closed,
}

typedef RestoreStepHook = FutureOr<void> Function(RestoreStep step);

/// Refuses the staged restore unless the core reads every profile file it
/// puts in place, as [validate] answers: empty, or why not.
Future<void> checkStagedProfiles(
  String stagingDirPath,
  Iterable<Profile> profiles, {
  required Future<String> Function(String path) validate,
}) async {
  for (final profile in profiles) {
    final file = File(profileFileUnder(stagingDirPath, profile.id));
    if (!await file.exists()) continue;
    final message = await validate(file.path);
    if (message.isNotEmpty) {
      throw BackupRefusedException(
        BackupRefusal.invalid,
        detail: 'profile ${profile.id}: $message',
      );
    }
  }
}

/// Puts the restore staged in [RestoreTarget.stagingDirPath] in place, in
/// [hold], the lane every profile write and apply takes, so none of them
/// reads or writes half of it. What runs keeps its config until the restored
/// one is applied the usual way.
Future<void> commitRestore(
  RestoreTarget target,
  RestoreJournal journal, {
  required SerialQueue hold,
  @visibleForTesting RestoreStepHook? afterStep,
}) => hold.run(() async {
  // The staging is on disk before the journal that points at it.
  await _syncTree(target, target.stagingDirPath);
  final file = File(target.journalPath);
  await file.writeAtomically(json.encode(journal.toJson()));
  await target.sync([file.path, target.homeDirPath]);
  await afterStep?.call(RestoreStep.journal);
  await _finish(target, journal, afterStep);
});

/// Finishes a restore cut off after its journal, or drops the staging of one
/// cut off before it; true when one was finished. At launch before anything
/// reads the data, and before a restore stages another.
Future<bool> completeInterruptedRestore(
  RestoreTarget target, {
  @visibleForTesting RestoreStepHook? afterStep,
}) async {
  final file = File(target.journalPath);
  if (!await file.exists()) {
    await Directory(target.stagingDirPath).safeDelete(recursive: true);
    return false;
  }
  final journal = RestoreJournal.fromJson(
    json.decode(await file.readAsString()) as Map<String, Object?>,
  );
  await _finish(target, journal, afterStep);
  return true;
}

// Every step reads the staged copy only and lands the same however often it
// runs, so the next launch can run them all again from the first.
Future<void> _finish(
  RestoreTarget target,
  RestoreJournal journal,
  RestoreStepHook? afterStep,
) async {
  final staging = target.stagingDirPath;
  final home = target.homeDirPath;
  final rows = await _stagedRows(target);
  final touched = <String>[];
  for (final profile in rows.profiles) {
    final id = profile.id;
    // A profile file the archive lacks leaves this device's as it is.
    if (await _place(
      profileFileUnder(staging, id),
      profileFileUnder(home, id),
    )) {
      touched.add(profileFileUnder(home, id));
    }
    for (final name in profileKeptBeside(id)) {
      final to = join(home, profilesDirectoryName, name);
      if (!await _place(join(staging, profilesDirectoryName, name), to)) {
        await File(to).safeDelete();
      }
      touched.add(to);
    }
  }
  for (final script in rows.scripts) {
    final to = scriptFileUnder(home, script.id);
    if (await _place(scriptFileUnder(staging, script.id), to)) touched.add(to);
  }
  await _syncPaths(target, touched);
  await afterStep?.call(RestoreStep.files);
  if (journal.fromSibling) await _importTransferExtras(target);
  await afterStep?.call(RestoreStep.extras);
  // One transaction, so the rows are this device's or the archive's.
  await target.database.restore(
    rows.profiles.map(journal._restored).toList(),
    rows.scripts,
    rows.rules,
    rows.links,
    isOverride: journal.override,
    networkRules: rows.networkRules,
  );
  await afterStep?.call(RestoreStep.database);
  if (journal.config case final config?) await target.saveConfig(config);
  await afterStep?.call(RestoreStep.preferences);
  if (journal.fromSibling) {
    // The files of the profiles and scripts the transfer replaced.
    final stale = storeFilesExcept(
      profilesDir: join(home, profilesDirectoryName),
      scriptsDir: join(home, 'scripts'),
      profileIds: rows.profiles.map((item) => item.id),
      scriptIds: rows.scripts.map((item) => item.id),
    );
    for (final path in stale) {
      await File(path).safeDelete();
    }
    await _syncPaths(target, stale);
  }
  await afterStep?.call(RestoreStep.sweep);
  await File(target.journalPath).delete();
  await target.sync([home]);
  await afterStep?.call(RestoreStep.closed);
  await Directory(staging).safeDelete(recursive: true);
}

Future<RestoreRows> _stagedRows(RestoreTarget target) async {
  final staging = target.stagingDirPath;
  // An archive without a database restores settings alone.
  if (!await File(join(staging, backupDatabaseName)).exists()) {
    return (
      profiles: const <Profile>[],
      scripts: const <Script>[],
      rules: const <Rule>[],
      links: const <ProfileRuleLink>[],
      networkRules: const <NetworkRule>[],
    );
  }
  final database = target.openStaged(staging);
  try {
    return await readRestoreRows(database);
  } finally {
    await database.close();
  }
}

// Replaces [to] with a copy of [from] by a rename, so a cut never leaves it
// half written; false when the archive has no [from].
Future<bool> _place(String from, String to) async {
  final source = File(from);
  if (!await source.exists()) return false;
  await Directory(dirname(to)).create(recursive: true);
  final copy = await source.copy('$to.restoring');
  await copy.rename(to);
  return true;
}

// What a backup leaves out and a transfer carries: device values, Geo
// databases and the provider cache, so nothing is fetched again.
Future<void> _importTransferExtras(RestoreTarget target) async {
  final staging = target.stagingDirPath;
  final home = target.homeDirPath;
  final extras = File(join(staging, 'transfer.json'));
  if (await extras.exists()) {
    final data = json.decode(await extras.readAsString());
    if (data case {'prefs': final Map<String, Object?> prefs}) {
      await target.importPreferences(prefs);
    }
  }
  final placed = <String>[];
  for (final file in Directory(staging).listSync().whereType<File>()) {
    final name = basename(file.path);
    final item = geoItemNamed(name);
    if (item == null) continue;
    // A rename keeps the copy the core has mapped intact until it reloads.
    final copy = await file.copy(join(home, '$name.transfer'));
    await copy.rename(join(home, name));
    placed.add(join(home, name));
    // Another file of the kind would shadow it or be read in its place.
    for (final other in Directory(home).listSync().whereType<File>()) {
      final otherName = basename(other.path);
      if (otherName != name && item.matches(otherName)) await other.delete();
    }
  }
  await _syncPaths(target, placed);
  await importProviderCache(
    join(home, profilesDirectoryName, 'providers'),
    join(staging, profilesDirectoryName, 'providers'),
  );
}

// The files at [paths] and their folders, so a write or a delete there
// survives a power loss; a path no longer there is passed over.
Future<void> _syncPaths(RestoreTarget target, List<String> paths) async {
  if (paths.isEmpty) return;
  await target.sync([
    ...paths,
    ...{for (final path in paths) dirname(path)},
  ]);
}

Future<void> _syncTree(RestoreTarget target, String dir) async {
  if (!await Directory(dir).exists()) return;
  final paths = [dir];
  await for (final entity in Directory(dir).list(recursive: true)) {
    paths.add(entity.path);
  }
  await target.sync(paths);
}
