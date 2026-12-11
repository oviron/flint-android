import 'dart:io';

import 'package:flint/common/constant.dart';
import 'package:flint/common/file.dart';
import 'package:flint/database/database.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/models/models.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

/// [yaml], the file of [profile], with every app in the tunnel, when it is a
/// pasted link's profile as versions before the fix wrote it: Flint alone in
/// `tun.include-package`. Null for anything else.
///
/// Such a file reads the same as an empty whitelist the person chose, and
/// versions before 0.3 kept no edit time, so only a file still in the shape
/// quick start gave it counts: a local profile with no edit recorded, whose
/// only rule is the MATCH to its exit group, with no lists or scenarios, and
/// whose `tun` holds nothing but one Flint package in `include-package`. A
/// subscription takes the fixed download at its next update.
String? repairedQuickStartTunnel(Profile profile, String yaml) {
  if (profile.url.isNotEmpty || profile.editedAt != null) return null;
  final Object? root;
  try {
    root = loadYaml(yaml);
  } on YamlException {
    return null;
  }
  if (root is! Map) return null;
  final tun = root['tun'];
  if (tun is! Map || tun.length != 1) return null;
  final include = tun['include-package'];
  if (include is! List || include.length != 1) return null;
  if (!flintPackageNames.contains(include.single)) return null;
  final rules = root['rules'];
  if (rules is! List || rules.length != 1) return null;
  if (rules.single != 'MATCH,$quickStartExitGroup') return null;
  if (root['rule-providers'] != null || root['sub-rules'] != null) return null;
  return (YamlEditor(yaml)..remove(['tun'])).toString();
}

/// Repairs, once, the profiles [repairedQuickStartTunnel] finds among
/// [profiles], with their files at [profilePath]. The revision moves first
/// ([ProfilesDao.setFileWritten]), so whatever is keyed on it (the running
/// config, the network rules' copies) takes the file again, and a crash
/// before the file is written leaves a profile that still reads as one to
/// repair. The file is put in place whole, and with [sync] on disk with its
/// directory entry; a profile repaired reads as nothing to do.
Future<void> repairQuickStartTunnels(
  ProfilesDao profiles, {
  required Future<String> Function(int profileId) profilePath,
  Future<void> Function(List<String> paths)? sync,
}) async {
  for (final profile in await profiles.all().get()) {
    final file = File(await profilePath(profile.id));
    if (!await file.exists()) continue;
    final repaired = repairedQuickStartTunnel(
      profile,
      await file.readAsString(),
    );
    if (repaired == null) continue;
    await profiles.setFileWritten(profile.id, _after(profile.revision));
    await file.writeAtomically(repaired);
    await sync?.call([file.path, file.parent.path]);
  }
}

// Now, or later than [revision] when a clock was ahead.
DateTime _after(int? revision) {
  final now = DateTime.now();
  if (revision == null || now.millisecondsSinceEpoch > revision) return now;
  return DateTime.fromMillisecondsSinceEpoch(revision + 1000);
}
