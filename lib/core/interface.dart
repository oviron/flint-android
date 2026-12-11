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

/// The core did not connect in time, so it was not asked at all: unlike a
/// connected core that did not reply, nothing is known of its state.
class CoreNotConnected extends CoreNoAnswer {
  const CoreNotConnected(super.method);
}

/// The core answered a lookup with an error instead of a value, such as a
/// database it cannot read.
class CoreLookupFailed implements Exception {
  final String message;

  const CoreLookupFailed(this.message);

  @override
  String toString() => message;
}

/// The core's calls over a transport, [invoke]: the service's channel in
/// `CoreLib`, a fake in tests. What is shared, waiting for the core and
/// reading its replies, is here.
abstract class CoreHandler {
  /// Connects the service and hands it [state], what it runs a tunnel by.
  Future<String> preload(SharedState state);

  Future<String> asyncTestDelay(String url, String proxyName);

  /// Measures the named groups and their nested groups the way the core picks,
  /// re-seating each unpinned url-test group on its fastest member.
  Future<String> testGroups(List<String> groupNames, String defaultTestUrl);

  /// Probe exit-IP for the default route. `mode` is the Dart-side value
  /// ('rule'/'global'/'direct') passed to avoid a race with mihomo's
  /// debounced config sync.
  Future<String> probeCurrentProxyIp({String mode = ''});

  Future<ProxiesData> getProxies();

  Future<String> changeProxy(ChangeProxyParams changeProxyParams);

  FutureOr<String> getTraffic();

  FutureOr<String> getTotalTraffic();

  FutureOr<String> getMemory();

  Completer<dynamic> get completer;

  /// Forgets a core whose process died: the next start connects afresh.
  /// Nothing is asked of the dead service, and its binding is not touched:
  /// a recovery start may be binding the new one already.
  void markLost();

  FutureOr<bool> destroy();

  /// The core's reply to [method]; null when a connected core did not
  /// reply. Throws [CoreNotConnected] when the core does not connect within
  /// 10 s, so a caller that must tell the two apart can.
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
      throw CoreNotConnected(method.name);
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

  // For a call whose caller takes no reply as [fallback]: a core not
  // connected is no reply to it either.
  Future<T> _invokeOr<T>(
    ActionMethod method,
    T fallback, {
    dynamic data,
  }) async {
    try {
      return await _invoke<T>(method: method, data: data) ?? fallback;
    } on CoreNotConnected {
      return fallback;
    }
  }

