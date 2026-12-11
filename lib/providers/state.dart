import 'dart:io';

import 'package:flint/providers/plugins.dart';
import 'package:flint/common/common.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'applied_core.dart';
import 'config.dart';
import 'database.dart';
import 'run_state.dart';

part 'generated/state.g.dart';

@riverpod
GroupsState currentGroupsState(Ref ref) {
  final mode = ref.watch(
    patchClashConfigProvider.select((state) => state.mode),
  );
  final groups = ref.watch(
    groupsProvider.select(
      (state) => state.map((item) {
        return item.copyWith(
          now: '',
          all: item.all.map((proxy) => proxy.copyWith(now: '')).toList(),
        );
      }),
    ),
  );
  return GroupsState(
    value: switch (mode) {
      Mode.direct => [],
      Mode.global => groups.toList(),
      Mode.rule =>
        groups
            .where((item) => item.hidden == false)
            .where((element) => element.name != GroupName.GLOBAL.name)
            .toList(),
    },
  );
}

@riverpod
UpdateParams updateParams(Ref ref) {
  final routeMode = ref.watch(
    networkSettingProvider.select((state) => state.routeMode),
  );
  return ref.watch(
    patchClashConfigProvider.select(
      (state) => UpdateParams(
        tun: state.tun.getRealTun(routeMode),
        allowLan: state.allowLan,
        findProcessMode: state.findProcessMode,
        mode: state.mode,
        logLevel: state.logLevel,
        ipv6: state.ipv6,
        tcpConcurrent: state.tcpConcurrent,
        mixedPort: state.mixedPort,
      ),
    ),
  );
}

@riverpod
VpnState vpnState(Ref ref) {
  final vpnProps = ref.watch(vpnSettingProvider);
  final routeMode = ref.watch(
    networkSettingProvider.select((state) => state.routeMode),
  );
  final bypassDomain = ref.watch(
    networkSettingProvider.select((state) => state.bypassDomain),
  );
  final tun = ref.watch(patchClashConfigProvider.select((state) => state.tun));
  final captureAll = ref.watch(
    patchClashConfigProvider.select((state) => state.mode == Mode.global),
  );
  final realTun = tun.getRealTun(routeMode);
  return VpnState(
    stack: tun.stack,
    vpnProps: vpnProps,
    captureAll: captureAll,
    routeAddress: realTun.routeAddress,
    // Only baked into the Builder when the system HTTP proxy is on; otherwise it
    // is inert and must not trigger a needless re-establish.
    bypassDomain: vpnProps.systemProxy ? bypassDomain : const [],
    mtu: realTun.mtu,
  );
}

@riverpod
bool isStart(Ref ref) {
  return ref.watch(runStateProvider.select((s) => s.runningSince != null));
}

@riverpod
String realTestUrl(Ref ref, [String? testUrl]) {
  final currentTestUrl = ref.watch(appSettingProvider).testUrl;
  return testUrl.takeFirstValid([currentTestUrl]);
}

@riverpod
int? getDelay(Ref ref, {required String proxyName, String? testUrl}) {
  final currentTestUrl = ref.watch(realTestUrlProvider(testUrl));
  final proxyState = ref.watch(realSelectedProxyStateProvider(proxyName));
  final delayTestUrl = getDelayTestUrl(
    proxyName: proxyState.proxyName,
    testUrl: proxyState.testUrl.takeFirstValid([currentTestUrl]),
  );
  final delay = ref.watch(
    delayDataSourceProvider.select((state) {
      final delayMap = state[delayTestUrl];
      return delayMap?[proxyState.proxyName];
    }),
  );

  return delay;
}

@riverpod
Map<String, String> selectedMap(Ref ref) {
  final selectedMap = ref.watch(
    currentProfileProvider.select((state) => state?.selectedMap ?? {}),
  );
  return selectedMap;
}

@riverpod
Profile? currentProfile(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@riverpod
SelectedProxyState realSelectedProxyState(Ref ref, String proxyName) {
  final groups = ref.watch(groupsProvider);
  final selectedMap = ref.watch(selectedMapProvider);
  return computeRealSelectedProxyState(
    proxyName,
    groups: groups,
    selectedMap: selectedMap,
  );
}

@riverpod
String? getProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(
    selectedMapProvider.select((state) => state[groupName]),
  );
  return proxyName;
}

@riverpod
String? getSelectedProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(getProxyNameProvider(groupName));
  final group = ref.watch(
    groupsProvider.select((state) => state.getGroup(groupName)),
  );
  return group?.getCurrentSelectedName(proxyName ?? '');
}

@riverpod
({bool init, int checks}) checkIp(Ref ref) {
  final isInit = ref.watch(initProvider);
  final checkIpNum = ref.watch(checkIpNumProvider);
  return (init: isInit, checks: checkIpNum);
}

/// The system's colors, read once at launch: its accent, and the primary
/// color of the wallpaper palette per brightness.
@immutable
class SystemColors {
  final Color accent;
  final ({Color light, Color dark})? wallpaper;

