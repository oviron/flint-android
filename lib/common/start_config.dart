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
