import 'dart:io';

import 'package:flint/common/file.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

// Changes a profile's file with [write]. Returns why it was refused, or null;
// a refused file is put back as it was.
//
// [write] checks and writes the new text, and returns or throws its refusal.
// When the profile is [active] by then, two more things may refuse it:
// [checkBuilt], the config the app builds from the file (with the override),
// checked before the core is touched, so a refusal does not disturb the
// connection; and [apply], the running core. After the latter [restore]
// applies the file that was put back.
Future<String?> writeProfileFile({
  required File file,
  required Future<String?> Function() write,
  required bool Function() active,
  required Future<String?> Function() checkBuilt,
  required Future<String?> Function() apply,
  required Future<void> Function() restore,
  required void Function() onWritten,
  required void Function() onPutBack,
}) async {
  final before = await file.exists() ? await file.readAsBytes() : null;

  Future<void> putBack() async {
    if (before == null) {
      await file.safeDelete();
    } else {
      await file.safeWriteAsBytes(before);
    }
  }

  Future<String?> refusalOf(Future<String?> Function() step) async {
    try {
      return await step();
    } catch (e) {
      return '$e';
    }
  }

  var refusal = await refusalOf(write);
  if (refusal == null && active()) refusal = await refusalOf(checkBuilt);
  if (refusal != null) {
    await putBack();
    return refusal;
  }
  onWritten();
  if (!active()) return null;
  refusal = await refusalOf(apply);
  if (refusal == null) return null;
  await putBack();
  onPutBack();
  await restore();
  return refusal;
}

// The first rule target the config does not define, as the core would report
// it; null when every rule leads somewhere. The core itself looks only once
// it has let go of the config it runs.
String? danglingTargetIn(String config) {
  final doc = ProfileRulesDocument(config);
  final dangling = danglingTargets([
    ...doc.rules,
    for (final rules in doc.subRules.values) ...rules,
  ], configTargets(config));
  return dangling.isEmpty ? null : 'proxy [${dangling.first}] not found';
}
