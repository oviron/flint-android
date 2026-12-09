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

/// The ids of [ordered] with the rule at [index] moved one place by [delta]
/// (−1 earlier, +1 later), as the repository stores them. Only
/// rules of equal specificity trade places: an exact network always comes
/// before a general one, so moving across that line would change nothing.
/// Null when the move is not possible.
List<int>? moveAmongEqual(List<NetworkRule> ordered, int index, int delta) {
  if (!canMoveAmongEqual(ordered, index, delta)) return null;
  final to = index + delta;
  final ids = [for (final r in ordered) r.id];
  ids[index] = ordered[to].id;
  ids[to] = ordered[index].id;
  return ids;
}

/// Whether [moveAmongEqual] can move the rule at [index] by [delta]; cheap
/// enough to ask for every card drawn.
bool canMoveAmongEqual(List<NetworkRule> ordered, int index, int delta) {
  final to = index + delta;
  if (index < 0 || index >= ordered.length) return false;
  if (to < 0 || to >= ordered.length) return false;
  return networkRuleSpecificity(ordered[index]) ==
      networkRuleSpecificity(ordered[to]);
}

/// Who a rule ties with on specificity, and so whose order decides: the
/// 0-based index of the rule just before it, else just after it; null when
/// it stands alone.
int? equalNeighbourOf(List<NetworkRule> ordered, int index) {
  final s = networkRuleSpecificity(ordered[index]);
  if (index > 0 && networkRuleSpecificity(ordered[index - 1]) == s) {
    return index - 1;
  }
  if (index + 1 < ordered.length &&
      networkRuleSpecificity(ordered[index + 1]) == s) {
    return index + 1;
  }
  return null;
}
