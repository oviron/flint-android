import 'dart:async';
import 'dart:convert';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';

/// The answer of a call that changes or checks a config when the core did
/// not reply at all: never a success.
const coreNoReply = 'No reply from the core';

/// The core did not answer a read: unlike an empty answer, it says nothing
/// about the profile.
class CoreNoAnswer implements Exception {
  final String method;

  const CoreNoAnswer(this.method);

  @override
  String toString() => coreNoReply;
}

mixin CoreInterface {
  Future<bool> init(InitParams params);

  /// Connects the service and hands it [state], what it runs a tunnel by.
  Future<String> preload(SharedState state);

  Future<bool> shutdown(bool isUser);

  Future<bool> get isInit;

  Future<String> validateConfig(String path);

  /// Whether the core compiles [filter], a `filter` or `exclude-filter` of a
  /// group or a subscription, as a start would: '' when it does, else why
  /// not.
  Future<String> validateFilter(String filter);

  Future<Result<dynamic>> getConfig(String path);

  Future<String> asyncTestDelay(String url, String proxyName);

  /// Measures the named groups and their nested groups the way the core picks,
  /// re-seating each unpinned url-test group on its fastest member.
  Future<String> testGroups(List<String> groupNames, String defaultTestUrl);

  /// Probe exit-IP for the default route. `mode` is the Dart-side value
  /// ('rule'/'global'/'direct') passed to avoid a race with mihomo's
  /// debounced config sync.
  Future<String> probeCurrentProxyIp({String mode = ''});

  Future<String> updateConfig(UpdateParams updateParams);

  Future<String> setupConfig(SetupParams setupParams);

  Future<ProxiesData> getProxies();

  Future<String> changeProxy(ChangeProxyParams changeProxyParams);

  Future<bool> startListener();

  Future<bool> stopListener();

  Future<String> getExternalProviders();

  Future<String> getExternalProvider(String name, String type);

  Future<String> updateGeoDatabases();

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  });

  Future<String> updateExternalProvider(String name, String type);

  FutureOr<String> getTraffic();

  FutureOr<String> getTotalTraffic();

  FutureOr<String> getCountryCode(String ip);

  FutureOr<String> getMemory();

  Future<void> resetTraffic();

  FutureOr<void> startLog();

  FutureOr<void> stopLog();

  FutureOr<void> setLogcatLevel(LogLevel level);

  FutureOr<void> setFileLevel(LogLevel level);

  FutureOr<void> setFileEnabled(bool enabled);

  FutureOr<void> setLogFilePath(String path);

  FutureOr<void> forwardHostLog({
    required LogLevel level,
    required String tag,
    required String payload,
  });

  Future<bool> crash();

  FutureOr<String> getConnections();

  FutureOr<bool> subscribeConnections();

  FutureOr<bool> unsubscribeConnections();

  FutureOr<bool> closeConnection(String id);

  FutureOr<String> deleteFile(String path);

  FutureOr<bool> closeAllConnections();

  FutureOr<String> getDnsQueries();

  FutureOr<bool> clearDnsQueries();

  FutureOr<bool> resetConnections();
}

abstract class CoreHandlerInterface with CoreInterface {
  Completer<dynamic> get completer;

  /// Forgets a core whose process died: the next start connects afresh.
  /// Nothing is asked of the dead service, and its binding is not touched:
  /// a recovery start may be binding the new one already.
  void markLost();

  FutureOr<bool> destroy();

  Future<T?> _invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    try {
      await completer.future.timeout(const Duration(seconds: 10));
    } catch (e) {
      commonPrint.log(
        'Invoke pre ${method.name} timeout ${errorText(e)}',
        logLevel: LogLevel.error,
      );
      return null;
    }
    if (kDebugMode && watchExecution) {
      commonPrint.log('Invoke ${method.name} ${DateTime.now()}');
    }

