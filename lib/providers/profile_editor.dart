import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_undo.dart';
import 'package:flint/profile_routing/rule_place.dart';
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

  // The profile's file; null when it has none.
  Future<String?> routingText(int profileId);

  // As [writeRouting], with the whole text of the file.
  Future<String?> writeRoutingText(int profileId, String text);

  // Switches which apps enter the tunnel; each mode keeps its own app list.
  Future<String?> switchTunnelMode(int profileId, TunnelMode mode);

  // The app lists of the modes not in use.
  AppFilterStash? appFilterStash(int profileId);

  void putAppFilterStash(int profileId, AppFilterStash? stash);

  Future<List<Package>> installedApps();

  // True when the phone hides installed apps until a permission is granted.
  Future<bool> appListRestricted();

  void putProfile(Profile profile);

  // Downloads the subscription again, from [url] when it is a new link.
  // Returns why it was not kept, or null.
  Future<String?> updateProfile(int profileId, {String? url});

  // The text of a file the person picks; null when nothing was picked.
  Future<String?> pickProfileText();

  // Replaces the profile's file with [yaml], and applies it when the profile
  // is in use. Returns the core's refusal, or null.
  Future<String?> replaceProfileYaml(int profileId, String yaml);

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
  Future<String?> routingText(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return await file.exists() ? file.readAsString() : null;
  }

  @override
  Future<String?> writeRoutingText(int profileId, String text) =>
      appController.writeRoutingText(profileId, (_) => text);

  @override
  Future<String?> switchTunnelMode(int profileId, TunnelMode mode) =>
      appController.applyTunnelModeSwitch(profileId, mode);

  @override
  AppFilterStash? appFilterStash(int profileId) =>
      appController.appFilterStash(profileId);

  @override
  void putAppFilterStash(int profileId, AppFilterStash? stash) =>
      appController.putAppFilterStash(profileId, stash);

  @override
  Future<List<Package>> installedApps() => appController.getPackages();

  @override
  Future<bool> appListRestricted() async =>
      await app?.isInstalledAppsPermissionMissing() ?? false;

  @override
  void putProfile(Profile profile) => appController.putProfile(profile);

  @override
  Future<String?> updateProfile(int profileId, {String? url}) =>
      appController.whileUpdating(
        profileId,
        () => appController.updateProfileChecked(profileId, url: url),
      );

  @override
  Future<String?> pickProfileText() async {
    final bytes = (await picker.pickFile())?.bytes;
    return bytes == null ? null : utf8.decode(bytes);
  }

  @override
  Future<String?> replaceProfileYaml(int profileId, String yaml) =>
      appController.replaceProfileYaml(profileId, yaml);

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

// A tunnel mode switch: the profile on both sides of it, and its file when
// the switch changed it, to go back.
typedef ModeSwitch = ({
  RoutingModel before,
  RoutingModel after,
  AppFilterStash? stash,
  FileChange? written,
});

// How an edit went; [written] is null when it changed no file.
typedef RoutingEdit = ({String? error, FileChange? written});

// The routing of one profile as the editor shows it. Every change goes
// through [apply], which reads the file as it is now, so two screens and an
// undo never overwrite each other's edits.
class ProfileRouting extends AsyncNotifier<RoutingModel> {
  final int profileId;

  ProfileRouting(this.profileId);

  // Kept apart from `ref`, so an edit under way when the screen closes still
  // reaches the file.
  late ProfileEditorIo _io;
  late SerialQueue _queue;

  // Shown already, not in the file yet.
  final _pending = <RoutingChange>[];

  @override
  Future<RoutingModel> build() {
    _io = ref.watch(profileEditorIoProvider);
    _queue = ref.watch(profileQueueProvider);
    return _io.readRouting(profileId);
  }

  // Applies [change] to the profile on disk and keeps the result once the
  // core accepts it. Returns the core's refusal, or null; a null change is a
  // no-op. The screen shows the change at once (a swiped or dragged rule
  // must not come back while the core checks it), then what the file holds:
  // it may order the rules differently, and it keeps the old ones when the
  // core refuses the change.
  Future<String?> apply(RoutingChange change) async =>
      (await edit(change)).error;

