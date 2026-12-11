import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/common/own_probe.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_source.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

TrackerInfo tracker(
  String id, {
  String host = '',
  String ip = '178.217.98.148',
  String port = '853',
  String process = '',
  List<String> chains = const ['DIRECT'],
  String specialProxy = '',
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
    specialProxy: specialProxy,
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
    List<String> overrides = const [],
    this.probeRoute = CheckRoute.viaCore,
    this.probeTook,
    this.coreProbe = const [ChainExit.proxy],
    this.exportResult = true,
    this.writeError,
  }) : overrideRules = [
         for (var i = 0; i < overrides.length; i++)
           Rule(id: 1000 + i, value: overrides[i]),
       ],
       super(
         edits: _answeredHere,
         controller: _answeredHere,
         run: _answeredHere,
         core: _answeredHere,
         countries: _answeredHere,
       );

  // Every call that would reach the editor or the controllers is answered
  // by this fake itself.
  static Never _answeredHere() =>
      throw UnimplementedError('FakeDiagSource answers this itself');

  List<TrackerInfo> active;
  List<DnsQuery> dns;
  final HealthStats? stats;
  final Result<IpInfo?>? probe;
  final bool dnsOk;

  /// The active profile's `rules:`.
  List<RoutingRule> rules;
  final Set<String> servers;

  /// How the shared IP check says its answer came.
  final CheckRoute probeRoute;

  /// How long the app's own probe took to its answer.
  final Duration? probeTook;

  /// Where the core's own probe connections seen during the check left.
  final List<ChainExit?> coreProbe;

  /// The profile's own «Переопределение» rules, first first.
  List<Rule> overrideRules;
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
  Future<
    ({
      Result<IpInfo?> result,
      CheckRoute route,
      Duration? took,
      List<ChainExit?> coreProbe,
    })
  >
  probeIp() async => (
    result:
        probe ??
        Result.success(const IpInfo(ip: '45.142.164.71', countryCode: 'NL')),
    route: probeRoute,
    took: probeTook,
    coreProbe: coreProbe,
  );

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

  @override
  Future<List<Rule>> ownOverrideRules(int profileId) async => overrideRules;

  var overrideWrites = 0;

  @override
  Future<String?> putOverrideRule(
    int profileId,
    Rule rule, {
    Rule? replaces,
    CoreRulesCheck? check,
  }) async {
    final put = replaces == null ? rule : rule.copyWith(id: replaces.id);
    final next = replaces == null
        ? [put, ...overrideRules]
        : [for (final r in overrideRules) r.id == replaces.id ? put : r];
    final refusal = check?.call([
      for (final r in next) _built(r.value),
      for (final r in rules) r.serialize(),
    ], 'Proxy');
    if (refusal != null) return refusal;
    if (writeError != null) return writeError;
    overrideWrites++;
    overrideRules = next;
    return null;
  }

  @override
  Future<String?> takeBackOverrideRule(
    int profileId,
    Rule added, {
    Rule? replaced,
  }) async {
    overrideWrites++;
    overrideRules = [
      for (final r in overrideRules)
        if (r.id != added.id) r else ?replaced,
    ];
    return null;
  }

  /// Stands for the core config builder: [overrides] come first, as the
  /// builder puts the Override rules before the profile's.
  @override
  Future<({String? error, Future<String?> Function()? undo})> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    CoreRulesCheck? check,
  }) async {
    final next = edit(rules);
    if (next == null) return (error: null, undo: null);
    final refusal = check?.call([
      for (final r in overrideRules) _built(r.value),
      for (final r in next) r.serialize(),
    ], 'Proxy');
    if (refusal != null) return (error: refusal, undo: null);
    if (writeError != null) return (error: writeError, undo: null);
    return (error: null, undo: write(next));
  }

  /// Writes [next] as the rules and gives their undo: the rules back as
  /// they were while nothing changed them since.
  Future<String?> Function() write(List<RoutingRule> next) {
    final before = rules;
    writes++;
    rules = next;
    return () async {
      if (!identical(rules, next)) return 'changed since';
      writes++;
      rules = before;
      return null;
    };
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

/// An Override line as the builder writes it: `@VPN` is the exit group.
String _built(String rule) => rule.replaceAll(',@VPN', ',Proxy');
