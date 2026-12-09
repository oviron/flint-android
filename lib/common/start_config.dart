import 'dart:io';

import 'package:flint/common/file.dart';
import 'package:flint/models/models.dart';

/// The config a start without the app (the tile, a restore) loads, with the
/// hot changes the core has taken since it was written: the port, the LAN,
/// the mode and the rest of [params] it carries at the top level. A value
/// left to the profile (null) stays as the file has it; the tunnel's own
/// options go to the service with the start, not through this file.
Map<String, dynamic> withHotChanges(
  Map<String, dynamic> config,
  UpdateParams params,
) => {
  ...config,
  for (final MapEntry(:key, :value) in params.toJson().entries)
    if (key != 'tun' && value != null) key: value,
};

/// The update the core is sent, and [withHotChanges] writes: one the
/// profile sets find-process-mode in ([profileSetsFindProcessMode]) leaves
/// it to the profile, as the core keeps it when an update carries none.
UpdateParams sentUpdate(
  UpdateParams params, {
  required bool profileSetsFindProcessMode,
}) => profileSetsFindProcessMode
    ? params.copyWith(findProcessMode: null)
    : params;

/// A config in place of config.yaml while the core decides on it. The file
/// a start without the app loads holds the config the core last took, so a
/// refused one goes, and the one before comes back.
class PendingStartConfig {
  final File _file;
  final File _before;
  final bool _hadBefore;

  PendingStartConfig._(this._file, this._before, this._hadBefore);

  /// Writes [yaml] to [path], the core's config.yaml, keeping a copy of what
  /// was there.
  static Future<PendingStartConfig> write(String path, String yaml) async {
    final file = File(path);
    final before = File('$path.before');
    final hadBefore = await file.exists();
    if (hadBefore) await file.copy(before.path);
    await file.safeWriteAsStringAtomic(yaml);
    return PendingStartConfig._(file, before, hadBefore);
  }

  /// The core took the config, or did not answer, which may be a yes.
  Future<void> keep() => _before.safeDelete();

  /// The core refused the config: the one before goes back, or none.
  Future<void> takeBack() async {
    if (_hadBefore) {
      await _before.rename(_file.path);
    } else {
      await _file.safeDelete();
    }
  }
}
