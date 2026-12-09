import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/material.dart';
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

  Future<List<String>> getChinaPackageNames() async {
    final packageNamesString = await methodChannel.invokeMethod<String>(
      AppMethod.getChinaPackageNames,
    );
    final List<dynamic> packageNamesRaw =
        await packageNamesString?.commonToJSON<List<dynamic>>() ?? [];
    return packageNamesRaw.map((e) => e.toString()).toList();
  }

  Future<bool> requestLocalNetworkPermission() async {
    return await methodChannel.invokeMethod<bool>(
          AppMethod.requestLocalNetworkPermission,
        ) ??
        false;
  }

  Future<bool> openFile(String path) async {
    return await methodChannel.invokeMethod<bool>(AppMethod.openFile, {
          'path': path,
        }) ??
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
  /// those missing only; the names copied.
  Future<List<String>> seedGeoDatabases() async =>
      await methodChannel.invokeListMethod<String>(
        AppMethod.seedGeoDatabases,
      ) ??
      const [];

  /// Asks once for the exemption from battery optimization; the system's
  /// dialog, if Android shows one.
  Future<void> requestBatteryExemption() async {
    await methodChannel.invokeMethod<bool>(AppMethod.requestBatteryExemption);
  }
}

final app = system.isAndroid ? App() : null;
