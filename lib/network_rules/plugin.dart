// Dart side of the network-rules bridge: the resident Kotlin service owns the
// decision; this toggles it, pushes rule changes, and surfaces its status.
// Channel mirrors NetworkRulesPlugin.kt; methods in lib/plugins/method_names.dart.

import 'package:flint/network_rules/engine.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';

class NetworkRuleStatus {
  final NetworkSnapshot snapshot;

  /// What the rules want on this network, whether or not it is applied.
  final NetworkDecision decision;
  final String reason;

  /// The id of the rule that matched; null when the default action applies.
  final int? ruleId;

  /// Set while a manual change holds until the network changes.
  final NetworkManualOverride? manualOverride;

  /// The engine's decision number, which grows with each decision; a change
  /// by hand is told with the number of the decision it overrides.
  final int? number;

  /// The profile the matched rule switches to; null when it picks none.
  final int? profileId;

  /// A start the service holds back: the rule's profile has no config the
  /// app could build, and the VPN does not come up on another one.
  final bool held;

  const NetworkRuleStatus({
    required this.snapshot,
    required this.decision,
    required this.reason,
    this.ruleId,
    this.manualOverride,
    this.number,
    this.profileId,
    this.held = false,
  });

  bool get overridden => manualOverride != null;
}

/// What the rules decide on a network, as the resident service's engine
/// works it out.
class NetworkRulePreview {
  final NetworkDecision decision;

  /// The id of the rule that matched; null when the default action applies.
  final int? ruleId;

  /// Every rule in the order the engine checks them.
  final List<NetworkRuleRank> order;

  const NetworkRulePreview({
    required this.decision,
    this.ruleId,
    this.order = const [],
  });
}

class NetworkRulesPlugin {
  const NetworkRulesPlugin();

  static const _channel = MethodChannel('io.github.oviron.flint/network_rules');

  Future<void> setEnabled(bool enabled) =>
      _channel.invokeMethod(NetworkRulesMethod.setEnabled, enabled);

  Future<void> reevaluate() =>
      _channel.invokeMethod(NetworkRulesMethod.reevaluate);

  /// Drops the manual override on the current network and applies the rules
  /// again; the service then pushes the new status.
  Future<void> resumeAutomation() =>
      _channel.invokeMethod(NetworkRulesMethod.resumeAutomation);

  Future<NetworkRuleStatus?> getStatus() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>(
      NetworkRulesMethod.getStatus,
    );
    return raw == null ? null : _parse(raw);
  }

  /// Asks the service's engine what the rules in [mirror] (as
  /// encodeNetworkRulesMirror writes them) decide on [snapshot], to show
  /// before the service reports. The app keeps no engine of its own.
  Future<NetworkRulePreview?> preview({
    required String mirror,
    required NetworkSnapshot snapshot,
  }) async {
    final raw = await _channel
        .invokeMapMethod<String, dynamic>(NetworkRulesMethod.preview, {
          'mirror': mirror,
          'type': snapshot.type.name.toUpperCase(),
          'ssid': snapshot.ssid,
        });
    if (raw == null) return null;
    return NetworkRulePreview(
      decision: _decision(raw['decision'] as String?),
      ruleId: raw['ruleId'] as int?,
      order: [
        for (final rank in raw['order'] as List? ?? const [])
          if (rank case {'id': final int id, 'tier': final int tier})
            (id: id, tier: tier),
      ],
    );
  }

  /// Says where the profile switch handed over as [request] ended: with
  /// [profileId] chosen, the rule's or, refused, the one before; null when
  /// it is neither, a profile picked by hand meanwhile, say.
  Future<void> switchSettled(int request, int? profileId) =>
      _channel.invokeMethod(NetworkRulesMethod.switchSettled, {
        'request': request,
        'profileId': profileId,
      });

  /// Says the switch handed over as [request] was dropped in its turn (its
  /// decision overridden by hand or superseded), with [profileId] the profile
  /// that runs, which the service then expects instead of the switch's.
  Future<void> switchDropped(int request, int? profileId) =>
      _channel.invokeMethod(NetworkRulesMethod.switchDropped, {
        'request': request,
        'profileId': profileId,
      });

  /// [onSwitchProfile] gets the profile, the number the switch is named by,
  /// which its stop, start and [switchSettled] echo, and whether the tunnel
  /// is to start once it has ended, and the number of the decision it belongs
  /// to ([NetworkRuleStatus.number]).
  void setHandlers({
    required void Function(NetworkRuleStatus status) onStatus,
    required void Function(int profileId, int request, bool start, int? number)
    onSwitchProfile,
  }) {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case NetworkRulesMethod.statusChanged:
          onStatus(_parse((call.arguments as Map).cast<String, dynamic>()));
        case NetworkRulesMethod.switchProfile:
          final args = (call.arguments as Map).cast<String, dynamic>();
          onSwitchProfile(
            args['profileId'] as int,
            args['request'] as int,
            args['start'] == true,
            args['number'] as int?,
          );
      }
      return null;
    });
  }

  void clearHandlers() => _channel.setMethodCallHandler(null);

  /// Visible for testing. Maps the resident's status payload to Dart.
  static NetworkRuleStatus parseStatus(Map<String, dynamic> map) =>
      const NetworkRulesPlugin()._parse(map);

  NetworkRuleStatus _parse(Map<String, dynamic> map) {
    return NetworkRuleStatus(
      snapshot: _snapshot(map['type'] as String?, map['ssid'] as String?),
      decision: _decision(map['decision'] as String?),
      reason: (map['reason'] as String?) ?? '',
      ruleId: map['ruleId'] as int?,
      manualOverride: _override(map['override'] as String?),
      number: map['number'] as int?,
      profileId: map['profileId'] as int?,
      held: map['held'] == true,
    );
  }

  NetworkManualOverride? _override(String? value) {
    switch (value) {
      case 'VPN_ON':
        return NetworkManualOverride.vpnOn;
      case 'VPN_OFF':
        return NetworkManualOverride.vpnOff;
      case 'PROFILE':
        return NetworkManualOverride.profile;
      default:
        return null;
    }
  }

  NetworkSnapshot _snapshot(String? type, String? ssid) {
    switch (type) {
      case 'WIFI':
        return NetworkSnapshot.wifi(ssid: ssid);
      case 'CELLULAR':
        return const NetworkSnapshot.cellular();
      case 'ETHERNET':
        return const NetworkSnapshot.ethernet();
      default:
        return const NetworkSnapshot.none();
    }
  }

  NetworkDecision _decision(String? value) {
    switch (value) {
      case 'START':
        return NetworkDecision.start;
      case 'STOP':
        return NetworkDecision.stop;
      default:
        return NetworkDecision.leaveAsIs;
    }
  }
}
