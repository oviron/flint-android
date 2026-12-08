import 'dart:async';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Everything the profile editor reads from and writes to the world outside
// its screens, so tests can stand in for the profile file, the core and the
// phone.
abstract interface class ProfileEditorIo {
  Future<RoutingModel> readRouting(int profileId);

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

  // Replaces the file of a local profile with one the person picks; false
  // when nothing was picked.
  Future<bool> replaceProfileFile(Profile profile);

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
  Future<bool> replaceProfileFile(Profile profile) async {
    final file = await picker.pickerFile();
    final Uint8List? bytes = file?.bytes;
    if (bytes == null) return false;
    await appController.saveProfileFile(profile, bytes);
    return true;
  }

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

// The routing of one profile as the editor shows it. Every change goes
// through [apply], which reads the file as it is now, so two screens and an
// undo never overwrite each other's edits.
class ProfileRouting extends AsyncNotifier<RoutingModel> {
  final int profileId;

  ProfileRouting(this.profileId);

  Future<void> _queue = Future.value();

  ProfileEditorIo get _io => ref.read(profileEditorIoProvider);

  @override
  Future<RoutingModel> build() =>
      ref.watch(profileEditorIoProvider).readRouting(profileId);

  // Applies [change] to the profile on disk and keeps the result once the
  // core accepts it. Returns the core's refusal, or null; a null change is a
  // no-op. The screen shows the change at once (a swiped or dragged rule
  // must not come back while the core checks it); a refusal puts the file's
  // state back. Changes run one after another.
  Future<String?> apply(RoutingModel? Function(RoutingModel) change) {
    if (state.value case final shown?) {
      if (change(shown) case final preview?) state = AsyncData(preview);
    }
    final done = Completer<String?>();
    _queue = _queue.then((_) async {
      try {
        final current = await _io.readRouting(profileId);
        final next = change(current);
        if (next == null) {
          if (ref.mounted) state = AsyncData(current);
          return done.complete(null);
        }
        final error = await _io.writeRouting(profileId, next);
        if (ref.mounted) state = AsyncData(error == null ? next : current);
        done.complete(error);
      } catch (e) {
        await reload();
        done.complete('$e');
      }
    });
    return done.future;
  }

  Future<String?> switchTunnelMode(TunnelMode mode) async {
    final error = await _io.switchTunnelMode(profileId, mode);
    await reload();
    return error;
  }

  Future<void> reload() async {
    final next = await AsyncValue.guard(() => _io.readRouting(profileId));
    if (ref.mounted) state = next;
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
