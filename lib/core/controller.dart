import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/core/port_gate.dart';
import 'package:flint/common/common.dart';
import 'package:flint/core/core.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';

class CoreController {
  static CoreController? _instance;
  late CoreHandlerInterface _interface;

  CoreController._internal() {
    _interface = coreLib!;
  }

  factory CoreController() {
    _instance ??= CoreController._internal();
    return _instance!;
  }

  bool get isCompleted => _interface.completer.isCompleted;

  /// See [CoreHandlerInterface.markLost].
  void markLost() => _interface.markLost();

  Future<String> preload() {
    return _interface.preload();
  }

  Future<bool> init(int version) async {
    // The core reads the databases while it applies a config.
    final seeded = await app?.seedGeoDatabases() ?? const [];
    if (seeded.isNotEmpty) commonPrint.log('geo seeded: ${seeded.join(', ')}');
    final homeDirPath = await appPath.homeDirPath;
    return await _interface.init(
      InitParams(homeDir: homeDirPath, version: version),
    );
  }

  Future<void> shutdown(bool isUser) async {
    await _interface.shutdownClosingConnections(isUser);
  }

  FutureOr<bool> get isInit => _interface.isInit;

  Future<String> validateConfig(String path) async {
    final res = await _interface.validateConfig(path);
    return res;
  }

  Future<String> validateConfigWithData(String data) async {
    final path = await appPath.tempFilePath;
    final file = File(path);
    await file.safeWriteAsString(data);
    try {
      return await _interface
          .validateConfig(path)
          .withTimeout(
            timeout: profileValidationTimeoutDuration,
            tag: 'validateConfig',
          );
    } finally {
      await file.safeDelete();
    }
  }

  /// Hands the core [updateParams]; a new port goes through the gate
  /// ([port], [throughPortGate]), none when the port stays. `message` is
  /// null when the gate refused it, or ([lost]) when the core, having taken
  /// it, did not answer on its port.
  Future<({String? message, bool taken, bool lost})> updateConfig(
    UpdateParams updateParams, {
    PortUse? port,
  }) async {
    if (port == null) {
      return (
        message: await _interface.updateConfig(updateParams),
        taken: false,
        lost: false,
      );
    }
    final (:result, :taken, :lost) = await throughPortGate(
      port,
      call: () => _interface.updateConfig(updateParams),
      ok: (message) => message.isEmpty,
    );
    return (message: result, taken: taken, lost: lost);
  }

  /// Applies the config written for the core, which opens its [port] with
  /// it whether the service runs or not; never refused. Refused by the
  /// core, it runs its default config, which opens none.
  Future<({String message, bool taken})> setupConfig({
    required SetupParams params,
    required SetupState setupState,
    required PortUse port,
  }) async {
    final (:result, :taken, lost: _) = await throughPortGate(
      port,
      call: () => _interface.setupConfig(params),
      ok: (message) => message.isEmpty,
      clearsOnFailure: true,
      tries: 1,
    );
    return (message: result ?? '', taken: taken);
  }

