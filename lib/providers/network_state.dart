// Holds the latest NetworkSnapshot. Fed by the resident service's status push
// (NetworkRulesPlugin), surfaced for the editor and the SSID suggestions.

import 'package:flint/network_rules/now.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'config.dart';
import 'location_permission.dart';
import 'network_rules.dart';
import 'network_rules_settings.dart';
import 'recent_ssids.dart';

part 'generated/network_state.g.dart';

@Riverpod(keepAlive: true)
class CurrentNetworkSnapshot extends _$CurrentNetworkSnapshot {
  @override
  NetworkSnapshot build() => const NetworkSnapshot.none();

  /// Replace the current snapshot. If the new snapshot is a Wi-Fi with a
  /// non-null SSID, also feed it into the recent-SSIDs list so the editor
  /// can suggest it later.
  void update(NetworkSnapshot snapshot) {
    state = snapshot;
    final ssid = snapshot.ssid;
    if (snapshot.type == NetworkType.wifi && ssid != null) {
      ref.read(recentSsidsProvider.notifier).observe(ssid);
    }
  }
}

/// Latest decision + reason pushed by the resident service, for the editor's
/// "current network -> decision" status line.
@Riverpod(keepAlive: true)
class LastNetworkRuleStatus extends _$LastNetworkRuleStatus {
  @override
  NetworkRuleStatus? build() => null;

  void update(NetworkRuleStatus status) => state = status;

  /// "Resume automation": drop the manual override on this network and apply
  /// the rules again. The service pushes the new status back through [update].
  Future<void> resumeAutomation() =>
      const NetworkRulesPlugin().resumeAutomation();
}

/// What network rules are doing now, for Home and the rules page.
@riverpod
NetworkRulesNow networkRulesNow(Ref ref) {
  final settings = ref.watch(networkRulesSettingsProvider);
  return describeNetworkRulesNow(
    enabled: settings.enabled,
    defaultAction: settings.defaultAction,
    rules: ref.watch(networkRulesStreamProvider).value ?? const [],
    snapshot: ref.watch(currentNetworkSnapshotProvider),
    reported: ref.watch(lastNetworkRuleStatusProvider),
    activeProfileId: ref.watch(currentProfileIdProvider),
    locationGranted:
        ref.watch(locationPermissionProvider) ==
        LocationPermissionState.granted,
  );
}
