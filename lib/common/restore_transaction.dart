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

import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/backup_task.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/future.dart';
import 'package:flint/common/geo.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/preferences.dart';
import 'package:flint/common/provider_cache.dart';
import 'package:flint/common/task.dart';
import 'package:flint/core/interface.dart' show coreNoReply;
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/cold_config.dart' show ApplyVerdict;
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
    this.holdSettings = _noHold,
    this.publish,
  });

  final String homeDirPath;

  /// Where the archive is staged ([stageBackup]).
  final String stagingDirPath;

  final Database database;

  /// Opens the database staged in a folder.
  final Database Function(String dirPath) openStaged;

  /// Keeps the settings, inside [holdSettings]; throws when they are not
  /// kept.
  final Future<void> Function(Config config) saveConfig;

  /// Runs a commit as the only writer of the settings, once a write in
  /// flight has landed, so no save of the settings read before it lands
  /// over the restored ones.
  final Future<T> Function<T>(Future<T> Function() body) holdSettings;

  /// Hands the restored settings to what the app reads, in the commit's
  /// turn of the lane and before the settings are free again: a task queued
  /// meanwhile and a save after it meet them, not the old ones.
  final void Function(Config config)? publish;

  /// Takes in the device values a transfer hands over.
  final Future<void> Function(Map<String, Object?> values) importPreferences;

  /// Puts the files and folders at these paths on disk, for a power loss;
  /// throws when it cannot.
  final Future<void> Function(List<String> paths) sync;

  String get journalPath => join(homeDirPath, restoreJournalName);
}

Future<T> _noHold<T>(Future<T> Function() body) => body();

/// The app's own data, its files and settings.
Future<RestoreTarget> appRestoreTarget({
  void Function(Config config)? publish,
}) async => RestoreTarget(
  homeDirPath: await appPath.homeDirPath,
  stagingDirPath: await appPath.restoreDirPath,
  database: database,
  saveConfig: (config) async {
    if (!await preferences.saveHeldConfig(config)) throw 'config not saved';
  },
  holdSettings: preferences.holdConfig,
  publish: publish,
  importPreferences: preferences.importTransferred,
  sync: (paths) async => app?.syncFiles(paths),
);

/// A restore committed but not finished, after a try again: its journal
/// stays, and nothing may read or write the data until a launch finishes it.
class RestoreNotFinished implements Exception {
  const RestoreNotFinished(this.cause);

  final Object cause;

  // In the app's language once its strings are loaded; the launch that
  // fails on it shows it before they are, in English.
  @override
  String toString() {
    final reason = errorText(cause);
    try {
      return appLocalizations.restoreNotFinished(reason);
    } catch (_) {
      return 'A restore was cut off and could not be finished, so the data '
          'is half restored: $reason. Start the app again to finish it.';
    }
  }
}

/// Applies what a restore committed through [apply], the usual apply with
/// the verdict of the config's transaction, and throws what the person is
/// told when the core did not take it: the reason it refused it with
/// ([failure]), or that it did not answer, when what runs is not known.
/// What was restored stays restored; on a refusal the core keeps the config
/// it accepted before.
Future<void> applyRestored({
  required Future<ApplyVerdict> Function() apply,
  required String? Function() failure,
}) async {
  final noAnswer = appLocalizations.homeErrNoReplyTitle;
  switch (await apply()) {
    case ApplyVerdict.accepted:
      return;
    case ApplyVerdict.unknown:
      throw appLocalizations.setRestoreNotApplied(noAnswer);
    case ApplyVerdict.refused:
      final reason = failure();
      throw appLocalizations.setRestoreNotApplied(
        reason == null || reason.isEmpty || reason == coreNoReply
            ? noAnswer
            : reason,
      );
  }
}

/// What a commit puts in place besides the staged rows and files.
class RestoreJournal {
  const RestoreJournal({
    required this.override,
    required this.fromSibling,
    required this.config,
    required this.restoredAt,
    this.syncDirs = const [],
  });

