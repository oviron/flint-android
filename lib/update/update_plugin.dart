import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/common/system.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flint/update/update_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum ApkInstallResult { installed, cancelled }

class UpdatePlugin implements DirectHttpTransport {
  static final UpdatePlugin instance = UpdatePlugin._();

  final MethodChannel _channel = const MethodChannel('$packageName/update');
  final Map<String, void Function(int received, int total)> _progressListeners =
      {};
  int _nextDownloadId = 0;

  UpdatePlugin._() {
    _channel.setMethodCallHandler(_handleInboundCall);
  }

  Future<dynamic> _handleInboundCall(MethodCall call) async {
    if (call.method == UpdateMethod.downloadProgress) {
      final args = call.arguments;
      if (args is Map) {
        final id = args['id'];
        final received = args['received'];
        final total = args['total'];
        if (id is String && received is num && total is num) {
          _progressListeners[id]?.call(received.toInt(), total.toInt());
        }
      }
      return null;
    }
    throw MissingPluginException();
  }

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

  @override
  Future<DirectGetResponse> directGet({
    required String url,
    required Map<String, String> headers,
    CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) {
      throw _cancelled(url);
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        UpdateMethod.directGet,
        {'url': url, 'headers': headers},
      );
      if (cancelToken?.isCancelled == true) {
        throw _cancelled(url);
      }
      final statusCode = (raw?['statusCode'] as num?)?.toInt() ?? 0;
      final body = raw?['body'] as String? ?? '';
      return DirectGetResponse(statusCode: statusCode, body: body);
    } on PlatformException catch (e) {
      throw mapPlatformError(e, url);
    }
  }

  @override
  Future<DirectDownloadResponse> directDownload({
    required String url,
    required String destPath,
    required String userAgent,
    required int maxBytes,
    required int expectedSize,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    if (cancelToken?.isCancelled == true) {
      throw _cancelled(url);
    }
    final id = 'dl-${++_nextDownloadId}';
    if (onProgress != null) {
      _progressListeners[id] = onProgress;
    }
    var completed = false;
    if (cancelToken != null) {
      unawaited(
        cancelToken.whenCancel.then((_) {
          if (!completed) {
            unawaited(_cancelDirectDownload(id));
          }
        }),
      );
    }
    try {
      final raw = await _channel
          .invokeMapMethod<String, dynamic>(UpdateMethod.directDownload, {
            'id': id,
            'url': url,
            'destPath': destPath,
            'userAgent': userAgent,
            'maxBytes': maxBytes,
            'expectedSize': expectedSize,
          });
      if (cancelToken?.isCancelled == true) {
        throw _cancelled(url);
      }
      final statusCode = (raw?['statusCode'] as num?)?.toInt() ?? 0;
      final bytes = (raw?['bytes'] as num?)?.toInt() ?? 0;
      final body = raw?['body'] as String? ?? '';
      return DirectDownloadResponse(
        statusCode: statusCode,
        bytes: bytes,
        body: body,
      );
    } on PlatformException catch (e) {
      if (cancelToken?.isCancelled == true) {
        throw _cancelled(url);
      }
      throw mapPlatformError(e, url);
    } finally {
      completed = true;
      _progressListeners.remove(id);
    }
  }

  Future<void> _cancelDirectDownload(String id) async {
    try {
      await _channel.invokeMethod<bool>(UpdateMethod.cancelDirectDownload, {
        'id': id,
      });
    } catch (e) {
      // The download is let go of either way; its progress is not heard.
      commonPrint.log('cancel update download: ${errorText(e)}');
    }
  }

  static DioException _cancelled(String url) {
    return DioException.requestCancelled(
      requestOptions: RequestOptions(path: url),
      reason: 'cancelled',
    );
  }

  /// The reason a refused install stands for, from the code the native
  /// side (UpdatePlugin.kt, UpdateInstallReceiver.kt) answers with. Null
  /// where there is nothing to say beyond that the install failed, and for
  /// a release that needs a newer Android, which is told apart.
  static UpdateException? mapInstallError(PlatformException e) {
    final failure = switch (e.code) {
      'verification_blocked' => switch (e.details) {
        {'reason': 'network'} => UpdateFailure.verificationOffline,
        _ => UpdateFailure.verificationBlocked,
      },
      'verification_failed' => UpdateFailure.notThisApp,
      'permission_denied' => UpdateFailure.permission,
      'already_installing' => UpdateFailure.busy,
      // The installer's own refusals (UpdateInstallReceiver.installFailure).
      'install_blocked' => UpdateFailure.installBlocked,
      'install_storage' => UpdateFailure.storage,
      'install_incompatible' => UpdateFailure.incompatible,
      // Another package in the way: a build signed otherwise, or not newer.
      'install_conflict' => UpdateFailure.notThisApp,
      _ => null,
    };
    return failure == null
        ? null
        : UpdateException(failure, '${e.code}: ${e.message}');
  }

  /// The error a native download failure stands for. The native message
  /// stays in the exception for the logs; what the person reads comes from
  /// the reason.
  @visibleForTesting
  static Object mapPlatformError(PlatformException e, String url) {
    final msg = e.message ?? 'Network error';
    UpdateException refused(UpdateFailure failure) =>
        UpdateException(failure, '${e.code}: $msg');
    return switch (e.code) {
      'cancelled' => _cancelled(url),
      'tls_error' => HandshakeException(msg),
      'storage_error' || 'invalid_path' => refused(UpdateFailure.storage),
      'size_limit' => refused(UpdateFailure.tooLarge),
      'untrusted_url' || 'redirect_error' => refused(UpdateFailure.untrusted),
      'invalid_args' => refused(UpdateFailure.invalid),
      _ => SocketException(msg),
    };
  }
}

final updatePlugin = system.isAndroid ? UpdatePlugin.instance : null;
