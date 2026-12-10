// What Home shows, worked out from the facts the providers hold. Pure, so
// every state can be tested without a phone: the tunnel, the routing mode and
// the check are three separate facts, and network rules explain the rest.

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/common/group_chain.dart';
import 'package:flint/ui/iskra/components/servers.dart';

/// The tunnel as Home names it.
enum HomeTunnel {
  /// Nothing runs.
  off,

  /// A start was asked for and the tunnel is not up yet.
  connecting,

  /// Android's VPN consent dialog is open.
  waitingConsent,

  /// The tunnel died and the service brings it back.
  restoring,

  /// The VPN is up.
  on,

  /// Only the local proxy port runs; the VPN is off by the work mode.
  portOnly,
}

/// The result of the check through the tunnel: [around] is an answer that
/// did not come through the core, [unconfirmed] one that cannot be told,
/// [broken] a tunnel that passes nothing while the core reaches the internet,
/// [byRules] a check the profile's own default route (REJECT) turns away:
/// the tunnel runs, and the rules decide what goes through it;
/// [directByRules] one the tunnel took and the profile's rules sent out
/// directly.
enum HomeCheck {
  checking,
  ok,
  around,
  unconfirmed,
  broken,
  byRules,
  directByRules,
  failed,
}

HomeTunnel homeTunnel({
  required bool isStart,
  required bool starting,
  required bool vpnEnabled,
  TunnelPhase phase = TunnelPhase.none,
}) {
  switch (phase) {
    case TunnelPhase.consent:
      return HomeTunnel.waitingConsent;
    case TunnelPhase.restoring:
      return HomeTunnel.restoring;
    case TunnelPhase.none:
  }
  // The app marks the tunnel started before Android answers; until the
  // service confirms, it is still connecting.
  if (starting) return HomeTunnel.connecting;
  if (isStart) return vpnEnabled ? HomeTunnel.on : HomeTunnel.portOnly;
  return HomeTunnel.off;
}

/// Home never says «verified» unless a page really loaded through the
/// tunnel. A REJECT default route is the profile's choice (a list of what may
/// go through the VPN), not a broken internet: then the latency of the
/// server card's node ([server]), tested once the check ends, tells whether
/// the server answers. In «Без прокси» ([directMode]) an answer the core sent
/// out directly is what the mode does, not a way around the VPN.
HomeCheck homeCheck(
  NetworkDetectionState detection, {
  IskraLatency server = const IskraLatency.untested(),
  bool directMode = false,
}) {
  final info = detection.ipInfo;
  if (info != null) {
    if (info.isRejected) {
      return switch (server) {
        LatencyMs() => HomeCheck.byRules,
        LatencyTimeout() => HomeCheck.failed,
        _ => HomeCheck.checking,
      };
    }
    return switch (detection.route) {
      CheckRoute.viaCore => HomeCheck.ok,
      CheckRoute.tunnelBroken => HomeCheck.broken,
      CheckRoute.direct when directMode => HomeCheck.ok,
      CheckRoute.direct => HomeCheck.directByRules,
      CheckRoute.around => HomeCheck.around,
      CheckRoute.unconfirmed || CheckRoute.none => HomeCheck.unconfirmed,
    };
  }
  return detection.isLoading ? HomeCheck.checking : HomeCheck.failed;
}

/// Why the VPN is as it is, when network rules are involved.
sealed class HomeReason {
  final NetworkSnapshot network;

  const HomeReason(this.network);
}

/// A rule turned the VPN off on this network.
class HomeRuleOff extends HomeReason {
  const HomeRuleOff(super.network);
}

/// The person overrode the rules until the network changes.
class HomeManual extends HomeReason {
  final NetworkManualOverride override;

  const HomeManual(this.override, super.network);
}

HomeReason? homeReason({required NetworkRulesNow now, required bool isStart}) {
  if (!now.enabled) return null;
  final override = now.manualOverride;
  if (override != null) return HomeManual(override, now.snapshot);
  if (!isStart && now.decision == NetworkDecision.stop) {
    return HomeRuleOff(now.snapshot);
  }
  return null;
}

/// What the server card shows.
class HomeServer {
  /// The node traffic goes through, or the group when nothing is picked.
  final String name;

  /// The groups on the way to [name], e.g. `['VPN', 'auto', 'qde']`.
  final List<String> route;

  /// The group the server sheet lists.
  final Group group;

  /// The url the last hop is measured under.
  final String? testUrl;

  const HomeServer({
    required this.name,
    required this.route,
    required this.group,
    this.testUrl,
  });
}

/// The group Home and the server sheet start from: GLOBAL in «all through the
/// proxy», otherwise the first selectable group the profile shows.
Group? homeTopGroup({
  required Mode mode,
  required List<Group> visible,
  required List<Group> all,
}) {
  if (mode == Mode.global) {
    return all.getGroup(GroupName.GLOBAL.name) ?? primaryGroup(visible);
  }
  return primaryGroup(visible);
}

/// [visible] is the mode-filtered list, [all] carries the real picks.
HomeServer? homeServer({
  required Mode mode,
  required List<Group> visible,
  required List<Group> all,
}) {
  if (mode == Mode.direct) return null;
  final top = homeTopGroup(mode: mode, visible: visible, all: all);
  if (top == null) return null;
  final chain = resolveChain(all, top.name);
  final group = all.getGroup(top.name) ?? top;
  if (chain.length < 2) {
    return HomeServer(name: top.name, route: const [], group: group);
  }
  return HomeServer(
    name: chain.last,
    route: chain.sublist(0, chain.length - 1),
    group: group,
    testUrl: leafTestUrl(all, chain),
  );
}

/// The flag a node name starts with, e.g. «🇳🇱 Amsterdam» → 🇳🇱.
String? leadingFlag(String name) {
  final runes = name.trim().runes.take(2).toList();
  if (runes.length < 2) return null;
  bool regional(int r) => r >= 0x1F1E6 && r <= 0x1F1FF;
  if (!regional(runes[0]) || !regional(runes[1])) return null;
  return String.fromCharCodes(runes);
}

/// The clipboard text as Home may show it: the scheme and the name after `#`,
/// never the keys in between.
String maskLink(String text) {
  final t = text.trim();
  final i = t.indexOf('://');
  if (i <= 0 || t.contains('\n')) return '';
  final scheme = t.substring(0, i).toLowerCase();
  if (scheme == 'http' || scheme == 'https') {
    final host = Uri.tryParse(t)?.host ?? '';
    return host.isEmpty ? '$scheme://…' : '$scheme://$host/…';
  }
  final hash = t.lastIndexOf('#');
  if (hash < 0 || hash == t.length - 1) return '$scheme://…';
  final raw = t.substring(hash + 1);
  String name;
  try {
    name = Uri.decodeComponent(raw);
  } on ArgumentError {
    name = raw;
  }
  return '$scheme://…#$name';
}
