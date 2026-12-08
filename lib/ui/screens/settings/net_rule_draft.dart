// The rule being edited in the network-rule sheet, and when it may be saved.

import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/network_rules/probe.dart';

/// Why a draft cannot be saved yet.
enum NetRuleProblem {
  /// No conditions at all.
  noConditions,

  /// A Wi-Fi condition without a name.
  emptySsid,

  /// It neither changes the VPN nor switches the profile.
  noop,
}

class NetRuleDraft {
  final String name;
  final List<NetworkCondition> conditions;
  final NetworkMatchMode matchMode;
  final NetworkVpnMode vpn;
  final int? profileId;

  const NetRuleDraft({
    this.name = '',
    this.conditions = const [],
    this.matchMode = NetworkMatchMode.any,
    this.vpn = NetworkVpnMode.turnOn,
    this.profileId,
  });

  /// A draft of a stored [rule]. A profile that no longer exists is dropped
  /// here, so the draft is judged by what would be saved.
  factory NetRuleDraft.of(
    NetworkRule rule, {
    required List<Profile> profiles,
  }) => NetRuleDraft(
    name: rule.name ?? '',
    conditions: [...rule.conditions],
    matchMode: rule.matchMode,
    vpn: rule.action.vpn,
    profileId: validProfileId(rule.action.profileId, profiles),
  );

  NetRuleDraft copyWith({
    String? name,
    List<NetworkCondition>? conditions,
    NetworkMatchMode? matchMode,
    NetworkVpnMode? vpn,
    int? Function()? profileId,
  }) => NetRuleDraft(
    name: name ?? this.name,
    conditions: conditions ?? this.conditions,
    matchMode: matchMode ?? this.matchMode,
    vpn: vpn ?? this.vpn,
    profileId: profileId == null ? this.profileId : profileId(),
  );

  /// The first reason it cannot be saved; null when it can.
  NetRuleProblem? get problem {
    if (conditions.isEmpty) return NetRuleProblem.noConditions;
    for (final c in conditions) {
      final inner = c is Not ? c.inner : c;
      if (inner is WifiNamed && inner.ssid.isEmpty) {
        return NetRuleProblem.emptySsid;
      }
    }
    if (vpn == NetworkVpnMode.leave && profileId == null) {
      return NetRuleProblem.noop;
    }
    return null;
  }

  /// Adds [condition] unless an equal one is there.
  NetRuleDraft add(NetworkCondition condition) => conditions.contains(condition)
      ? this
      : copyWith(conditions: [...conditions, condition]);

  /// The rule to store; keeps id, priority and the switch of [initial].
  NetworkRule toRule({NetworkRule? initial, required List<Profile> profiles}) {
    final trimmed = name.trim();
    return NetworkRule(
      id: initial?.id ?? 0,
      name: trimmed.isEmpty ? null : trimmed,
      conditions: List.unmodifiable(conditions),
      matchMode: matchMode,
      action: NetworkAction(
        vpn: vpn,
        profileId: validProfileId(profileId, profiles),
      ),
      priority: initial?.priority ?? 0,
      enabled: initial?.enabled ?? true,
    );
  }
}

/// [id] when that profile still exists; a rule must not point at a deleted
/// one.
int? validProfileId(int? id, List<Profile> profiles) {
  if (id == null) return null;
  return profiles.any((p) => p.id == id) ? id : null;
}

/// The condition «this network» stands for, or null when the current
/// network cannot be named.
NetworkCondition? conditionForNetwork(NetworkSnapshot snapshot) {
  switch (snapshot.type) {
    case NetworkType.wifi:
      final ssid = sanitizeSsid(snapshot.ssid ?? '');
      return ssid == null || ssid.isEmpty ? null : WifiNamed(ssid);
    case NetworkType.cellular:
      return const AnyCellular();
    case NetworkType.ethernet:
      return const AnyEthernet();
    case NetworkType.none:
      return null;
  }
}
