import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/error_text.dart';
import 'package:flint/common/file.dart';
import 'package:flint/common/provider_cache.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

// How a change of a profile gets kept: it runs [write], and [onWritten] once
// that holds or [onPutBack] once it was taken back ([writeProfileFile]).
// Returns why it was, or null.
typedef SaveProfile =
    Future<String?> Function({
      required Future<String?> Function() write,
      required void Function() onWritten,
      required void Function() onPutBack,
    });

// Writes [next] as the profile's [file] once the core's [validate] passes,
// kept as [save] keeps any change of the profile; [onChanged] runs once it
// holds and once it was put back. Once it holds, the apps it lets out of the
// tunnel are noted in [releasedApps], so a subscription update does not
// bring them back. Returns why it was refused, or null.
Future<String?> saveProfileText({
  required File file,
  required File releasedApps,
  required String next,
  required Future<String> Function(String yaml) validate,
  required SaveProfile save,
  required void Function() onChanged,
}) async {
  final exists = await file.exists();
  // Read as text a leading byte order mark is gone; it goes back with the
  // write, so an edit keeps it and an undo gives the file back exactly.
  final bom =
      exists &&
      _startsWithBom(
        await file.openRead(0, 3).fold<List<int>>([], (a, b) => a..addAll(b)),
      );
  final before = exists ? await file.readAsString() : '';
  final refusal = await save(
    write: () async {
      final message = await validate(next);
      if (message.isNotEmpty) return message;
      await file.safeWriteAsString(bom ? '﻿$next' : next);
      return null;
    },
    onWritten: onChanged,
    onPutBack: onChanged,
  );
  if (refusal == null) {
    await recordReleasedApps(releasedApps, before: before, after: next);
  }
  return refusal;
}

bool _startsWithBom(List<int> bytes) =>
    bytes.length >= 3 &&
    bytes[0] == 0xEF &&
    bytes[1] == 0xBB &&
    bytes[2] == 0xBF;

// Changes a profile's [files] with [write]. Returns why it was refused, or
// null; after a refusal they are put back as they were.
//
// [write] checks and writes the new text, and returns or throws its refusal.
// Then [checkBuilt] names what is wrong with the config the app builds from
// the file (with the override). It leaves the core alone, so a refusal does
// not disturb the connection; what was already wrong before is let through,
// or a broken profile could not be mended bit by bit.
//
// When the profile is [active] by then, the running core has its say in
// [apply]. After its refusal the profile's servers come back from [cache]
// too, and [restore] applies what was put back.
Future<String?> writeProfileFile({
  required List<File> files,
  required ProviderCacheHold? cache,
  required Future<String?> Function() write,
  required bool Function() active,
  required Future<List<String>> Function() checkBuilt,
  required Future<String?> Function() apply,
  required Future<void> Function() restore,
  required void Function() onWritten,
  required void Function() onPutBack,
}) async {
  Future<List<Uint8List?>> read() async => [
    for (final file in files)
      await file.exists() ? await file.readAsBytes() : null,
  ];

  Future<void> put(List<Uint8List?> contents) async {
    for (final (i, bytes) in contents.indexed) {
      if (bytes == null) {
        await files[i].safeDelete();
      } else {
        await files[i].safeWriteAsBytes(bytes);
      }
    }
  }

  final before = await read();
  Future<void> putBack() => put(before);

  Future<String?> refusalOf(Future<String?> Function() step) async {
    try {
      return await step();
    } catch (e) {
      return errorText(e);
    }
  }

  Future<List<String>> problems() async {
    try {
      return await checkBuilt();
    } catch (e) {
      return [errorText(e)];
    }
  }

  try {
    final refused = await refusalOf(write);
    if (refused != null) {
      await putBack();
      return refused;
    }
    final wrong = await problems();
    if (wrong.isNotEmpty) {
      final written = await read();
      await putBack();
      final old = before.first == null ? const <String>[] : await problems();
      for (final problem in wrong) {
        if (!old.contains(problem)) return problem;
      }
      await put(written);
    }
    onWritten();
    if (!active()) return null;
    final refusal = await refusalOf(apply);
    if (refusal == null) return null;
    await putBack();
    await cache?.restore();
    onPutBack();
    await restore();
    return refusal;
  } finally {
    cache?.release();
  }
}

// Converts the subscriptions split by remarks in [config] ([convert], on
// copies of the cached files), so the groups they bring are there, but only
// when something [config] names is missing and such a subscription is in
// it ([splits]): a check does not convert what it does not need.
Future<void> addRemarkGroups(
  Map<String, dynamic> config, {
  required Future<bool> Function() splits,
  required Future<void> Function(Map<String, dynamic>) convert,
}) async {
  if (missingReferences(config).isEmpty || !await splits()) return;
  await withScratchProviders(config, () => convert(config));
}

// What the rules of [config] refer to and it does not define, as the core
// would report it. The core itself looks only once it has let go of the
// config it runs. The groups a subscription split by remarks brings are
// added before ([addRemarkGroups]).
Future<List<String>> missingInConfig(
  Map<String, dynamic> config, {
  required Future<String> Function(Map<String, dynamic>) encode,
}) async => _missingIn(await encode(config));

List<String> _missingIn(String config) {
  final doc = ProfileRulesDocument(config);
  final rules = [
    ...doc.rules,
    for (final rules in doc.subRules.values) ...rules,
  ];
  final lists = doc.ruleProviders.keys.toSet();
  return [
    for (final target in danglingTargets(rules, configTargets(config)))
      'proxy [$target] not found',
    for (final list in {...rules.expand(listsOfRule)}.difference(lists))
      'rule set [$list] not found',
  ];
}

// Has the core run a profile with [setup] and returns why it does not, or
// null. Whether it ran before makes no difference.
Future<String?> runOnCore(
  int profileId, {
  required Future<void> Function() setup,
  required int? Function() currentId,
  required Future<int?> Function() appliedId,
  required String geoRefusal,
}) async {
  try {
    await setup();
  } catch (e) {
    return errorText(e);
  }
  // Another profile was picked meanwhile; that one is not this edit's.
  if (currentId() != profileId) return null;
  // Setup passes over a geo database error, with the core on its defaults.
  return await appliedId() == profileId ? null : geoRefusal;
}
