import 'dart:async';
import 'dart:io';

import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/common/own_probe.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diag_logic.dart';

/// Everything Diagnostics reads from, or does to, the core, the system and
/// the active profile. Widget tests replace it through [diagSourceProvider].
class DiagSource {
  /// The profile edits Diagnostics makes go through the editor's
  /// ([ProfileEditRepo]).
  const DiagSource({
    this.edits = _noEdits,
    this.controller = _noController,
    this.run = _noRun,
    this.core = _noCore,
    this.countries = _noCountries,
  });

  /// The core Diagnostics reads.
  final CoreController Function() core;

  static CoreController _noCore() =>
      throw StateError('Diagnostics has no core here');

  final ProfileEditRepo Function() edits;

  /// The app's controller, for what Diagnostics asks of the app itself.
  final AppController Function() controller;

  /// What runs, for a restart of the core.
  final RunController Function() run;

  /// The countries of addresses, cached for the run of the core.
  final CountryCodeCache Function() countries;

  static ProfileEditRepo _noEdits() =>
      throw StateError('Diagnostics has no profile editor here');

  static AppController _noController() =>
      throw StateError('Diagnostics has no app controller here');

  static RunController _noRun() =>
      throw StateError('Diagnostics has no run controller here');

  static CountryCodeCache _noCountries() =>
      throw StateError('Diagnostics has no country cache here');

  Future<List<TrackerInfo>> connections() => core().getConnections();

  void closeConnection(String id) => core().closeConnection(id);

  void closeAllConnections() => core().closeAllConnections();

  Future<List<DnsQuery>> dnsQueries() => core().getDnsQueries();

  Future<void> clearDnsQueries() => core().clearDnsQueries();

  /// The app's own memory plus the core's.
  Future<int> memory() async {
    final rss = ProcessInfo.currentRss;
    if (!core().isCompleted) return rss;
    return await core().getMemory() + rss;
  }

  Future<HealthStats?> healthStats() async => app?.getHealthStats();

  /// The reading taken when the tunnel came up, or null when this run joined
  /// a tunnel that was already up.
  HealthStats? get healthBaseline => controller().healthBaseline;

  /// The country of [ip], cached; null for private addresses and failures.
  Future<IpInfo?> country(String ip) {
    if (!shouldLookUpCountryCode(ip)) return Future.value();
    return countries().resolve(ip);
  }

  /// The country of [ip] when it is already cached, without a lookup.
  IpInfo? peekCountry(String ip) =>
      shouldLookUpCountryCode(ip) ? countries().peek(ip) : null;

  /// The exit IP through the tunnel and how the answer came, by the same
  /// check Home makes ([Request.checkRoute]: the core's probe and the app's
  /// own across several sites, once more when the app's fails), how long the
  /// app's own probe took to its answer ([took]; without it, as without the
  /// tunnel, the whole check from its turn, not counting a wait for another
  /// check), and, without the tunnel, where each connection of the core's
  /// own probe seen while it ran left ([coreProbe], by its node's adapter
  /// type).
  Future<
    ({
      Result<IpInfo?> result,
      CheckRoute route,
      Duration? took,
      List<ChainExit?> coreProbe,
    })
  >
  probeIp() async {
    Duration? took;
    final since = Stopwatch();
    final (check, seen) = await probesOfOwnTurn(
      check: (onTurn) => request.checkRoute(
        onAppAnswer: (t) => took ??= t,
        onTurn: () {
          since.start();
          onTurn();
        },
      ),
      connections: core().getConnections,
    );
    // Without the app's own probe, the whole check from its turn.
    if (took == null && since.isRunning) took = since.elapsed;
    final (:result, :route) = check;
    var coreProbe = const <ChainExit?>[];
    if (route == CheckRoute.none && seen.isNotEmpty) {
      final types = await core().getProxyTypes().catchError(
        (Object _) => const <String, CoreProxy>{},
      );
      coreProbe = [for (final c in seen.values) chainExit(c, types)];
    }
    return (result: result, route: route, took: took, coreProbe: coreProbe);
  }

  /// Whether the resolver the device uses now answers for [host].
  Future<bool> dnsResponds(String host) async {
    try {
      final addresses = await InternetAddress.lookup(
        host,
      ).timeout(const Duration(seconds: 5));
      return addresses.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> restartCore() => run().restartCore();

  /// The route of [app] in [profileId]'s apps.
  Future<void> openAppRoute(BuildContext context, int profileId, String app) =>
      IskraRoutes.openAppsRouting(context, profileId, app: app);

  Future<bool?> exportDebugLog() => controller().exportDebugLog();

  /// Saves the log lines shown; false when the picker was dismissed.
  Future<bool> exportLogs(List<Log> logs) => controller().exportLogs(logs);

  /// The group «через VPN» means in [profileId], and the addresses of its
  /// own servers, which must stay outside the tunnel.
  Future<({String exitGroup, Set<String> servers})> profileRoutes(
    int profileId,
  ) async {
    final model = await edits().readModel(profileId);
    return (
      exitGroup: model.exitGroup,
      servers: {
        for (final server in model.servers)
          if (server is NodeSource && server.proxy['server'] != null)
            '${server.proxy['server']}'.toLowerCase(),
      },
    );
  }

  /// The «Переопределение» rules [profileId] owns, first first.
  Future<List<Rule>> ownOverrideRules(int profileId) =>
      database.rulesDao.allProfileAddedRules(profileId).get();

  /// Puts [rule] first in [profileId]'s Override, or where [replaces] is;
  /// [check] as in [editRules]. The refusal, or null.
  Future<String?> putOverrideRule(
    int profileId,
    Rule rule, {
    Rule? replaces,
    CoreRulesCheck? check,
  }) => edits().putOverrideRule(
    profileId,
    rule,
    replaces: replaces,
    check: check,
  );

  /// Undoes [putOverrideRule].
  Future<String?> takeBackOverrideRule(
    int profileId,
    Rule added, {
    Rule? replaced,
  }) => edits().takeBackOverrideRule(profileId, added, replaced: replaced);

  /// Edits the `rules:` of [profileId] in place, then validates, saves and
  /// applies it; null from [edit] leaves the file alone, and [check] reads
  /// the rules of the config the core would run and may refuse. The refusal
  /// (the file as it was), or null with the [undo] of what was written: the
  /// editor's, the file back as it was while nothing changed it since.
  Future<({String? error, Future<String?> Function()? undo})> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    CoreRulesCheck? check,
  }) async {
    final repo = edits();
    final done = await repo.editRules(profileId, edit, check: check);
    return (
      error: done.error,
      undo: done.written
          ? () async {
              final undone = await repo.undo(profileId, done);
              return undone.error ??
                  (undone.stale ? appLocalizations.edBUndoConflict : null);
            }
          : null,
    );
  }
}

final diagSourceProvider = Provider<DiagSource>(
  (ref) => DiagSource(
    edits: () => ref.read(profileEditRepoProvider),
    controller: () => ref.read(appControllerProvider),
    run: () => ref.read(runControllerProvider),
    core: () => ref.read(coreControllerProvider),
    countries: () => ref.read(countryCodeCacheProvider),
  ),
);
