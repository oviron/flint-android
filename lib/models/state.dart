import 'package:collection/collection.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/network_rules/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'app.dart';
import 'clash_config.dart';
import 'common.dart';
import 'config.dart';
import 'core.dart';
import 'profile.dart';

part 'generated/state.freezed.dart';
part 'generated/state.g.dart';

// The default of a nullable copyWith parameter, so that passing null clears
// the field while leaving the parameter out keeps it.
const _keep = Object();

/// Two values compared together, as in a provider's `select`.
final class VM2<A, B> {
  final A a;
  final B b;

  const VM2(this.a, this.b);

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is VM2<A, B> &&
      const DeepCollectionEquality().equals(other.a, a) &&
      const DeepCollectionEquality().equals(other.b, b);

  @override
  int get hashCode => Object.hash(
    const DeepCollectionEquality().hash(a),
    const DeepCollectionEquality().hash(b),
  );
}

/// Three values handed to an isolate together.
final class VM3<A, B, C> {
  final A a;
  final B b;
  final C c;

  const VM3(this.a, this.b, this.c);
}

final class CommonMessage {
  final String id;
  final String text;
  final Duration duration;
  final MessageActionState? actionState;

  const CommonMessage({
    required this.id,
    required this.text,
    this.duration = const Duration(seconds: 3),
    this.actionState,
  });
}

final class MessageActionState {
  final String actionText;
  final VoidCallback action;

  const MessageActionState({required this.actionText, required this.action});
}

final class NetworkDetectionState {
  final bool isLoading;
  final IpInfo? ipInfo;
  final CheckRoute route;
  // The start of the service the check ran under; null without one.
  final DateTime? ranUnder;

  const NetworkDetectionState({
    required this.isLoading,
    required this.ipInfo,
    this.route = CheckRoute.none,
    this.ranUnder,
  });

  NetworkDetectionState copyWith({
    bool? isLoading,
    Object? ipInfo = _keep,
    CheckRoute? route,
  }) => NetworkDetectionState(
    isLoading: isLoading ?? this.isLoading,
    ipInfo: identical(ipInfo, _keep) ? this.ipInfo : ipInfo as IpInfo?,
    route: route ?? this.route,
    ranUnder: ranUnder,
  );

  @override
  bool operator ==(Object other) =>
      other is NetworkDetectionState &&
      other.isLoading == isLoading &&
      other.ipInfo == ipInfo &&
      other.route == route &&
      other.ranUnder == ranUnder;

  @override
  int get hashCode => Object.hash(isLoading, ipInfo, route, ranUnder);
}

final class NavigationState {
  final PageLabel pageLabel;
  final List<NavigationItem> navigationItems;
  final String? locale;
  final int currentIndex;

  const NavigationState({
    required this.pageLabel,
    required this.navigationItems,
    required this.locale,
    required this.currentIndex,
  });

  @override
  bool operator ==(Object other) =>
      other is NavigationState &&
      other.pageLabel == pageLabel &&
      const ListEquality<NavigationItem>().equals(
        other.navigationItems,
        navigationItems,
      ) &&
      other.locale == locale &&
      other.currentIndex == currentIndex;

  @override
  int get hashCode => Object.hash(
    pageLabel,
    const ListEquality<NavigationItem>().hash(navigationItems),
    locale,
    currentIndex,
  );
}

final class GroupsState {
  final List<Group> value;

  const GroupsState({required this.value});

  @override
  bool operator ==(Object other) =>
      other is GroupsState &&
      const ListEquality<Group>().equals(other.value, value);

  @override
  int get hashCode => const ListEquality<Group>().hash(value);
}

final class NavigationItemsState {
  final List<NavigationItem> value;

  const NavigationItemsState({required this.value});

  @override
  bool operator ==(Object other) =>
      other is NavigationItemsState &&
      const ListEquality<NavigationItem>().equals(other.value, value);

  @override
  int get hashCode => const ListEquality<NavigationItem>().hash(value);
}

final class ProxyState {
  final bool isStart;
  final bool systemProxy;
  final List<String> bassDomain;
  final int port;

  const ProxyState({
    required this.isStart,
    required this.systemProxy,
    required this.bassDomain,
    required this.port,
  });

  @override
  bool operator ==(Object other) =>
      other is ProxyState &&
      other.isStart == isStart &&
      other.systemProxy == systemProxy &&
      const ListEquality<String>().equals(other.bassDomain, bassDomain) &&
      other.port == port;

  @override
  int get hashCode => Object.hash(
    isStart,
    systemProxy,
    const ListEquality<String>().hash(bassDomain),
    port,
  );
}

final class SelectedProxyState {
  final String proxyName;
  final bool group;
  final String? testUrl;

