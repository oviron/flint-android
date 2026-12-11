import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class App implements ConfigTransactions {
  static App? _instance;
  late MethodChannel methodChannel;
  Function()? onExit;

  void Function(String id)? _onUnderlyingNetwork;
  var _heardUnderlying = false;

  /// Hears the identity of the networks under the VPN: the one now, which
  /// was told before anyone listened, then each change.
  /// Tells [heard] the network under the VPN now and at each change, until
  /// the function it returns is called.
  void Function() listenUnderlyingNetwork(void Function(String id) heard) {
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
    return () {
      if (identical(_onUnderlyingNetwork, heard)) _onUnderlyingNetwork = null;
    };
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

  /// Whether our core may listen on [port]: free where it binds, now or
  /// within [tries] (null: LocalPort.usable's own count).
  Future<bool?> portUsable(
    int port, {
    required bool lan,
    required String bindAddress,
    int? tries,
  }) => methodChannel.invokeMethod<bool>(AppMethod.portUsable, {
    'port': port,
    'lan': lan,
    'bindAddress': bindAddress,
    'tries': ?tries,
  });

  /// Whether our core answers on [port] where this device reaches it
  /// (LocalPort.answers).
  Future<bool?> portAnswers(
    int port, {
    required bool lan,
    required String bindAddress,
  }) => methodChannel.invokeMethod<bool>(AppMethod.portAnswers, {
    'port': port,
    'lan': lan,
    'bindAddress': bindAddress,
  });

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

  @override
  Future<({ConfigOutcome outcome, int? previousProfileId})> apply({
    required String yaml,
    required AcceptedSnapshot snapshot,
    required SetupParams setup,
    Set<int>? portsIfRan,
  }) async {
    final answer = await _transaction(AppMethod.applyConfig, {
      'yaml': yaml,
      'snapshot': jsonEncode(snapshot),
      'setup': jsonEncode(setup),
      'portsIfRan': ?portsIfRan?.toList(),
    });
    return (
      outcome: ConfigOutcome.fromMap(answer),
      previousProfileId: (answer['previousProfileId'] as num?)?.toInt(),
    );
  }

  @override
  Future<ConfigOutcome> update({
    required int base,
    required UpdateParams params,
    String? yaml,
    AcceptedSnapshot? snapshot,
    Set<int>? portsIfRan,
  }) async => ConfigOutcome.fromMap(
    await _transaction(AppMethod.updateConfig, {
      'base': base,
      'params': jsonEncode(params),
      'yaml': ?yaml,
      if (snapshot != null) 'snapshot': jsonEncode(snapshot),
      'portsIfRan': ?portsIfRan?.toList(),
    }),
  );

  @override
  Future<AcceptedConfig> accepted() async {
    final answer = await _transaction(AppMethod.readAccepted, const {});
    final snapshot = answer['snapshot'];
    return AcceptedConfig(
      generation: (answer['generation'] as num?)?.toInt() ?? 0,
      yaml: answer['yaml'] as String?,
      snapshot: snapshot is String ? _snapshotOf(snapshot) : null,
      unknownOp: (answer['unknownOp'] as num?)?.toInt(),
    );
  }

  @override
  Future<ConfigOutcome> writeAccepted(
    AcceptedSnapshot snapshot, {
    int? base,
    bool onlyIfAbsent = false,
  }) async => ConfigOutcome.fromMap(
    await _transaction(AppMethod.writeAccepted, {
      'snapshot': jsonEncode(snapshot),
      'base': ?base,
      'onlyIfAbsent': onlyIfAbsent,
    }),
  );

  @override
  Future<void> pruneNetworkRulesBundles(Set<String> keep) =>
      methodChannel.invokeMethod<void>(AppMethod.pruneNetworkRulesBundles, {
        'keep': [...keep],
      });

  // One transaction's answer; a call that fails throws why.
  Future<Map<Object?, Object?>> _transaction(
    String method,
    Map<String, Object?> arguments,
  ) async =>
      await methodChannel.invokeMapMethod<Object?, Object?>(
        method,
        arguments,
      ) ??
      const {};

  static AcceptedSnapshot? _snapshotOf(String text) {
    try {
      return switch (jsonDecode(text)) {
        final Map<String, Object?> json => AcceptedSnapshot.fromJson(json),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }

  /// Puts [paths], files and directories, on disk: data and directory
  /// entries survive a power loss once this returns. Dart cannot sync a
  /// directory itself.
  Future<void> syncFiles(List<String> paths) =>
      methodChannel.invokeMethod<void>(AppMethod.syncFiles, {'paths': paths});

  /// Asks once for the exemption from battery optimization; the system's
  /// dialog, if Android shows one.
  Future<void> requestBatteryExemption() async {
    await methodChannel.invokeMethod<bool>(AppMethod.requestBatteryExemption);
  }
}

final app = system.isAndroid ? App() : null;