  Future<List<Group>> getProxiesGroups({
    required ProxiesSortType sortType,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String defaultTestUrl,
  }) async {
    final proxiesData = await _interface.getProxies();
    return toGroupsTask(
      ComputeGroupsState(
        proxiesData: proxiesData,
        sortType: sortType,
        delayMap: delayMap,
        selectedMap: selectedMap,
        defaultTestUrl: defaultTestUrl,
      ),
    );
  }

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return await _interface.changeProxy(changeProxyParams);
  }

  Future<List<TrackerInfo>> getConnections() async {
    final res = await _interface.getConnections();
    if (res.isEmpty) return const [];
    final connectionsData = json.decode(res) as Map;
    final connectionsRaw = connectionsData['connections'] as List? ?? [];
    return connectionsRaw
        .whereType<Map<String, dynamic>>()
        .map(TrackerInfo.fromJson)
        .toList();
  }

  Future<List<DnsQuery>> getDnsQueries() async {
    final res = await _interface.getDnsQueries();
    if (res.isEmpty) return const [];
    return (json.decode(res) as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(DnsQuery.fromJson)
        .toList();
  }

  Future<void> clearDnsQueries() async {
    await _interface.clearDnsQueries();
  }

  Future<void> subscribeConnections() async {
    await _interface.subscribeConnections();
  }

  Future<void> unsubscribeConnections() async {
    await _interface.unsubscribeConnections();
  }

  void closeConnection(String id) {
    _interface.closeConnection(id);
  }

  void closeAllConnections() {
    _interface.closeAllConnections();
  }

  void resetConnections() {
    _interface.resetConnections();
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString = await _interface.getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    final externalProviders =
        (await externalProvidersRawString.commonToJSON<List<dynamic>>())
            .map((item) => ExternalProvider.fromJson(item))
            .toList();
    return externalProviders;
  }

  Future<ExternalProvider?> getExternalProvider(
    String name,
    String type,
  ) async {
    final raw = await _interface.getExternalProvider(name, type);
    if (raw.isEmpty) {
      return null;
    }
    return ExternalProvider.fromJson(json.decode(raw));
  }

  /// Brings the databases of the running config up to date; '' when done,
  /// else why not. [inUse] and [onDevice] serve a core without its own
  /// update of them ([updateGeoThroughCore]).
  Future<String> updateGeoDatabases({
    required Iterable<GeoItem> inUse,
    required bool Function(GeoItem item) onDevice,
  }) => updateGeoThroughCore(
    updateAll: _interface.updateGeoDatabases,
    updateOne: (item) => _interface.updateGeoData(
      UpdateGeoDataParams(geoName: item.fileName, geoType: item.label),
    ),
    inUse: inUse,
    onDevice: onDevice,
  );

  Future<String> probeCurrentProxyIp({String mode = ''}) {
    return _interface.probeCurrentProxyIp(mode: mode);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return _interface.sideLoadExternalProvider(
      providerName: providerName,
      data: data,
    );
  }

  Future<String> updateExternalProvider({
    required String name,
    required String type,
  }) async {
    return _interface.updateExternalProvider(name, type);
  }

  /// Starts the core's listeners, which open the port of its config
  /// ([port]); false when the gate refused it.
  Future<({bool started, bool taken})> startListener({
    required PortUse port,
  }) async {
    final (:result, :taken, lost: _) = await throughPortGate(
      port,
      call: _interface.startListener,
      ok: (started) => started,
    );
    return (started: result != null, taken: taken);
  }

  Future<bool> stopListener() async {
    return await _interface.stopListener();
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final testUrl = getDelayTestUrl(proxyName: proxyName, testUrl: url);
    final data = await _interface.asyncTestDelay(testUrl, proxyName);
    return Delay.fromJson(json.decode(data));
  }

  Future<List<Delay>> testGroups(
    List<String> groupNames,
    String defaultTestUrl,
  ) async {
    final data = await _interface.testGroups(groupNames, defaultTestUrl);
    final list = data.isEmpty ? const [] : json.decode(data) as List;
    return list
        .map(
          (item) =>
              displayDelay(Delay.fromJson(Map<String, Object?>.from(item))),
        )
        .toList();
  }

  Future<Map<String, dynamic>> getConfig(int id) async =>
      _readConfig(await appPath.getProfilePath(id.toString()));

  /// [getConfig] for profile text not saved yet.
  Future<Map<String, dynamic>> getConfigWithData(String data) async {
    final path = await appPath.tempFilePath;
    final file = File(path);
    await file.safeWriteAsString(data);
    try {
      return await _readConfig(path);
    } finally {
      await file.safeDelete();
    }
  }

  Future<Map<String, dynamic>> _readConfig(String profilePath) async {
    final res = await _interface.getConfig(profilePath);
    if (res.isSuccess) {
      final data = Map<String, dynamic>.from(res.data);
      data['rules'] = data['rule'];
      data.remove('rule');
      return data;
    } else {
      throw res.message;
    }
  }

  Future<Traffic> getTraffic() async {
    final trafficString = await _interface.getTraffic();
    if (trafficString.isEmpty) {
      return const Traffic();
    }
    return Traffic.fromJson(json.decode(trafficString));
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await _interface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(ip: ip, countryCode: countryCode);
  }

  Future<Traffic> getTotalTraffic() async {
    final totalTrafficString = await _interface.getTotalTraffic();
    if (totalTrafficString.isEmpty) {
      return const Traffic();
    }
    return Traffic.fromJson(json.decode(totalTrafficString));
  }

  Future<int> getMemory() async {
    final value = await _interface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  Future<void> resetTraffic() => _interface.resetTraffic();

  Future<void> get pendingTrafficReset => _interface.pendingTrafficReset;

  void startLog() {
    _interface.startLog();
  }

  void stopLog() {
    _interface.stopLog();
  }

  void setLogcatLevel(LogLevel level) {
    _interface.setLogcatLevel(level);
  }

  void setFileLevel(LogLevel level) {
    _interface.setFileLevel(level);
  }

  void setFileEnabled(bool enabled) {
    _interface.setFileEnabled(enabled);
  }

  void setLogFilePath(String path) {
    _interface.setLogFilePath(path);
  }

  void forwardHostLog({
    required LogLevel level,
    required String tag,
    required String payload,
  }) {
    _interface.forwardHostLog(level: level, tag: tag, payload: payload);
  }

  Future<void> requestGc() async {
    await _interface.forceGc();
  }

  Future<void> destroy() async {
    await _interface.destroy();
    await coreEventManager.dispose();
  }

  Future<void> crash() async {
    await _interface.crash();
  }

  Future<String> deleteFile(String path) async {
    return await _interface.deleteFile(path);
  }
}

// JNI bridge wrapper; promote after globalState/appController to avoid a
// half-Riverpod state.
final coreController = CoreController();

/// [updateAll], the core's own update of the databases its config uses; ''
/// when done, else why not. A core before libmihomo v0.3.17 has none and gets
/// [updateOne] for each of [inUse] instead, but not for a missing MMDB or ASN:
/// such a core ends its process when asked to update one it never loaded, and
/// the next apply of a config that uses it downloads it.
Future<String> updateGeoThroughCore({
  required Future<String> Function() updateAll,
  required Future<String> Function(GeoItem item) updateOne,
  required Iterable<GeoItem> inUse,
  required bool Function(GeoItem item) onDevice,
}) async {
  final message = await updateAll();
  if (!isUnknownCoreMethod(message)) return message;
  final errors = <String>[];
  for (final item in inUse) {
    if ((item == geoMmdb || item == geoAsn) && !onDevice(item)) continue;
    final error = await updateOne(item);
    if (error.isNotEmpty) errors.add('${item.label}: $error');
  }
  return errors.join('\n');
}
