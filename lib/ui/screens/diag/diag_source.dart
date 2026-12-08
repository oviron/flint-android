import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/state.dart';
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

  Future<bool?> exportDebugLog() => appController.exportDebugLog();

  Future<RoutingModel> readRouting(int profileId) =>
      appController.readRoutingModel(profileId);

  /// Writes and hot-applies [model]; the core's refusal, or null.
  Future<String?> writeRouting(int profileId, RoutingModel model) =>
      appController.writeRoutingModel(profileId, model);
}

final diagSourceProvider = Provider<DiagSource>((_) => const DiagSource());
