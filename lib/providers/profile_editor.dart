import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/rule_place.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// How replacing a profile's file went; neither when nothing was picked.
typedef FileReplacement = ({bool replaced, String? error});

// Everything the profile editor reads from and writes to the world outside
// its screens, so tests can stand in for the profile file, the core and the
// phone.
abstract interface class ProfileEditorIo {
  Future<RoutingModel> readRouting(int profileId);

  // Where the editor shows rule [number] of the profile's file.
  Future<RulePlace?> rulePlace(int profileId, int number);

  // Writes [model] into the profile once the core accepts it, and applies it
  // when the profile is in use. Returns the core's refusal, or null.
  Future<String?> writeRouting(int profileId, RoutingModel model);

  // Switches which apps enter the tunnel; each mode keeps its own app list.
  Future<String?> switchTunnelMode(int profileId, TunnelMode mode);

  Future<List<Package>> installedApps();

  // True when the phone hides installed apps until a permission is granted.
  Future<bool> appListRestricted();

  void putProfile(Profile profile);

  // Downloads the subscription again; throws when it fails.
  Future<void> updateProfile(Profile profile);

  // Replaces the profile's file with one the person picks, and applies it
  // when the profile is in use.
  Future<FileReplacement> replaceProfileFile(Profile profile);

  // Geo categories of the phone's database; empty when it has none.
  Future<List<String>> geoCategories();

  Future<bool> urlWarningSeen();

  Future<void> markUrlWarningSeen();
}

final profileEditorIoProvider = Provider<ProfileEditorIo>(
  (_) => const _AppProfileEditorIo(),
);

class _AppProfileEditorIo implements ProfileEditorIo {
  const _AppProfileEditorIo();

  static const _urlWarningKey = 'editorUrlWarningSeen';

  @override
  Future<RoutingModel> readRouting(int profileId) =>
      appController.readRoutingModel(profileId);

  @override
  Future<RulePlace?> rulePlace(int profileId, int number) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    if (!await file.exists()) return null;
    return rulePlaceOf(await file.readAsString(), number);
  }

  @override
  Future<String?> writeRouting(int profileId, RoutingModel model) =>
      appController.writeRoutingModel(profileId, model);

  @override
  Future<String?> switchTunnelMode(int profileId, TunnelMode mode) =>
      appController.applyTunnelModeSwitch(profileId, mode);

  @override
  Future<List<Package>> installedApps() => appController.getPackages();

  @override
  Future<bool> appListRestricted() async =>
      await app?.isInstalledAppsPermissionMissing() ?? false;

  @override
  void putProfile(Profile profile) => appController.putProfile(profile);

  @override
  Future<void> updateProfile(Profile profile) =>
      appController.updateProfile(profile, showLoading: true);

  @override
  Future<FileReplacement> replaceProfileFile(Profile profile) async {
    try {
      final bytes = (await picker.pickerFile())?.bytes;
      if (bytes == null) return (replaced: false, error: null);
      final error = await appController.replaceProfileYaml(
        profile.id,
        utf8.decode(bytes),
      );
      return (replaced: error == null, error: error);
    } catch (e) {
      return (replaced: false, error: '$e');
    }
  }

  @override
  Future<List<String>> geoCategories() => loadGeositeCategories();

  @override
  Future<bool> urlWarningSeen() async {
    final prefs = await Preferences().sharedPreferencesCompleter.future;
    return prefs?.getBool(_urlWarningKey) ?? false;
  }

  @override
  Future<void> markUrlWarningSeen() async {
    final prefs = await Preferences().sharedPreferencesCompleter.future;
    await prefs?.setBool(_urlWarningKey, true);
  }
}

// Runs a profile's edits one after another, also those of a screen that was
// closed and opened again meanwhile.
class _EditQueue {
  Future<void> _last = Future.value();

  Future<T> run<T>(Future<T> Function() task) {
    final result = _last.then((_) => task());
    _last = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

final _editQueueProvider = Provider.family<_EditQueue, int>(
  (_, _) => _EditQueue(),
);

typedef RoutingChange = RoutingModel? Function(RoutingModel);

// The routing of one profile as the editor shows it. Every change goes
// through [apply], which reads the file as it is now, so two screens and an
// undo never overwrite each other's edits.
class ProfileRouting extends AsyncNotifier<RoutingModel> {
  final int profileId;

  ProfileRouting(this.profileId);

  // Kept apart from `ref`, so an edit under way when the screen closes still
  // reaches the file.
  late ProfileEditorIo _io;
  late _EditQueue _queue;

  // Shown already, not in the file yet.
  final _pending = <RoutingChange>[];

  @override
  Future<RoutingModel> build() {
    _io = ref.watch(profileEditorIoProvider);
    _queue = ref.watch(_editQueueProvider(profileId));
    return _io.readRouting(profileId);
  }

  // Applies [change] to the profile on disk and keeps the result once the
  // core accepts it. Returns the core's refusal, or null; a null change is a
  // no-op. The screen shows the change at once (a swiped or dragged rule
  // must not come back while the core checks it), then what the file holds:
  // it may order the rules differently, and it keeps the old ones when the
  // core refuses the change.
  Future<String?> apply(RoutingChange change) {
    _pending.add(change);
    if (ref.mounted) {
      if (state.value case final shown?) {
        state = AsyncData(change(shown) ?? shown);
      }
    }
    return _queue.run(() async {
      String? error;
      try {
        final next = change(await _io.readRouting(profileId));
        if (next != null) error = await _io.writeRouting(profileId, next);
      } catch (e) {
        error = '$e';
      }
      _pending.remove(change);
      await reload();
      return error;
    });
  }

  Future<String?> switchTunnelMode(TunnelMode mode) => _queue.run(() async {
    String? error;
    try {
      error = await _io.switchTunnelMode(profileId, mode);
    } catch (e) {
      error = '$e';
    }
    await reload();
    return error;
  });

  // Replaces the whole file with one the person picks.
  Future<FileReplacement> replaceFile(Profile profile) => _queue.run(() async {
    final result = await _io.replaceProfileFile(profile);
    await reload();
    return result;
  });

  // Shows the file as it is now, with the changes still on their way to it.
  Future<void> reload() async {
    final read = await AsyncValue.guard(() => _io.readRouting(profileId));
    if (!ref.mounted) return;
    state = switch (read) {
      AsyncData(:final value) => AsyncData(
        _pending.fold(value, (m, change) => change(m) ?? m),
      ),
      _ => read,
    };
  }
}

final profileRoutingProvider = AsyncNotifierProvider.autoDispose
    .family<ProfileRouting, RoutingModel, int>(ProfileRouting.new);

// The phone's apps that can reach the network, by name, and whether the
// phone hides some of them from Flint.
final installedAppsProvider =
    FutureProvider.autoDispose<({List<Package> apps, bool restricted})>((
      ref,
    ) async {
      final io = ref.watch(profileEditorIoProvider);
      final apps = (await io.installedApps()).where((p) => p.internet).toList()
        ..sort(
          (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
        );
      return (apps: apps, restricted: await io.appListRestricted());
    });

final geoCategoriesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(profileEditorIoProvider).geoCategories(),
);