  const SystemColors({
    this.accent = const Color(defaultPrimaryColor),
    this.wallpaper,
  });
}

/// The defaults until launch reads the system's ([bootstrap]): the
/// plugin can throw, and the theme reads this either way.
final systemColorsProvider = Provider<SystemColors>(
  (_) => const SystemColors(),
);

@riverpod
ColorScheme genColorScheme(
  Ref ref,
  Brightness brightness, {
  Color? color,
  bool ignoreConfig = false,
}) {
  final (primaryColor, schemeVariant) = ref.watch(
    themeSettingProvider.select(
      (state) => (state.primaryColor, state.schemeVariant),
    ),
  );
  if (color == null && (ignoreConfig == true || primaryColor == null)) {
    final system = ref.watch(systemColorsProvider);
    return ColorScheme.fromSeed(
      seedColor: switch (system.wallpaper) {
        null => system.accent,
        final wallpaper when brightness == Brightness.dark => wallpaper.dark,
        final wallpaper => wallpaper.light,
      },
      brightness: brightness,
      dynamicSchemeVariant: schemeVariant,
    );
  }
  return ColorScheme.fromSeed(
    seedColor: color ?? Color(primaryColor!),
    brightness: brightness,
    dynamicSchemeVariant: schemeVariant,
  );
}

@riverpod
SetupState? currentSetupState(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  return ref.watch(setupStateProvider(profileId)).value;
}

@riverpod
Brightness currentBrightness(Ref ref) {
  final themeMode = ref.watch(
    themeSettingProvider.select((state) => state.themeMode),
  );
  final systemBrightness = ref.watch(systemBrightnessProvider);
  return switch (themeMode) {
    ThemeMode.system => systemBrightness,
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
  };
}

@riverpod
({bool onProxies, ProxiesSortType sort}) needUpdateGroups(Ref ref) {
  final isProxies = ref.watch(
    currentPageLabelProvider.select((state) => state == PageLabel.proxies),
  );
  final sortType = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.sortType),
  );
  return (onProxies: isProxies, sort: sortType);
}

@riverpod
SharedState sharedState(Ref ref) {
  // A record compares the map by identity, so this reruns more often than
  // the selection changes; SharedState compares deeply, and listeners hear
  // only a real change.
  final (currentProfileName, selectedMap) = ref.watch(
    currentProfileProvider.select(
      (state) =>
          (state?.label ?? '', state?.selectedMap ?? const <String, String>{}),
    ),
  );
  final testUrl = ref.watch(
    appSettingProvider.select((state) => state.testUrl),
  );
  final quickTileCollapsePanel = ref.watch(
    appSettingProvider.select((state) => state.quickTileCollapsePanel),
  );
  final locale = ref.watch(appSettingProvider.select((state) => state.locale));
  final bypassDomain = ref.watch(
    networkSettingProvider.select((state) => state.bypassDomain),
  );
  final port = ref.watch(
    patchClashConfigProvider.select((state) => state.mixedPort),
  );
  final stack = ref
      .watch(patchClashConfigProvider.select((state) => state.tun.stack))
      .name;
  final allowLan = ref.watch(
    patchClashConfigProvider.select((state) => state.allowLan),
  );
  final routeMode = ref.watch(
    networkSettingProvider.select((state) => state.routeMode),
  );
  final routeAddress = ref.watch(
    patchClashConfigProvider.select(
      (state) => state.tun.getRealTun(routeMode).routeAddress,
    ),
  );
  final mtu = ref.watch(
    patchClashConfigProvider.select(
      (state) => state.tun.getRealTun(routeMode).mtu,
    ),
  );
  final vpnSetting = ref.watch(vpnSettingProvider);
  // The set accepted with the config the core runs, read for that profile
  // at that revision: never the selection's, which on a failed read still
  // holds the set of the profile chosen before.
  final effectiveAcl =
      ref.watch(appliedCoreProvider.select((state) => state.accessControl)) ??
      const AccessControlProps();
  return SharedState(
    currentProfileName: currentProfileName,
    stopText: appLocalizations.stop,
    stopTip: appLocalizations.stopVpn,
    startTip: appLocalizations.startVpn,
    quickTileCollapsePanel: quickTileCollapsePanel,
    locale: locale,
    allowLan: allowLan,
    portTakenTip: appLocalizations.homePortTaken(port),
    geoSeedFailedTip: appLocalizations.geoSeedFailed,
    liveUpdate: ref.watch(appSettingProvider.select((s) => s.liveUpdate)),
    setupParams: SetupParams(selectedMap: selectedMap, testUrl: testUrl),
    vpnOptions: VpnOptions(
      enable: vpnSetting.enable,
      stack: stack,
      systemProxy: vpnSetting.systemProxy,
      port: port,
      ipv6: vpnSetting.ipv6,
      dnsHijacking: vpnSetting.dnsHijacking,
      accessControlProps: effectiveAcl,
      allowBypass: vpnSetting.allowBypass,
      bypassDomain: bypassDomain,
      routeAddress: routeAddress,
      mtu: mtu,
    ),
  );
}

