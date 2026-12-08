import 'dart:async';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

TrackerInfo tracker(
  String id, {
  String host = '',
  String ip = '178.217.98.148',
  String port = '853',
  String process = '',
  List<String> chains = const ['DIRECT'],
  DateTime? start,
  int upload = 1600,
  int download = 5000,
}) => TrackerInfo(
  id: id,
  upload: upload,
  download: download,
  start: start ?? DateTime.now().subtract(const Duration(minutes: 4)),
  metadata: Metadata(
    network: 'tcp',
    host: host,
    destinationIP: ip,
    destinationPort: port,
    process: process,
  ),
  chains: chains,
  rule: '',
  rulePayload: '',
);

/// Records what Diagnostics asked of the core and the profile.
class FakeDiagSource extends DiagSource {
  FakeDiagSource({
    this.active = const [],
    this.dns = const [],
    this.stats,
    this.probe,
    this.dnsOk = true,
    this.rules = const [],
    this.servers = const {},
    this.overrides = const [],
    this.exportResult = true,
    this.writeError,
  });

  List<TrackerInfo> active;
  List<DnsQuery> dns;
  final HealthStats? stats;
  final Result<IpInfo?>? probe;
  final bool dnsOk;

  /// The active profile's `rules:`.
  List<RoutingRule> rules;
  final Set<String> servers;
  final List<String> overrides;
  final bool? exportResult;
  final String? writeError;

  final closed = <String>[];
  var closedAll = 0;
  var dnsCleared = 0;
  var restarts = 0;
  var exports = 0;
  var writes = 0;

  @override
  Future<List<TrackerInfo>> connections() async => active;

  @override
  void closeConnection(String id) => closed.add(id);

  @override
  void closeAllConnections() {
    closedAll++;
    active = const [];
  }

  @override
  Future<List<DnsQuery>> dnsQueries() async => dns;

  @override
  Future<void> clearDnsQueries() async {
    dnsCleared++;
    dns = const [];
  }

  var memoryReads = 0;

  @override
  Future<int> memory() async {
    memoryReads++;
    return 522082304;
  }

  /// Countries already in the cache, by IP.
  final cached = <String, IpInfo>{};

  @override
  IpInfo? peekCountry(String ip) => cached[ip];

  @override
  Future<HealthStats?> healthStats() async => stats;

  @override
  HealthStats? get healthBaseline => null;

  @override
  Future<IpInfo?> country(String ip) async => null;

  @override
  Future<Result<IpInfo?>> probeIp() async =>
      probe ??
      Result.success(const IpInfo(ip: '45.142.164.71', countryCode: 'NL'));

  @override
  Future<bool> dnsResponds(String host) async => dnsOk;

  @override
  Future<void> restartCore() async => restarts++;

  final openedApps = <(int, String)>[];

  @override
  Future<void> openAppRoute(
    BuildContext context,
    int profileId,
    String app,
  ) async => openedApps.add((profileId, app));

  @override
  Future<bool?> exportDebugLog() async {
    exports++;
    return exportResult;
  }

  final exportedLogs = <List<Log>>[];

  @override
  Future<bool> exportLogs(List<Log> logs) async {
    exportedLogs.add(logs);
    return true;
  }

  @override
  Future<({String exitGroup, Set<String> servers})> profileRoutes(
    int profileId,
  ) async => (exitGroup: 'Proxy', servers: servers);

  /// Stands for the core config builder: [overrides] come first, as the
  /// builder puts the Override rules before the profile's.
  @override
  Future<String?> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    String? Function(List<String> coreRules)? check,
  }) async {
    final next = edit(rules);
    if (next == null) return null;
    final refusal = check?.call([
      ...overrides,
      for (final r in next) r.serialize(),
    ]);
    if (refusal != null) return refusal;
    if (writeError != null) return writeError;
    writes++;
    rules = next;
    return null;
  }
}

/// [child] in a dark Iskra app with Russian strings, as the design reads.
Widget diagHost(Widget child, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      locale: const Locale('ru'),
      theme: buildIskraTheme(brightness: Brightness.dark),
      home: child,
    ),
  );
}
