import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything Diagnostics reads from, or does to, the core, the system and
/// the active profile. Widget tests replace it through [diagSourceProvider].
class DiagSource {
  const DiagSource();

  Future<List<TrackerInfo>> connections() => coreController.getConnections();

  void closeConnection(String id) => coreController.closeConnection(id);

  void closeAllConnections() => coreController.closeAllConnections();

  Future<List<DnsQuery>> dnsQueries() => coreController.getDnsQueries();

  Future<void> clearDnsQueries() => coreController.clearDnsQueries();

  /// The app's own memory plus the core's, as the old Home widget showed it.
  Future<int> memory() async {
    final rss = ProcessInfo.currentRss;
    if (!coreController.isCompleted) return rss;
    return await coreController.getMemory() + rss;
  }

  Future<HealthStats?> healthStats() async => app?.getHealthStats();

  /// The reading taken when the tunnel came up, or null when this run joined
  /// a tunnel that was already up.
  HealthStats? get healthBaseline => globalState.healthBaseline;

  /// The country of [ip], cached; null for private addresses and failures.
  Future<IpInfo?> country(String ip) {
    if (!shouldLookUpCountryCode(ip)) return Future.value();
    return countryCodeCache.resolve(ip);
  }

  /// The country of [ip] when it is already cached, without a lookup.
  IpInfo? peekCountry(String ip) =>
      shouldLookUpCountryCode(ip) ? countryCodeCache.peek(ip) : null;

  /// The exit IP through the tunnel (the core's probe while it is on).
  Future<Result<IpInfo?>> probeIp() => request.checkIp();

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

  Future<void> restartCore() => appController.restartCore();

  /// The route of [app] in [profileId]'s apps.
  Future<void> openAppRoute(BuildContext context, int profileId, String app) =>
      IskraRoutes.openAppsRouting(context, profileId, app: app);

  Future<bool?> exportDebugLog() => appController.exportDebugLog();

  /// Saves the log lines shown; false when the picker was dismissed.
  Future<bool> exportLogs(List<Log> logs) => appController.exportLogs(logs);

  /// The group «через VPN» means in [profileId], and the addresses of its
  /// own servers, which must stay outside the tunnel.
  Future<({String exitGroup, Set<String> servers})> profileRoutes(
    int profileId,
  ) async {
    final model = await appController.readRoutingModel(profileId);
    return (
      exitGroup: model.exitGroup,
      servers: {
        for (final server in model.servers)
          if (server is NodeSource && server.proxy['server'] != null)
            '${server.proxy['server']}'.toLowerCase(),
      },
    );
  }

  /// Edits the `rules:` of [profileId] in place, then validates, saves and
  /// applies it; null from [edit] leaves the file alone, and [check] reads
  /// the rules of the config the core would run and may refuse. The core's refusal
  /// (the file restored), or null.
  Future<String?> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    String? Function(List<String> coreRules)? check,
  }) => appController.editProfileRules(profileId, edit, check: check);
}

final diagSourceProvider = Provider<DiagSource>((_) => const DiagSource());