@riverpod
Profile? profile(Ref ref, int? profileId) {
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@riverpod
Future<Script?> script(Ref ref, int? scriptId) async {
  final script = await ref.watch(
    scriptsProvider.future.select((state) async {
      final scripts = await state;
      return scripts.get(scriptId);
    }),
  );
  return script;
}

@riverpod
Future<SetupState> setupState(Ref ref, int? profileId) async {
  final profile = ref.watch(profileProvider(profileId));
  final scriptId = profile?.scriptId;
  final profileLastUpdateDate = profile?.revision;
  final overwriteType = profile?.overwriteType ?? OverwriteType.standard;
  final dns = ref.watch(patchClashConfigProvider.select((state) => state.dns));
  final dnsOverrideKeys = ref.watch(
    patchClashConfigProvider.select((state) => state.dnsOverrideKeys),
  );
  final sniffer = ref.watch(
    patchClashConfigProvider.select((state) => state.sniffer),
  );
  final onDemandLists = ref.watch(
    patchClashConfigProvider.select((state) => state.onDemandLists),
  );
  final script = await ref.watch(scriptProvider(scriptId).future);
  final overrideDns = ref.watch(overrideDnsProvider);
  final List<Rule> addedRules = profileId != null
      ? await ref.watch(addedRuleStreamProvider(profileId).future)
      : [];
  return SetupState(
    profileId: profileId,
    profileLastUpdateDate: profileLastUpdateDate,
    overwriteType: overwriteType,
    addedRules: addedRules,
    script: script,
    overrideDns: overrideDns,
    dns: dns,
    dnsOverrideKeys: dnsOverrideKeys,
    sniffer: sniffer,
    onDemandLists: onDemandLists,
  );
}

// The subtitle under the override switch has to state which DNS block the core
// ends up with, not what the switch alone implies.
@riverpod
Future<DnsSource?> dnsSource(Ref ref) async {
  final overrideDns = ref.watch(overrideDnsProvider);
  final profile = ref.watch(currentProfileProvider);

  Map<String, dynamic>? profileConfig;
  if (!overrideDns && profile != null) {
    try {
      profileConfig = await ref
          .read(coreControllerProvider)
          .getConfig(profile.id);
    } catch (e) {
      commonPrint.log('dnsSource: yaml read failed: ${errorText(e)}');
    }
  }

  return resolveDnsSource(
    overrideDns: overrideDns,
    profileConfig: profileConfig,
  );
}

@riverpod
Future<AccessControlProps> effectiveAccessControl(Ref ref) async {
  final isGlobalMode =
      ref.watch(patchClashConfigProvider.select((state) => state.mode)) ==
      Mode.global;
  final profileId = ref.watch(currentProfileIdProvider);
  final profile = ref.watch(currentProfileProvider);

  // An app set that cannot be known is an error, never "no apps": that one
  // puts every app in the tunnel. On an error the last known set stands
  // (`.value` keeps it), and the tunnel is not built with the wrong one.
  if (!isGlobalMode && profileId != null && profile == null) {
    throw StateError('profile $profileId is not loaded');
  }
  Map<String, dynamic>? profileConfig;
  if (!isGlobalMode && profile != null) {
    profileConfig = await readProfileTunPackages(
      profile.id,
      core: ref.read(coreControllerProvider),
    );
  }

  return resolveEffectiveAccessControl(
    isGlobalMode: isGlobalMode,
    profileConfig: profileConfig,
  );
}

/// The app set the tunnel is built with for [profile] as it is now, read
/// for that profile alone: the set an apply of it is accepted with. A profile
/// whose set cannot be read is an error, never another profile's set or
/// every app; the apply is then refused and the tunnel stays as it is.
Future<AccessControlProps> accessControlFor(
  Profile? profile, {
  required bool isGlobalMode,
  required CoreController core,
}) async => resolveEffectiveAccessControl(
  isGlobalMode: isGlobalMode,
  profileConfig: isGlobalMode || profile == null
      ? null
      : await readProfileTunPackages(profile.id, core: core),
);

// The profile's tun keys: from the core, as it reads the file it runs, or
// from the file itself when the core does not answer (restarting, busy).
// Throws a [StateError] when neither can read it: an error is not retried,
// so a start waiting on the app set is not held up by retries.
Future<Map<String, dynamic>?> readProfileTunPackages(
  int profileId, {
  required CoreController core,
}) async {
  try {
    return await core.getConfig(profileId);
  } catch (e) {
    commonPrint.log(
      'effectiveAccessControl: core read failed, reading the file: '
      '${errorText(e)}',
    );
  }
  final String text;
  try {
    text = await File(
      await appPath.getProfilePath(profileId.toString()),
    ).readAsString();
  } on FileSystemException catch (e) {
    throw StateError('profile $profileId cannot be read: ${e.osError}');
  }
  final config = ProfileRulesDocument(text).tunPackagesConfig;
  if (config == null) {
    throw StateError('profile $profileId: tun cannot be read without the core');
  }
  return config;
}