  // For a call nobody awaits: a core not connected is logged already.
  void _send(ActionMethod method, [dynamic data]) {
    unawaited(_invokeOr<Object?>(method, null, data: data));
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

  Future<bool> init(InitParams params) =>
      _invokeOr<bool>(ActionMethod.initClash, false, data: json.encode(params));

  Future<bool> shutdown(bool isUser);

  /// Closes every connection the core holds, then stops it: a restart the
  /// open connections lived through would not be one.
  Future<bool> shutdownClosingConnections(bool isUser) async {
    // A core not connected holds none, and asking would wait for it.
    if (completer.isCompleted) await closeAllConnections();
    return shutdown(isUser);
  }

  Future<bool> get isInit => _invokeOr<bool>(ActionMethod.getIsInit, false);

  // No reply is no verdict: [coreNoReply], which callers take as a refusal,
  // never '' (taken).
  Future<String> validateConfig(String path) =>
      _invokeOr<String>(ActionMethod.validateConfig, coreNoReply, data: path);

  /// Whether the core compiles [filter], a `filter` or `exclude-filter` of a
  /// group or a subscription, as a start would: '' when it does, else why
  /// not. No reply is no verdict either: the filter is not taken as
  /// compiling.
  Future<String> validateFilter(String filter) =>
      _invokeOr<String>(ActionMethod.validateFilter, coreNoReply, data: filter);

  // No reply leaves it unknown whether the core took the change: it is not
  // kept, as for a refusal.
  Future<String> updateConfig(UpdateParams updateParams) => _invokeOr<String>(
    ActionMethod.updateConfig,
    coreNoReply,
    data: json.encode(updateParams),
  );

  Future<Result<dynamic>> getConfig(String path) async {
    final res = await _invoke(method: ActionMethod.getConfig, data: path);
    // No reply is no profile: an empty one would build a config without
    // routes, whose unmatched traffic goes direct.
    if (res == null) throw const CoreNoAnswer('getConfig');
    return res;
  }

  // No reply leaves it unknown which config the core is on, so it is not a
  // success; [coreNoReply] tells it from a refusal of the config.
  Future<String> setupConfig(SetupParams setupParams) => _invokeOr<String>(
    ActionMethod.setupConfig,
    coreNoReply,
    data: json.encode(setupParams),
  );

  Future<bool> crash() => _invokeOr<bool>(ActionMethod.crash, false);

  // Every database the running config uses, one at a time with the core's
  // own schedule; '' when done.
  Future<String> updateGeoDatabases() async {
    final result = await _invokeOr<Result<dynamic>?>(
      ActionMethod.updateGeoDatabases,
      null,
    );
    return result == null ? coreNoReply : geoUpdateAnswer(result);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) => _invokeOr<String>(
    ActionMethod.sideLoadExternalProvider,
    '',
    data: json.encode({'providerName': providerName, 'data': data}),
  );

  Future<bool> resetConnections() =>
      _invokeOr<bool>(ActionMethod.resetConnections, false);

  Future<String> deleteFile(String path) =>
      _invokeOr<String>(ActionMethod.deleteFile, '', data: path);

  Future<void>? _trafficReset;

  // Awaited on the stop path; a hung core must not hold it for the 3 min default.
  Future<void> resetTraffic() => _trafficReset = _invokeOr<Object?>(
    ActionMethod.resetTraffic,
    null,
  ).withTimeout(timeout: const Duration(seconds: 5), onTimeout: () => null);

  // A start waits on this so the previous stop's reset cannot zero the new session.
  Future<void> get pendingTrafficReset => _trafficReset ?? Future.value();

  void startLog() => _send(ActionMethod.startLog);

  void stopLog() => _send(ActionMethod.stopLog);

  void setLogcatLevel(LogLevel level) =>
      _send(ActionMethod.setLogcatLevel, level.index);

  void setFileLevel(LogLevel level) =>
      _send(ActionMethod.setFileLevel, level.index);

  void setFileEnabled(bool enabled) =>
      _send(ActionMethod.setFileEnabled, enabled);

  void setLogFilePath(String path) => _send(ActionMethod.setLogFilePath, path);

  void forwardHostLog({
    required LogLevel level,
    required String tag,
    required String payload,
  }) => _send(
    ActionMethod.forwardHostLog,
    json.encode({'level': level.index, 'tag': tag, 'payload': payload}),
  );

  Future<bool> startListener() =>
      _invokeOr<bool>(ActionMethod.startListener, false);

  Future<bool> stopListener() =>
      _invokeOr<bool>(ActionMethod.stopListener, false);

  /// The country code of [ip]; '' when the core knows none for it. Unlike
  /// the other reads it throws when the core could not look: not connected
  /// ([CoreNotConnected]), no reply ([CoreNoAnswer]) or a database it cannot
  /// read ([CoreLookupFailed]), so a cache keeps none of those.
  Future<String> getCountryCode(String ip) async {
    final result = await _invoke<Result<dynamic>>(
      method: ActionMethod.getCountryCode,
      data: ip,
    );
    if (result == null) throw const CoreNoAnswer('getCountryCode');
    // A core without a readable MMDB says why instead of a code.
    if (result.isError) {
      commonPrint.log(
        'getCountryCode: ${result.message}',
        logLevel: LogLevel.warning,
      );
      throw CoreLookupFailed(result.message);
    }
    final code = result.data;
    return code is String ? code : '';
  }

  Future<String> getExternalProviders() =>
      _invokeOr<String>(ActionMethod.queryExternalProviders, '[]');

  Future<String> getExternalProvider(String name, String type) =>
      _invokeOr<String>(
        ActionMethod.getExternalProvider,
        '',
        data: json.encode({'name': name, 'type': type}),
      );

  Future<String> updateExternalProvider(String name, String type) =>
      _invokeOr<String>(
        ActionMethod.updateExternalProvider,
        '',
        data: json.encode({'name': name, 'type': type}),
      );

  Future<String> getConnections() =>
      _invokeOr<String>(ActionMethod.getConnections, '');

  Future<bool> subscribeConnections() =>
      _invokeOr<bool>(ActionMethod.subscribeConnections, false);

  Future<bool> unsubscribeConnections() =>
      _invokeOr<bool>(ActionMethod.unsubscribeConnections, false);

  Future<bool> closeConnection(String id) =>
      _invokeOr<bool>(ActionMethod.closeConnection, false, data: id);

  Future<bool> closeAllConnections() =>
      _invokeOr<bool>(ActionMethod.closeAllConnections, false);

  Future<String> getDnsQueries() =>
      _invokeOr<String>(ActionMethod.getDnsQueries, '');

  Future<bool> clearDnsQueries() =>
      _invokeOr<bool>(ActionMethod.clearDnsQueries, false);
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
