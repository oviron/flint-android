// State the settings screens read from the system rather than from the
// stored config.

import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/core/core.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/transfer.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

/// Whether Android leaves Flint out of battery optimisation; null where it
/// cannot be told (not Android, or not read yet).
final batteryExemptionProvider = NotifierProvider<BatteryExemption, bool?>(
  BatteryExemption.new,
);

class BatteryExemption extends Notifier<bool?> {
  @override
  bool? build() {
    if (system.isAndroid) unawaited(refresh());
    return null;
  }

  Future<void> refresh() async {
    final status = await Permission.ignoreBatteryOptimizations.status;
    if (!ref.mounted) return;
    state = status.isGranted;
  }

  /// Shows the system request; Android answers in its own dialog.
  Future<void> request() async {
    final status = await Permission.ignoreBatteryOptimizations.request();
    if (!ref.mounted) return;
    state = status.isGranted;
  }
}

/// «Подключаться при включении телефона»: the boot receiver is enabled.
/// Null where there is no such receiver.
final autoStartProvider = NotifierProvider<AutoStart, bool?>(AutoStart.new);

class AutoStart extends Notifier<bool?> {
  @override
  bool? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final enabled = await app?.isAutoStartEnabled();
    if (!ref.mounted) return;
    state = enabled;
  }

  Future<void> set(bool enabled) async {
    state = enabled;
    await app?.setAutoStartEnabled(enabled);
  }
}

/// How many rules the profile runs; null when its config cannot be read.
final profileRuleCountProvider = FutureProvider.autoDispose.family<int?, int>((
  ref,
  profileId,
) async {
  ref.watch(profileProvider(profileId).select((p) => p?.lastUpdateDate));
  try {
    final config = await coreController.getConfig(profileId);
    final rules = config['rules'];
    return rules is List ? rules.length : 0;
  } catch (_) {
    return null;
  }
});

/// Whether the active profile's YAML has its own `sniffer` block; null
/// without a profile.
final profileHasSnifferProvider = FutureProvider.autoDispose<bool?>((
  ref,
) async {
  final profile = ref.watch(currentProfileProvider);
  if (profile == null) return null;
  try {
    final path = await appPath.getProfilePath(profile.id.toString());
    return profileSetsKey(await File(path).readAsString(), 'sniffer');
  } catch (_) {
    return null;
  }
});

/// The password Flint set on its local port, if one was made yet.
final inboundPasswordProvider = FutureProvider.autoDispose<String?>(
  (ref) => preferences.getInboundAuth(),
);

/// Size and age of a downloaded geo database; null when it is missing.
final geoFileInfoProvider = FutureProvider.autoDispose
    .family<FileInfo?, String>((ref, fileName) async {
      try {
        final file = File(p.join(await appPath.homeDirPath, fileName));
        if (!await file.exists()) return null;
        return FileInfo(
          size: await file.length(),
          lastModified: await file.lastModified(),
        );
      } catch (_) {
        return null;
      }
    });

/// The name of the other local build of Flint, if it is installed.
final siblingBuildProvider = FutureProvider.autoDispose<String?>(
  (ref) => transfer?.sibling() ?? Future.value(),
);

/// Where the debug log is written.
final logDirectoryProvider = FutureProvider.autoDispose<String?>(
  (ref) => app?.getLogDirectory() ?? Future.value(),
);

/// The version of the installed app.
final appVersionProvider = Provider<String>(
  (ref) => globalState.packageInfo.version,
);

/// The `authentication` the active profile sets for the local port, which
/// the core uses instead of Flint's; null when it sets none.
final profileAuthenticationProvider = FutureProvider.autoDispose<List<String>?>(
  (ref) async {
    final profile = ref.watch(currentProfileProvider);
    if (profile == null) return null;
    try {
      final auth = (await coreController.getConfig(
        profile.id,
      ))['authentication'];
      if (auth is! Iterable || auth.isEmpty) return null;
      return [for (final entry in auth) '$entry'];
    } catch (_) {
      return null;
    }
  },
);
