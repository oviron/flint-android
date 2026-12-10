// Dart writes the full rule set + settings, and the bundles of the profiles
// the rules switch to, to a JSON file the resident reads as its source of
// truth (schema mirrored by NetworkRulesCodec.kt).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/enum/enum.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';

import 'model.dart';

// The resident service reads it by this name (SharedFiles.kt).
const networkRulesMirrorFileName = 'network-rules.json';
const networkRulesMirrorVersion = 4;

// In a bundle's directory: the baked config, and the build on the scripts
// the profile ran before their refresh (SharedFiles.kt).
const networkRulesBundleConfigName = 'config.yaml';
const networkRulesBundlePreviousName = 'previous.yaml';

/// What a switch without the app needs of one profile, published as one
/// unit: the directory of its baked config ([dir], in the cache folder, never
/// written again once the mirror names it), the profile revision it was baked
/// from, and the name, proxy picks and app set that go with that config.
/// The mirror is the manifest that names the bundles: a new bake writes new
/// directories, and the mirror's atomic rename switches to them, so the
/// service never pairs a config with another revision's settings.
@immutable
class NetworkRulesBundle {
  final String dir;
  final int? revision;
  final String name;
  final Map<String, String> selectedMap;

  /// The app set, as `AccessControlProps` JSON; a profile whose set cannot
  /// be read has no bundle.
  final Map<String, Object?> accessControl;
  final bool hasPrevious;

  const NetworkRulesBundle({
    required this.dir,
    required this.revision,
    required this.name,
    required this.selectedMap,
    required this.accessControl,
    this.hasPrevious = false,
  });

  Map<String, Object?> toJson() => {
    'bundle': dir,
    'revision': ?revision,
    'name': name,
    'selectedMap': selectedMap,
    'accessControl': accessControl,
    'previous': hasPrevious,
  };
}

String encodeNetworkRulesMirror({
  required bool enabled,
  required DefaultNetworkAction defaultAction,
  required List<NetworkRule> rules,
  Map<int, NetworkRulesBundle> bundles = const {},
  int? activeProfileId,
}) {
  return jsonEncode({
    'version': networkRulesMirrorVersion,
    'enabled': enabled,
    'defaultAction': defaultAction.name,
    'activeProfileId': ?activeProfileId,
    'profiles': {
      for (final MapEntry(:key, :value) in bundles.entries)
        '$key': value.toJson(),
    },
    'rules': [
      for (final r in rules)
        {
          'id': r.id,
          'name': r.name,
          'match': r.matchMode.name,
          'actionVpn': r.action.vpn.name,
          if (r.action.profileId != null) 'actionProfileId': r.action.profileId,
          'priority': r.priority,
          'enabled': r.enabled,
          'conditions': [for (final c in r.conditions) c.toJson()],
        },
    ],
  });
}

/// Publishes [content] as the mirror in [homeDir], the manifest of [bundles]
/// (directories of [cacheDir]), so a power loss at any step leaves a mirror
/// whose bundles are all on disk: the bundles' files and directory entries go
/// on disk first ([sync]), then the mirror's rename, then the home dir's
/// entry for it, after which no older mirror can come back. Only then are
/// the bundles no mirror names pruned (the one just replaced keeps its own a
/// round longer), under the lock the service opens a bundle under
/// ([underHold]), so none goes while a start or a switch uses it.
Future<void> publishNetworkRulesMirror({
  required String homeDir,
  required String cacheDir,
  required String content,
  required Set<String> bundles,
  required Future<void> Function(List<String> paths) sync,
  required Future<void> Function(Future<void> Function() step) underHold,
}) async {
  await sync([
    for (final bundle in bundles) ...[
      join(cacheDir, bundle, networkRulesBundleConfigName),
      join(cacheDir, bundle, networkRulesBundlePreviousName),
      join(cacheDir, bundle),
    ],
    cacheDir,
  ]);
  final replaced = await readNetworkRulesMirrorBundles(homeDir);
  await writeNetworkRulesMirror(homeDir, content);
  await sync([homeDir]);
  await underHold(
    () => pruneNetworkRulesBundles(cacheDir, {...bundles, ...replaced}),
  );
}

/// The bundle directories the mirror in [homeDir] names; none when there is
/// no mirror or it does not read.
Future<Set<String>> readNetworkRulesMirrorBundles(String homeDir) async {
  try {
    final mirror = jsonDecode(
      await File(join(homeDir, networkRulesMirrorFileName)).readAsString(),
    );
    final profiles = mirror is Map ? mirror['profiles'] : null;
    if (profiles is! Map) return const {};
    return {
      for (final bundle in profiles.values)
        if (bundle is Map && bundle['bundle'] is String)
          bundle['bundle'] as String,
    };
  } on FileSystemException {
    return const {};
  } on FormatException {
    return const {};
  }
}

/// Deletes from the cache folder [dir] every entry that is not a bundle
/// directory in [keep]: the bundles of the mirror just written and of the
/// one it replaced, which a switch that read it may still be copying from.
/// Loose files are configs of the layout before bundles.
Future<void> pruneNetworkRulesBundles(String dir, Set<String> keep) async {
  final cache = Directory(dir);
  if (!await cache.exists()) return;
  await for (final entity in cache.list()) {
    if (entity is Directory && keep.contains(basename(entity.path))) continue;
    try {
      await entity.delete(recursive: true);
    } on FileSystemException {
      // Best effort: the next publish tries again.
    }
  }
}

// Serializes mirror writes so the newest state commits last: while a write
// runs, further requests coalesce into one trailing run that reads the
// freshest state; `rebake` (expensive cache rebuild) sticks if any set it.
class MirrorWriteQueue {
  Future<void>? _running;
  bool _pending = false;
  bool _rebakePending = false;

  Future<void> schedule(
    Future<void> Function({required bool rebake}) run, {
    required bool rebake,
  }) {
    _rebakePending = _rebakePending || rebake;
    if (_running != null) {
      _pending = true;
      return _running!;
    }
    return _running = _drain(run);
  }

  Future<void> _drain(Future<void> Function({required bool rebake}) run) async {
    try {
      do {
        _pending = false;
        final rebake = _rebakePending;
        _rebakePending = false;
        await run(rebake: rebake);
      } while (_pending);
    } finally {
      _running = null;
    }
  }
}

Future<void> writeNetworkRulesMirror(String homeDir, String content) async {
  final dir = Directory(homeDir);
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  // MirrorWriteQueue serializes writes, so a single reusable temp is race-free.
  final tmp = File(join(homeDir, '$networkRulesMirrorFileName.tmp'));
  try {
    await tmp.writeAsString(content, flush: true);
    await tmp.rename(join(homeDir, networkRulesMirrorFileName));
  } catch (_) {
    if (await tmp.exists()) {
      await tmp.delete();
    }
    rethrow;
  }
}
