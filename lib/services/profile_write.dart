import 'dart:io';

import 'package:flint/common/file.dart';
import 'package:flint/l10n/l10n.dart';

// Writes [next] as a profile's file. Returns why it was refused, or null; a
// refused file is put back as it was.
//
// [validate] checks the text itself. When the profile is [active], two more
// things may refuse it: [checkBuilt], the config the app builds from the file
// (with the override), checked before the core is touched, so a refusal does
// not disturb the connection; and [apply], the running core. After the latter
// [restore] applies the file that was put back.
Future<String?> writeProfileFile({
  required File file,
  required String next,
  required bool active,
  required Future<String> Function(String) validate,
  required Future<String?> Function() checkBuilt,
  required Future<bool> Function() apply,
  required Future<void> Function() restore,
  required void Function() onWritten,
}) async {
  final invalid = await validate(next);
  if (invalid.isNotEmpty) return invalid;
  final before = await file.exists() ? await file.readAsString() : null;

  Future<void> putBack() async {
    if (before == null) {
      await file.safeDelete();
    } else {
      await file.safeWriteAsString(before);
    }
  }

  await file.safeWriteAsString(next);
  if (!active) {
    onWritten();
    return null;
  }
  String? refusal;
  try {
    refusal = await checkBuilt();
  } catch (e) {
    refusal = '$e';
  }
  if (refusal != null) {
    await putBack();
    return refusal;
  }
  onWritten();
  if (await apply()) return null;
  await putBack();
  onWritten();
  await restore();
  return AppLocalizations.current.routingApplyFailed;
}