  const SelectedProxyState({
    required this.proxyName,
    this.group = false,
    this.testUrl,
  });

  SelectedProxyState copyWith({
    String? proxyName,
    bool? group,
    Object? testUrl = _keep,
  }) => SelectedProxyState(
    proxyName: proxyName ?? this.proxyName,
    group: group ?? this.group,
    testUrl: identical(testUrl, _keep) ? this.testUrl : testUrl as String?,
  );

  @override
  bool operator ==(Object other) =>
      other is SelectedProxyState &&
      other.proxyName == proxyName &&
      other.group == group &&
      other.testUrl == testUrl;

  @override
  int get hashCode => Object.hash(proxyName, group, testUrl);
}

final class VpnState {
  final TunStack stack;
  final VpnProps vpnProps;
  // Global mode captures every app (empty ACL). Part of the tun identity so
  // toggling Global re-establishes the tunnel to apply the new app list.
  final bool captureAll;
  // Establish-only OS route table + system-proxy bypass list, baked into
  // VpnService.Builder; changing them must re-establish, not just hot-apply.
  final List<String> routeAddress;
  final List<String> bypassDomain;
  // Establish-only tun MTU (baked into VpnService.Builder.setMtu + passed to
  // startTUN); a change must re-establish, not just hot-apply.
  final int mtu;

  const VpnState({
    required this.stack,
    required this.vpnProps,
    this.captureAll = false,
    this.routeAddress = const [],
    this.bypassDomain = const [],
    this.mtu = 1400,
  });

  VpnState copyWith({int? mtu}) => VpnState(
    stack: stack,
    vpnProps: vpnProps,
    captureAll: captureAll,
    routeAddress: routeAddress,
    bypassDomain: bypassDomain,
    mtu: mtu ?? this.mtu,
  );

  @override
  bool operator ==(Object other) =>
      other is VpnState &&
      other.stack == stack &&
      other.vpnProps == vpnProps &&
      other.captureAll == captureAll &&
      const ListEquality<String>().equals(other.routeAddress, routeAddress) &&
      const ListEquality<String>().equals(other.bypassDomain, bypassDomain) &&
      other.mtu == mtu;

  @override
  int get hashCode => Object.hash(
    stack,
    vpnProps,
    captureAll,
    const ListEquality<String>().hash(routeAddress),
    const ListEquality<String>().hash(bypassDomain),
    mtu,
  );
}

@freezed
abstract class SharedState with _$SharedState {
  const factory SharedState({
    SetupParams? setupParams,
    VpnOptions? vpnOptions,
    required String stopTip,
    required String startTip,
    required String currentProfileName,
    required String stopText,
    @Default(true) bool quickTileCollapsePanel,
    // The language picked in the app, for the notification; null is the
    // system's.
    String? locale,
    // For a start without the app (the tile): whether the LAN may use the
    // port, so it is checked on every address, and what to say when
    // another program holds it.
    @Default(false) bool allowLan,
    @Default('') String portTakenTip,
    // What a start without the app says when the bundled geo databases cannot
    // be copied (a full storage).
    @Default('') String geoSeedFailedTip,
  }) = _SharedState;

  factory SharedState.fromJson(Map<String, Object?> json) =>
      _$SharedStateFromJson(json);
}

extension SharedStateExt on SharedState {
  SharedState get needSyncSharedState => copyWith(setupParams: null);
}

final class ComputeGroupsState {
  final ProxiesData proxiesData;
  final ProxiesSortType sortType;
  final DelayMap delayMap;
  final Map<String, String> selectedMap;
  final String defaultTestUrl;

  const ComputeGroupsState({
    required this.proxiesData,
    required this.sortType,
    required this.delayMap,
    required this.selectedMap,
    required this.defaultTestUrl,
  });
}

final class MakeRealProfileState {
  final String profilesPath;
  final Map<String, dynamic> rawConfig;
  final ClashConfig realPatchConfig;
  final bool overrideDns;
  final bool appendSystemDns;
  final List<Rule> addedRules;
  final String defaultUA;
  final GeoUpdateInterval geoUpdateInterval;

  const MakeRealProfileState({
    required this.profilesPath,
    required this.rawConfig,
    required this.realPatchConfig,
    required this.overrideDns,
    required this.appendSystemDns,
    required this.addedRules,
    required this.defaultUA,
    this.geoUpdateInterval = GeoUpdateInterval.off,
  });
}

final class MigrationData {
  final Map<String, Object?>? configMap;
  final List<Rule> rules;
  final List<Script> scripts;
  final List<Profile> profiles;
  final List<ProfileRuleLink> links;
  final List<NetworkRule> networkRules;