  factory RestoreJournal.fromJson(Map<String, Object?> json) => RestoreJournal(
    syncDirs: [for (final dir in json['syncDirs'] as List? ?? []) '$dir'],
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

  /// Every folder the commit writes or deletes in, set when it is committed
  /// and synced by every run of it before the journal goes: a run after a
  /// cut no longer sees the files a first run deleted, but syncs their
  /// folders all the same.
  final List<String> syncDirs;

  RestoreJournal _syncing(List<String> dirs) => RestoreJournal(
    override: override,
    fromSibling: fromSibling,
    config: config,
    restoredAt: restoredAt,
    syncDirs: dirs,
  );

  // Through a JSON round trip, as preferences keep a config.
  Map<String, Object?> toJson() => {
    'override': override,
    'fromSibling': fromSibling,
    'config': config == null ? null : json.decode(json.encode(config)),
    'restoredAt': restoredAt.millisecondsSinceEpoch,
    'syncDirs': syncDirs,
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
/// reads or writes half of it, and as the only writer of the settings. A
/// step that fails is tried again once with all after the journal; failing
/// again, the lane is stopped ([SerialQueue.halt]) and [RestoreNotFinished]
/// thrown, the journal left for the next launch. What runs keeps its config
/// until the restored one is applied the usual way.
Future<void> commitRestore(
  RestoreTarget target,
  RestoreJournal journal, {
  required SerialQueue hold,
  @visibleForTesting RestoreStepHook? afterStep,
}) => hold.run(
  () => target.holdSettings(() async {
    final committed = journal._syncing(await _foldersWritten(target, journal));
    // The staging is on disk before the journal that points at it.
    await _syncTree(target, target.stagingDirPath);
    final file = File(target.journalPath);
    await file.writeAtomically(json.encode(committed.toJson()));
    await _finishOrStop(target, committed, afterStep, lane: hold);
    // Not in the commit's zone, so what the change sets off waits for its
    // turn of the lane instead of running inside this one.
    if ((committed.config, target.publish) case (final config?, final put?)) {
      Zone.root.run(() => put(config));
    }
  }),
);

/// Finishes a restore cut off after its journal, or drops the staging of one
/// cut off before it; true when one was finished. At launch before anything
/// reads the data, and in [lane] before a restore stages another. Throws
/// [RestoreNotFinished] when it cannot, and stops [lane].
Future<bool> completeInterruptedRestore(
  RestoreTarget target, {
  SerialQueue? lane,
  @visibleForTesting RestoreStepHook? afterStep,
}) {
  Future<bool> complete() async {
    final file = File(target.journalPath);
    if (!await file.exists()) {
      await Directory(target.stagingDirPath).safeDelete(recursive: true);
      return false;
    }
    final journal = RestoreJournal.fromJson(
      json.decode(await file.readAsString()) as Map<String, Object?>,
    );
    await target.holdSettings(
      () => _finishOrStop(target, journal, afterStep, lane: lane),
    );
    return true;
  }

  return lane == null ? complete() : lane.run(complete);
}

// The steps after the journal, tried again once: a disk briefly full or a
// sync that failed may go through the second time. A cut the tests make
// (afterStep) ends the run as a crash would.
Future<void> _finishOrStop(
  RestoreTarget target,
  RestoreJournal journal,
  RestoreStepHook? afterStep, {
  SerialQueue? lane,
}) async {
  Future<void> run() => _finish(target, journal, afterStep);
  try {
    try {
      await run();
    } on _Cut {
      rethrow;
    } catch (_) {
      await run();
    }
  } on _Cut catch (cut) {
    Error.throwWithStackTrace(cut.error, cut.stack);
  } catch (e) {
    final stop = RestoreNotFinished(e);
    lane?.halt(stop);
    throw stop;
  }
}

// What a test's afterStep threw.
class _Cut {
  _Cut(this.error, this.stack);

  final Object error;
  final StackTrace stack;
}

Future<void> _after(RestoreStepHook? afterStep, RestoreStep step) async {
  if (afterStep == null) return;
  try {
    await afterStep(step);
  } catch (e, s) {
    throw _Cut(e, s);
  }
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
  await target.sync([target.journalPath, home]);
  await _after(afterStep, RestoreStep.journal);
  // Null for an archive without a database, which restores settings alone.
  final rows = await _stagedRows(target);
  final placed = <String>[];
  for (final profile in rows?.profiles ?? const <Profile>[]) {
    final id = profile.id;
    // A profile file the archive lacks leaves this device's as it is.
    final file = profileFileUnder(home, id);
    if (await _place(profileFileUnder(staging, id), file)) placed.add(file);
    for (final name in profileKeptBeside(id)) {
      final to = join(home, profilesDirectoryName, name);
      if (await _place(join(staging, profilesDirectoryName, name), to)) {
        placed.add(to);
      } else {
        await File(to).safeDelete();
      }
    }
  }
  for (final script in rows?.scripts ?? const <Script>[]) {
    final to = scriptFileUnder(home, script.id);
    if (await _place(scriptFileUnder(staging, script.id), to)) placed.add(to);
  }
  await target.sync(placed);
  await _after(afterStep, RestoreStep.files);
  if (journal.fromSibling) await _importTransferExtras(target);
  await _after(afterStep, RestoreStep.extras);
  if (rows != null) {
    // One transaction, so the rows are this device's or the archive's.
    await target.database.restore(
      rows.profiles.map(journal._restored).toList(),
      rows.scripts,
      rows.rules,
      rows.links,
      isOverride: journal.override,
      networkRules: rows.networkRules,
    );
  }
  await _after(afterStep, RestoreStep.database);
  if (journal.config case final config?) await target.saveConfig(config);
  await _after(afterStep, RestoreStep.preferences);
  if (journal.fromSibling && rows != null) {
    // The files of the profiles and scripts the transfer replaced: of no
    // row the database holds now.
    final profiles = await target.database.profilesDao.all().get();
    final scripts = await target.database.scriptsDao.all().get();
    final stale = storeFilesExcept(
      profilesDir: join(home, profilesDirectoryName),
      scriptsDir: join(home, 'scripts'),
      profileIds: profiles.map((item) => item.id),
      scriptIds: scripts.map((item) => item.id),
    );
    for (final path in stale) {
      await File(path).safeDelete();
    }
  }
  await _after(afterStep, RestoreStep.sweep);
  await target.sync(journal.syncDirs);
  await File(target.journalPath).delete();
  await target.sync([home]);
  await _after(afterStep, RestoreStep.closed);
  await Directory(staging).safeDelete(recursive: true);
}

// The folders [_finish] may write or delete in.
Future<List<String>> _foldersWritten(
  RestoreTarget target,
  RestoreJournal journal,
) async {
  final home = target.homeDirPath;
  final profiles = join(home, profilesDirectoryName);
  final dirs = {
    home,
    profiles,
    dirname(join(profiles, originalFileName('0'))),
    join(home, 'scripts'),
  };
  final staged = Directory(join(target.stagingDirPath, profilesDirectoryName));
  if (journal.fromSibling && await staged.exists()) {
    await for (final entity in staged.list(recursive: true)) {
      if (entity is! File) continue;
      dirs.add(join(profiles, relative(entity.parent.path, from: staged.path)));
    }
  }
  return dirs.toList();
}

Future<RestoreRows?> _stagedRows(RestoreTarget target) async {
  final staging = target.stagingDirPath;
  if (!await File(join(staging, backupDatabaseName)).exists()) return null;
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
  placed.addAll(
    await importProviderCache(
      join(home, profilesDirectoryName, 'providers'),
      join(staging, profilesDirectoryName, 'providers'),
    ),
  );
  await target.sync(placed);
}

Future<void> _syncTree(RestoreTarget target, String dir) async {
  if (!await Directory(dir).exists()) return;
  final paths = [dir];
  await for (final entity in Directory(dir).list(recursive: true)) {
    paths.add(entity.path);
  }
  await target.sync(paths);
}
