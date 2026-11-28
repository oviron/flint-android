import 'package:flint/common/constant.dart';
import 'package:flint/common/system.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';

enum ApkInstallResult { installed, cancelled }

class UpdatePlugin {
  static final UpdatePlugin instance = UpdatePlugin._();

  final MethodChannel _channel = const MethodChannel('$packageName/update');

  UpdatePlugin._();

  Future<List<String>> supportedAbis() async {
    final raw = await _channel.invokeListMethod<String>(
      UpdateMethod.supportedAbis,
    );
    return raw ?? const [];
  }

  Future<bool> canRequestPackageInstalls() async {
    return await _channel.invokeMethod<bool>(
          UpdateMethod.canRequestPackageInstalls,
        ) ??
        false;
  }

  Future<bool> requestInstallPermission() async {
    return await _channel.invokeMethod<bool>(
          UpdateMethod.requestInstallPermission,
        ) ??
        false;
  }

  Future<ApkInstallResult> installApk({
    required String path,
    required String expectedVersion,
  }) async {
    final raw = await _channel.invokeMethod<String>(UpdateMethod.installApk, {
      'path': path,
      'expectedVersion': expectedVersion,
    });
    return raw == 'installed'
        ? ApkInstallResult.installed
        : ApkInstallResult.cancelled;
  }
}

final updatePlugin = system.isAndroid ? UpdatePlugin.instance : null;