    return await utils.handleWatch(
      function: () async {
        return await invoke<T>(method: method, data: data, timeout: timeout);
      },
      onWatch: (data, elapsedMilliseconds) {
        commonPrint.log('Invoke ${method.name} ${elapsedMilliseconds}ms');
      },
    );
  }

  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  });

  Future<T> parseResult<T>(ActionResult result) async {
    return switch (result.method) {
      // Their data is an error message when the code says so.
      ActionMethod.getConfig ||
      ActionMethod.getCountryCode ||
      ActionMethod.updateGeoDatabases => result.toResult as T,
      _ => result.data as T,
    };
  }

  @override
  Future<bool> init(InitParams params) async {
    return await _invoke<bool>(
          method: ActionMethod.initClash,
          data: json.encode(params),
        ) ??
        false;
  }

  @override
  Future<bool> shutdown(bool isUser);

  /// Closes every connection the core holds, then stops it: a restart the
  /// open connections lived through would not be one.
  Future<bool> shutdownClosingConnections(bool isUser) async {
    // A core not connected holds none, and asking would wait for it.
    if (completer.isCompleted) await closeAllConnections();
    return shutdown(isUser);
  }

  @override
  Future<bool> get isInit async {
    return await _invoke<bool>(method: ActionMethod.getIsInit) ?? false;
  }

  // No reply is no verdict: [coreNoReply], which callers take as a refusal,
  // never '' (taken).
  @override
  Future<String> validateConfig(String path) async {
    return await _invoke<String>(
          method: ActionMethod.validateConfig,
          data: path,
        ) ??
        coreNoReply;
  }

  // No reply is no verdict either: the filter is not taken as compiling.
  @override
  Future<String> validateFilter(String filter) async {
    return await _invoke<String>(
          method: ActionMethod.validateFilter,
          data: filter,
        ) ??
        coreNoReply;
  }

  // No reply leaves it unknown whether the core took the change: it is not
  // kept, as for a refusal.
  @override
  Future<String> updateConfig(UpdateParams updateParams) async {
    return await _invoke<String>(
          method: ActionMethod.updateConfig,
          data: json.encode(updateParams),
        ) ??
        coreNoReply;
  }

  @override
  Future<Result<dynamic>> getConfig(String path) async {
    final res = await _invoke(method: ActionMethod.getConfig, data: path);
    // No reply is no profile: an empty one would build a config without
    // routes, whose unmatched traffic goes direct.
    if (res == null) throw const CoreNoAnswer('getConfig');
    return res;
  }

  // No reply leaves it unknown which config the core is on, so it is not a
  // success; [coreNoReply] tells it from a refusal of the config.
  @override
  Future<String> setupConfig(SetupParams setupParams) async {
    return await _invoke<String>(
          method: ActionMethod.setupConfig,
          data: json.encode(setupParams),
        ) ??
        coreNoReply;
  }

  @override
  Future<bool> crash() async {
    return await _invoke<bool>(method: ActionMethod.crash) ?? false;
  }

  // Every database the running config uses, one at a time with the core's
  // own schedule; '' when done.
  @override
  Future<String> updateGeoDatabases() async {
    final result = await _invoke<Result<dynamic>>(
      method: ActionMethod.updateGeoDatabases,
    );
    return result == null ? coreNoReply : geoUpdateAnswer(result);
  }

  @override
  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) async {
    return await _invoke<String>(
          method: ActionMethod.sideLoadExternalProvider,
          data: json.encode({'providerName': providerName, 'data': data}),
        ) ??
        '';
  }

  @override
  Future<bool> resetConnections() async {
    return await _invoke<bool>(method: ActionMethod.resetConnections) ?? false;
  }

  @override
  Future<String> deleteFile(String path) async {
    return await _invoke<String>(method: ActionMethod.deleteFile, data: path) ??
        '';
  }

  Future<void>? _trafficReset;

  @override
  // Awaited on the stop path; a hung core must not hold it for the 3 min default.
  Future<void> resetTraffic() => _trafficReset = _invoke(
    method: ActionMethod.resetTraffic,
  ).withTimeout(timeout: const Duration(seconds: 5), onTimeout: () => null);

  // A start waits on this so the previous stop's reset cannot zero the new session.
  Future<void> get pendingTrafficReset => _trafficReset ?? Future.value();

  @override
  void startLog() {
    _invoke(method: ActionMethod.startLog);
  }

  @override
  void stopLog() {
    _invoke<bool>(method: ActionMethod.stopLog);
  }

  @override
  void setLogcatLevel(LogLevel level) {
    _invoke(method: ActionMethod.setLogcatLevel, data: level.index);
  }

  @override
  void setFileLevel(LogLevel level) {
    _invoke(method: ActionMethod.setFileLevel, data: level.index);
  }

  @override
  void setFileEnabled(bool enabled) {
    _invoke(method: ActionMethod.setFileEnabled, data: enabled);
  }

  @override
  void setLogFilePath(String path) {
    _invoke(method: ActionMethod.setLogFilePath, data: path);
  }

  @override
  void forwardHostLog({
    required LogLevel level,
    required String tag,
    required String payload,
  }) {
    _invoke(
      method: ActionMethod.forwardHostLog,
      data: json.encode({'level': level.index, 'tag': tag, 'payload': payload}),
    );
  }

  @override
  Future<bool> startListener() async {
    return await _invoke<bool>(method: ActionMethod.startListener) ?? false;
  }

  @override
  Future<bool> stopListener() async {
    return await _invoke<bool>(method: ActionMethod.stopListener) ?? false;
  }

  @override
  Future<String> getCountryCode(String ip) async {
    final result = await _invoke<Result<dynamic>>(
      method: ActionMethod.getCountryCode,
      data: ip,
    );
    // A core without a readable MMDB says why instead of a code.
    if (result == null || result.isError) {
      if (result != null) {
        commonPrint.log(
          'getCountryCode: ${result.message}',
          logLevel: LogLevel.warning,
        );
      }
      return '';
    }
    final code = result.data;
    return code is String ? code : '';
  }

  @override
  Future<String> getExternalProviders() async {
    return await _invoke<String>(method: ActionMethod.queryExternalProviders) ??
        '[]';
  }

  @override
  Future<String> getExternalProvider(String name, String type) async {
    return await _invoke<String>(
          method: ActionMethod.getExternalProvider,
          data: json.encode({'name': name, 'type': type}),
        ) ??
        '';
  }

  @override
  Future<String> updateExternalProvider(String name, String type) async {
    return await _invoke<String>(
          method: ActionMethod.updateExternalProvider,
          data: json.encode({'name': name, 'type': type}),
        ) ??
        '';
  }

  @override
  Future<String> getConnections() async {
    return await _invoke<String>(method: ActionMethod.getConnections) ?? '';
  }

  @override
  Future<bool> subscribeConnections() async {
    return await _invoke<bool>(method: ActionMethod.subscribeConnections) ??
        false;
  }

  @override
  Future<bool> unsubscribeConnections() async {
    return await _invoke<bool>(method: ActionMethod.unsubscribeConnections) ??
        false;
  }

  @override
  Future<bool> closeConnection(String id) async {
    return await _invoke<bool>(
          method: ActionMethod.closeConnection,
          data: id,
        ) ??
        false;
  }

  @override
  Future<bool> closeAllConnections() async {
    return await _invoke<bool>(method: ActionMethod.closeAllConnections) ??
        false;
  }

  @override
  Future<String> getDnsQueries() async {
    return await _invoke<String>(method: ActionMethod.getDnsQueries) ?? '';
  }

  @override
  Future<bool> clearDnsQueries() async {
    return await _invoke<bool>(method: ActionMethod.clearDnsQueries) ?? false;
  }
}

/// The core's answer to updateGeoDatabases as the app says it: '' when every
/// database in use was checked, else what failed. The core answers a list of
/// `{type, file, updated, error}`, one per database; an error code carries
/// its message.
String geoUpdateAnswer(Result<dynamic> result) {
  if (result.isError) return result.message;
  final files = result.data;
  if (files is! List) return '';
  return [
    for (final file in files)
      if (file is Map && '${file['error'] ?? ''}'.isNotEmpty)
        '${file['type']}: ${file['error']}',
  ].join('\n');
}
