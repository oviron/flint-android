import 'dart:async';
import 'dart:convert';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/core.dart';
import 'package:flint/plugins/service.dart';

import 'interface.dart';

class CoreLib extends CoreHandlerInterface {
  static CoreLib? _instance;

  Completer<bool> _connectedCompleter = Completer();

  CoreLib._internal();

  @override
  Future<String> preload() async {
    final res = await service?.init();
    if (res?.isEmpty != true) {
      return res ?? '';
    }
    _connectedCompleter.complete(true);
    final syncRes = await service?.syncState(appController.sharedState);
    return syncRes ?? '';
  }

  factory CoreLib() {
    _instance ??= CoreLib._internal();
    return _instance!;
  }

  @override
  Future<bool> destroy() async {
    return true;
  }

  @override
  Future<bool> shutdown(_) async {
    if (!_connectedCompleter.isCompleted) {
      return false;
    }
    _connectedCompleter = Completer();
    return service?.shutdown() ?? true;
  }

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    final result = await _call(method, data);
    if (result == null) {
      return null;
    }
    return parseResult<T>(result);
  }

  // The core's whole reply, its code included; null without one.
  Future<ActionResult?> _call(ActionMethod method, dynamic data) async {
    final id = '${method.name}#${utils.id}';
    return service
        ?.invokeAction(Action(id: id, method: method, data: data))
        .withTimeout(onTimeout: () => null);
  }

  @override
  Completer<dynamic> get completer => _connectedCompleter;

  @override
  void markLost() {
    if (_connectedCompleter.isCompleted) _connectedCompleter = Completer();
  }

  @override
  Future<ProxiesData> getProxies() async {
    final raw = await invoke<String>(method: ActionMethod.getProxies);
    // No reply is not an empty profile: a caller deciding about the profile
    // must be able to tell the two apart.
    if (raw == null) throw const CoreNoAnswer('getProxies');
    if (raw.isEmpty) {
      return const ProxiesData(proxies: {}, all: []);
    }
    Map<String, dynamic>? data;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map) data = Map<String, dynamic>.from(decoded);
    } catch (e) {
      commonPrint.log(
        '[CoreLib] getProxies decode failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      throw const CoreNoAnswer('getProxies');
    }
    if (data == null) return const ProxiesData(proxies: {}, all: []);
    final proxies = data['proxies'];
    if (proxies is! Map) return const ProxiesData(proxies: {}, all: []);
    const groupTypes = {
      'Selector',
      'URLTest',
      'Fallback',
      'Relay',
      'LoadBalance',
    };
    final orderRaw = await invoke<String>(
      method: ActionMethod.queryProxyGroupOrder,
    );
    final orderFromYaml = <String>[];
    if (orderRaw != null && orderRaw.isNotEmpty) {
      try {
        final decoded = json.decode(orderRaw);
        if (decoded is List) {
          for (final n in decoded) {
            if (n is String) orderFromYaml.add(n);
          }
        }
      } catch (e) {
        // The groups keep the core's order.
        commonPrint.log('proxy group order: ${errorText(e)}');
      }
    }
    final groupsSet = <String>{};
    proxies.forEach((name, raw) {
      if (raw is Map && groupTypes.contains(raw['type'])) {
        groupsSet.add(name as String);
      }
    });
    // Keep YAML declaration order: mihomo's getProxies marshals a Go map that
    // json.Marshal sorts alphabetically, so relying on its key order would leak
    // that sort into the UI.
    final all = <String>[];
    for (final name in orderFromYaml) {
      if (groupsSet.remove(name)) all.add(name);
    }
    all.addAll(groupsSet);
    return ProxiesData(proxies: Map<String, dynamic>.from(proxies), all: all);
  }

  @override
  Future<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return changeProxyOutcome(
      await _call(
        ActionMethod.changeProxy,
        json.encode({
          'group-name': changeProxyParams.groupName,
          'proxy-name': changeProxyParams.proxyName,
        }),
      ),
    );
  }

  @override
  Future<String> getTraffic() async {
    return (await invoke<String>(method: ActionMethod.getTraffic)) ?? '';
  }

  @override
  Future<String> getTotalTraffic() async {
    return (await invoke<String>(method: ActionMethod.getTotalTraffic)) ?? '';
  }

  @override
  Future<String> getMemory() async {
    return (await invoke<String>(method: ActionMethod.getMemory)) ?? '0';
  }

  @override
  Future<String> asyncTestDelay(String url, String proxyName) async {
    final delay = await invoke<int>(
      method: ActionMethod.testDelay,
      data: json.encode({
        'proxy-name': proxyName,
        'test-url': url,
        'timeout': 5000,
      }),
    );
    return json.encode(Delay(name: proxyName, value: delay ?? -1, url: url));
  }

  @override
  Future<String> testGroups(
    List<String> groupNames,
    String defaultTestUrl,
  ) async {
    return (await invoke<String>(
          method: ActionMethod.testGroups,
          data: json.encode({
            'group-names': groupNames,
            'test-url': defaultTestUrl,
            'timeout': 5000,
          }),
        )) ??
        '[]';
  }

  @override
  Future<String> probeCurrentProxyIp({String mode = ''}) async {
    return (await invoke<String>(
          method: ActionMethod.probeCurrentProxyIp,
          data: mode,
        )) ??
        '';
  }
}

CoreLib? get coreLib => system.isAndroid ? CoreLib() : null;

/// What a `changeProxy` reply means: '' when the core switched, else why
/// not. The core answers success with an empty string and a refusal with
/// its message, not with a bool.
String changeProxyOutcome(ActionResult? result) => switch (result) {
  null => coreNoReply,
  // Like setupConfig, a refusal may come as text with a success code.
  ActionResult(code: ResultType.success, :final data) =>
    data is String ? data : '',
  ActionResult(:final data) => '$data'.isEmpty ? 'set proxy failed' : '$data',
};
