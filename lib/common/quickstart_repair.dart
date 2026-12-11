import 'dart:io';

import 'package:flint/common/constant.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/path.dart';
import 'package:flint/database/database.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/models/models.dart';
import 'package:path/path.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

/// [yaml], the file of [profile], with every app in the tunnel, when it is a
/// profile of pasted links or a subscription of them as versions before the
/// fix wrote it: Flint alone in `tun.include-package`. Null for anything
/// else.
///
/// Such a file reads the same as an empty whitelist the person chose, and
/// versions before 0.3 kept no edit time, so only a file still in the shape
/// quick start gave it counts ([_quickStartShape]), with no edit recorded and
/// a `tun` that holds nothing but one Flint package in `include-package`.
String? repairedQuickStartTunnel(Profile profile, String yaml) {
  if (profile.editedAt != null) return null;
  final root = _read(yaml);
  if (root == null || !_quickStartShape(root)) return null;
  final tun = root['tun'];
  if (tun is! Map || tun.length != 1) return null;
  final include = tun['include-package'];
  if (include is! List || include.length != 1) return null;
  if (!flintPackageNames.contains(include.single)) return null;
  return (YamlEditor(yaml)..remove(['tun'])).toString();
}

/// What an update of [profile] keeps the person's choices from: [previous],
/// its file until now. When the download is links quick start converted
/// ([synthesized]) and no earlier download is kept to tell what the person
/// changed ([hasOriginal]), the Flint alone an older quick start left is not
/// one of them ([repairedQuickStartTunnel]); a Clash download is never
/// judged by its shape.
String profileBeforeUpdate(
  Profile profile,
  String previous, {
  required bool synthesized,
  required bool hasOriginal,
}) {
  if (!synthesized || hasOriginal) return previous;
  return repairedQuickStartTunnel(profile, previous) ?? previous;
}

Map<dynamic, dynamic>? _read(String yaml) {
  try {
    final root = loadYaml(yaml);
    return root is Map ? root : null;
  } on YamlException {
    return null;
  }
}

// What quick start writes and nothing else: its envelope's keys, its exit
// group first, the one MATCH to it and no lists or scenarios. A Clash
// document carries settings of its own.
bool _quickStartShape(Map<dynamic, dynamic> root) {
  const keys = {'proxies', 'proxy-groups', 'rules', 'tun'};
  if (!root.keys.every(keys.contains)) return false;
  final groups = root['proxy-groups'];
  if (groups is! List || groups.isEmpty) return false;
  final first = groups.first;
  if (first is! Map || first['name'] != quickStartExitGroup) return false;
  final rules = root['rules'];
  return rules is List &&
      rules.length == 1 &&
      rules.single == 'MATCH,$quickStartExitGroup';
}

/// Repairs, once, the profiles [repairedQuickStartTunnel] finds among
/// [profiles], with their files at [profilePath]. A subscription whose last
/// download is kept beside its file is repaired only when that download was
/// links too. The revision moves first ([ProfilesDao.setFileWritten]), so
/// whatever is keyed on it (the running config, the network rules' copies)
/// takes the file again, and a crash before the file is written leaves a
/// profile that still reads as one to repair. The file is put in place
/// whole, and with [sync] on disk with its directory entry; a profile
/// repaired reads as nothing to do. An edited profile is never read, and one
/// whose files do not read is passed by and logged: the launch this runs in
/// must not stop on a profile it would not touch. False while such a profile
/// is left: the next launch tries it again.
Future<bool> repairQuickStartTunnels(
  ProfilesDao profiles, {
  required Future<String> Function(int profileId) profilePath,
  Future<void> Function(List<String> paths)? sync,
}) async {
  var done = true;
  for (final profile in await profiles.all().get()) {
    if (profile.editedAt != null) continue;
    final file = File(await profilePath(profile.id));
    if (!await file.exists()) continue;
    final String? repaired;
    try {
      repaired = await _repairedFile(profile, file);
    } on Exception catch (e) {
      commonPrint.log(
        'quick start repair: profile ${profile.id} unread: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      done = false;
      continue;
    }
    if (repaired == null) continue;
    await profiles.setFileWritten(profile.id, _after(profile.revision));
    await file.writeAtomically(repaired);
    await sync?.call([file.path, file.parent.path]);
  }
  return done;
}

// [file] of [profile] repaired, or null: its last download, when kept, was
// not links.
Future<String?> _repairedFile(Profile profile, File file) async {
  final original = File(
    join(file.parent.path, originalFileName('${profile.id}')),
  );
  if (await original.exists()) {
    final download = _read(await original.readAsString());
    if (download == null || !_quickStartShape(download)) return null;
  }
  return repairedQuickStartTunnel(profile, await file.readAsString());
}

// Now, or later than [revision] when a clock was ahead.
DateTime _after(int? revision) {
  final now = DateTime.now();
  if (revision == null || now.millisecondsSinceEpoch > revision) return now;
  return DateTime.fromMillisecondsSinceEpoch(revision + 1000);
}
