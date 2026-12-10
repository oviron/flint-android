import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class App {
  static App? _instance;
  late MethodChannel methodChannel;
  Function()? onExit;

  void Function(String id)? _onUnderlyingNetwork;
  var _heardUnderlying = false;

  /// Hears the identity of the networks under the VPN: the one now, which
  /// was told before anyone listened, then each change.
  void listenUnderlyingNetwork(void Function(String id) heard) {
    _onUnderlyingNetwork = heard;
    _heardUnderlying = false;
    unawaited(
      methodChannel
          .invokeMethod<String>(AppMethod.getUnderlyingNetwork)
          .then((id) {
            // A change told meanwhile is newer than this answer.
            if (!_heardUnderlying && id != null) heard(id);
          })
          .catchError((Object _) {}),
    );
  }

  App._internal() {
    methodChannel = const MethodChannel('$packageName/app');
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case AppMethod.exit:
          if (onExit != null) {
            await onExit!();
          }
        case AppMethod.underlyingNetwork:
          _heardUnderlying = true;
          _onUnderlyingNetwork?.call(call.arguments as String? ?? '');
        default:
          throw MissingPluginException();
      }
    });
  }

  factory App() {
    _instance ??= App._internal();
    return _instance!;
  }

  /// The ports our running core holds, by the claim kept for its process.
  Future<List<int>?> getCorePorts() =>
      methodChannel.invokeListMethod<int>(AppMethod.getCorePorts);

  /// A call made our core open its port: the ports it holds now.
  Future<void> setCorePorts(Set<int> ports) =>
      methodChannel.invokeMethod<bool>(AppMethod.setCorePorts, ports.toList());

  /// The Android API level the app runs on.
  Future<int> getSdkInt() async =>
      await methodChannel.invokeMethod<int>(AppMethod.getSdkInt) ?? 0;

  Future<bool?> moveTaskToBack() async {
    return await methodChannel.invokeMethod<bool>(AppMethod.moveTaskToBack);
  }

  Future<List<Package>> getPackages() async {
    final packagesString = await methodChannel.invokeMethod<String>(
      AppMethod.getPackages,
    );
    final List<dynamic> packagesRaw =
        (await packagesString?.commonToJSON<List<dynamic>>()) ?? [];
    return packagesRaw.map((e) => Package.fromJson(e)).toSet().toList();
  }

  Future<bool> isInstalledAppsPermissionMissing() async {
    return await methodChannel.invokeMethod<bool>(
          AppMethod.isInstalledAppsPermissionMissing,
        ) ??
        false;
  }

  Future<bool> requestLocalNetworkPermission() async {
    return await methodChannel.invokeMethod<bool>(
          AppMethod.requestLocalNetworkPermission,
        ) ??
        false;
  }

  final Map<String, Future<ImageProvider?>> _packageIcons = {};

  // Keyed by package so a rebuilt row reuses the same Future instead of
  // making another platform round trip.
  Future<ImageProvider?> getPackageIcon(String packageName) {
    return _packageIcons[packageName] ??= _loadPackageIcon(packageName);
  }

  Future<ImageProvider?> _loadPackageIcon(String packageName) async {
    try {
      final path = await methodChannel.invokeMethod<String>(
        AppMethod.getPackageIcon,
        {'packageName': packageName},
      );
      return path == null ? null : FileImage(File(path));
    } on Exception catch (e) {
      commonPrint.log('getPackageIcon $packageName: ${errorText(e)}');
      return null;
    }
  }

  Future<bool?> tip(String? message) async {
    return await methodChannel.invokeMethod<bool>(AppMethod.tip, {
      'message': '$message',
    });
  }

  Future<bool?> initShortcuts() async {
    return await methodChannel.invokeMethod<bool>(
      AppMethod.initShortcuts,
      appLocalizations.toggle,
    );
  }

  Future<bool?> updateExcludeFromRecents(bool value) async {
    return await methodChannel.invokeMethod<bool>(
      AppMethod.updateExcludeFromRecents,
      {'value': value},
    );
  }

  /// Whether live updates exist here (Android 16 QPR1+) and the system lets
  /// Flint post them. A missing or failed call is «unsupported».
  Future<({bool supported, bool allowed})> getLiveUpdateState() async {
    try {
      final m = await methodChannel.invokeMapMethod<String, Object?>(
        AppMethod.getLiveUpdateState,
      );
      return (
        supported: m?['supported'] == true,
        allowed: m?['allowed'] == true,
      );
    } on Exception {
      return (supported: false, allowed: false);
    }
  }

  /// Opens the system page where live updates are allowed for Flint.
  Future<bool> openLiveUpdateSettings() async {
    try {
      return await methodChannel.invokeMethod<bool>(
            AppMethod.openLiveUpdateSettings,
          ) ??
          false;
    } on Exception {
      return false;
    }
  }

  Future<bool?> isAutoStartEnabled() {
    return methodChannel.invokeMethod<bool>(AppMethod.isAutoStartEnabled);
  }

  Future<bool?> setAutoStartEnabled(bool enabled) {
    return methodChannel.invokeMethod<bool>(
      AppMethod.setAutoStartEnabled,
      enabled,
    );
  }

  Future<String?> getLogDirectory() async {
    return await methodChannel.invokeMethod<String>(AppMethod.getLogDirectory);
  }

  /// Asks the system to offer adding the Quick Settings tile. Negative codes are
  /// ours (unsupported platform / no activity); non-negative ones come from
  /// `StatusBarManager`, where 1 and 2 both mean the tile is in place.
  Future<int> requestAddTile(String label) async {
    return await methodChannel.invokeMethod<int>(
          AppMethod.requestAddTile,
          label,
        ) ??
        -1;
  }

  Future<HealthStats?> getHealthStats() async {
    return HealthStats.tryParse(
      await methodChannel.invokeMethod<String>(AppMethod.getHealthStats),
    );
  }

  Future<bool> isPirateIconEnabled() async {
    return await methodChannel.invokeMethod<bool>(
          AppMethod.isPirateIconEnabled,
        ) ??
        false;
  }

  Future<bool?> setPirateIconEnabled(bool enabled) {
    return methodChannel.invokeMethod<bool>(
      AppMethod.setPirateIconEnabled,
      enabled,
    );
  }

  /// Copies the geo databases the APK carries where the core reads them,
  /// those missing only. Throws when one cannot be copied (a full storage).
  Future<List<String>> seedGeoDatabases() async {
    final answer = await methodChannel.invokeMapMethod<String, Object?>(
      AppMethod.seedGeoDatabases,
    );
    final failed = (answer?['failed'] as Map?) ?? const {};
    if (failed.isNotEmpty) {
      commonPrint.log('geo seed: $failed', logLevel: LogLevel.warning);
      throw appLocalizations.geoSeedFailed;
    }
    return [...?(answer?['seeded'] as List?)?.cast<String>()];
  }

  /// Takes the lock on config.yaml and the snapshot accepted with it that a
  /// start without the app and the network rules' switch take too, for one
  /// change of what the core runs: the id of the hold. A candidate left by a
  /// process that died goes back first.
  Future<int> holdConfig() async =>
      (await methodChannel.invokeMethod<int>(AppMethod.holdConfig))!;

  /// Puts [yaml] in place of config.yaml under hold [id] while the core
  /// decides on it, with the [snapshot] accepted with it if the core takes it.
  Future<bool> beginConfigApply(
    int id,
    String yaml,
    AcceptedSnapshot snapshot,
  ) async =>
      await methodChannel.invokeMethod<bool>(AppMethod.beginConfigApply, {
        'id': id,
        'yaml': yaml,
        'snapshot': jsonEncode(snapshot),
      }) ??
      false;

  /// Keeps the candidate of hold [id] and its snapshot ([keep]), or puts back
  /// what was there, marking what the core runs as not known when it never
  /// answered ([unknown]); then lets go.
  Future<bool> endConfigApply(
    int id, {
    required bool keep,
    bool unknown = false,
  }) async =>
      await methodChannel.invokeMethod<bool>(AppMethod.endConfigApply, {
        'id': id,
        'keep': keep,
        'unknown': unknown,
      }) ??
      false;

  /// Writes [yaml], a change the core took under hold [id], as config.yaml
  /// with the [snapshot] that goes with it.
  Future<bool> writeStartConfig(
    int id,
    String yaml,
    AcceptedSnapshot snapshot,
  ) async =>
      await methodChannel.invokeMethod<bool>(AppMethod.writeStartConfig, {
        'id': id,
        'yaml': yaml,
        'snapshot': jsonEncode(snapshot),
      }) ??
      false;

  /// Replaces the accepted snapshot under hold [id] with [snapshot], for the
  /// config in place; with [onlyIfAbsent], only when none was accepted yet.
  Future<bool> writeAccepted(
    int id,
    AcceptedSnapshot snapshot, {
    bool onlyIfAbsent = false,
  }) async =>
      await methodChannel.invokeMethod<bool>(AppMethod.writeAccepted, {
        'id': id,
        'snapshot': jsonEncode(snapshot),
        'onlyIfAbsent': onlyIfAbsent,
      }) ??
      false;

  /// Puts [paths], files and directories, on disk: data and directory
  /// entries survive a power loss once this returns. Dart cannot sync a
  /// directory itself.
  Future<void> syncFiles(List<String> paths) =>
      methodChannel.invokeMethod<void>(AppMethod.syncFiles, {'paths': paths});

  /// Lets go of hold [id]; a candidate it never settled goes back.
  Future<bool> releaseConfig(int id) async =>
      await methodChannel.invokeMethod<bool>(AppMethod.releaseConfig, {
        'id': id,
      }) ??
      false;

  /// Asks once for the exemption from battery optimization; the system's
  /// dialog, if Android shows one.
  Future<void> requestBatteryExemption() async {
    await methodChannel.invokeMethod<bool>(AppMethod.requestBatteryExemption);
  }
}

final app = system.isAndroid ? App() : null;