  // [apply], telling what it did to the file.
  Future<RoutingEdit> edit(RoutingChange change) => _edit(change, (text) async {
    final next = change(await _io.readRouting(profileId));
    return next == null ? null : _io.writeRouting(profileId, next);
  });

  // Takes back what an edit has [written]: to the file as it was, or with
  // [undo] when the file changed since (see [undoneFile]).
  Future<String?> undo(RoutingChange undo, FileChange? written) async {
    if (written == null) return apply(undo);
    final result = await _edit(undo, (text) async {
      final next = text == null ? null : undoneFile(text, written, undo);
      return next == null ? null : _io.writeRoutingText(profileId, next);
    });
    return result.error;
  }

  Future<RoutingEdit> _edit(
    RoutingChange change,
    Future<String?> Function(String? text) write,
  ) {
    _pending.add(change);
    if (ref.mounted) {
      if (state.value case final shown?) {
        state = AsyncData(change(shown) ?? shown);
      }
    }
    return _run(() async {
      FileChange? written;
      final error = await _try(() async {
        final before = await _io.routingText(profileId);
        final error = await write(before);
        final after = await _io.routingText(profileId);
        if (before != null && after != null && before != after) {
          written = (before: before, after: after);
        }
        return error;
      });
      _pending.remove(change);
      await reload();
      return (error: error, written: written);
    });
  }

  // Switches the tunnel mode; [done] is null when [error] says why not.
  Future<({ModeSwitch? done, String? error})> switchTunnelMode(
    TunnelMode mode,
  ) => _run(() async {
    ModeSwitch? done;
    final error = await _try(() async {
      final before = await _io.readRouting(profileId);
      final text = await _io.routingText(profileId);
      final stash = _io.appFilterStash(profileId);
      final error = await _io.switchTunnelMode(profileId, mode);
      if (error != null) return error;
      final after = await _io.readRouting(profileId);
      final changed = await _io.routingText(profileId);
      done = (
        before: before,
        after: after,
        stash: stash,
        written: text != null && changed != null && text != changed
            ? (before: text, after: changed)
            : null,
      );
      return null;
    });
    await reload();
    return (done: done, error: error);
  });

  // Takes a switch back as any edit is ([undoneFile]), unless the mode was
  // switched again since.
  Future<String?> undoTunnelMode(ModeSwitch s) => _run(() async {
    final error = await _try(() async {
      RoutingModel? undo(RoutingModel now) =>
          now.tunnelMode == s.after.tunnelMode
          ? now.withModeUndone(before: s.before, after: s.after)
          : null;
      final String? error;
      final text = await _io.routingText(profileId);
      if (s.written case final written? when text != null) {
        final next = undoneFile(text, written, undo);
        if (next == null) return null;
        error = await _io.writeRoutingText(profileId, next);
      } else {
        final next = undo(await _io.readRouting(profileId));
        if (next == null) return null;
        error = await _io.writeRouting(profileId, next);
      }
      if (error == null) _io.putAppFilterStash(profileId, s.stash);
      return error;
    });
    await reload();
    return error;
  });

  // Downloads the subscription again, from [url] when it is a new link; the
  // edits wait for it.
  Future<String?> updateSubscription({String? url}) => _run(() async {
    final error = await _try(() => _io.updateProfile(profileId, url: url));
    await reload();
    return error;
  });

  Future<T> _run<T>(Future<T> Function() task) => _queue.run(task);

  Future<String?> _try(Future<String?> Function() task) async {
    try {
      return await task();
    } catch (e) {
      return errorText(e);
    }
  }

  // Replaces the whole file with one the person picks. The picker is open
  // outside the lane, so applies and other writes go on meanwhile.
  Future<FileReplacement> replaceFile(Profile profile) async {
    final String? text;
    try {
      text = await _io.pickProfileText();
    } catch (e) {
      return (replaced: false, error: errorText(e));
    }
    if (text == null) return (replaced: false, error: null);
    return _run(() async {
      final error = await _try(() => _io.replaceProfileYaml(profile.id, text!));
      await reload();
      return (replaced: error == null, error: error);
    });
  }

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