  const MigrationData({
    this.configMap,
    this.rules = const [],
    this.scripts = const [],
    this.profiles = const [],
    this.links = const [],
    this.networkRules = const [],
  });

  MigrationData copyWith({
    List<Rule>? rules,
    List<Script>? scripts,
    List<Profile>? profiles,
    List<ProfileRuleLink>? links,
    List<NetworkRule>? networkRules,
  }) => MigrationData(
    configMap: configMap,
    rules: rules ?? this.rules,
    scripts: scripts ?? this.scripts,
    profiles: profiles ?? this.profiles,
    links: links ?? this.links,
    networkRules: networkRules ?? this.networkRules,
  );
}

final class SetupState {
  final int? profileId;
  final int? profileLastUpdateDate;
  final OverwriteType overwriteType;
  final List<Rule> addedRules;
  final Script? script;
  final bool overrideDns;
  final Dns dns;
  final Set<String> dnsOverrideKeys;
  final SnifferSettings sniffer;
  // Switching the lists on demand rewrites the user's geo rules.
  final bool onDemandLists;

  const SetupState({
    required this.profileId,
    required this.profileLastUpdateDate,
    required this.overwriteType,
    required this.addedRules,
    required this.script,
    required this.overrideDns,
    required this.dns,
    required this.dnsOverrideKeys,
    this.sniffer = const SnifferSettings(),
    this.onDemandLists = false,
  });

  SetupState copyWith({
    Object? profileId = _keep,
    Object? profileLastUpdateDate = _keep,
    OverwriteType? overwriteType,
    List<Rule>? addedRules,
    Object? script = _keep,
    SnifferSettings? sniffer,
    bool? onDemandLists,
  }) => SetupState(
    profileId: identical(profileId, _keep) ? this.profileId : profileId as int?,
    profileLastUpdateDate: identical(profileLastUpdateDate, _keep)
        ? this.profileLastUpdateDate
        : profileLastUpdateDate as int?,
    overwriteType: overwriteType ?? this.overwriteType,
    addedRules: addedRules ?? this.addedRules,
    script: identical(script, _keep) ? this.script : script as Script?,
    overrideDns: overrideDns,
    dns: dns,
    dnsOverrideKeys: dnsOverrideKeys,
    sniffer: sniffer ?? this.sniffer,
    onDemandLists: onDemandLists ?? this.onDemandLists,
  );

  @override
  bool operator ==(Object other) =>
      other is SetupState &&
      other.profileId == profileId &&
      other.profileLastUpdateDate == profileLastUpdateDate &&
      other.overwriteType == overwriteType &&
      const ListEquality<Rule>().equals(other.addedRules, addedRules) &&
      other.script == script &&
      other.overrideDns == overrideDns &&
      other.dns == dns &&
      const SetEquality<String>().equals(
        other.dnsOverrideKeys,
        dnsOverrideKeys,
      ) &&
      other.sniffer == sniffer &&
      other.onDemandLists == onDemandLists;

  @override
  int get hashCode => Object.hash(
    profileId,
    profileLastUpdateDate,
    overwriteType,
    const ListEquality<Rule>().hash(addedRules),
    script,
    overrideDns,
    dns,
    const SetEquality<String>().hash(dnsOverrideKeys),
    sniffer,
    onDemandLists,
  );
}

extension SetupStateExt on SetupState {
  bool needSetup(SetupState? lastSetupState) {
    if (lastSetupState == null) {
      return false;
    }
    if (profileId != lastSetupState.profileId) {
      return true;
    }
    if (profileLastUpdateDate != lastSetupState.profileLastUpdateDate) {
      return true;
    }
    final scriptIsChange = script != lastSetupState.script;
    // The mode decides which of the rules and the script the config takes,
    // so switching it rebuilds even when neither of them changed.
    if (overwriteType != lastSetupState.overwriteType) {
      return true;
    } else {
      if (overwriteType == OverwriteType.script) {
        if (scriptIsChange) {
          return true;
        }
      }
      if (overwriteType == OverwriteType.standard) {
        if (!ruleListEquality.equals(addedRules, lastSetupState.addedRules)) {
          return true;
        }
      }
    }
    if (overrideDns != lastSetupState.overrideDns) {
      return true;
    }
    // Not gated on overrideDns: _makeRealProfileTask also applies this DNS
    // block when the profile leaves dns.enable off, so an edit rebuilds either
    // way.
    if (dns != lastSetupState.dns) {
      return true;
    }
    if (sniffer != lastSetupState.sniffer) {
      return true;
    }
    if (onDemandLists != lastSetupState.onDemandLists) {
      return true;
    }
    if (!const SetEquality<String>().equals(
      dnsOverrideKeys,
      lastSetupState.dnsOverrideKeys,
    )) {
      return true;
    }
    return false;
  }
}
