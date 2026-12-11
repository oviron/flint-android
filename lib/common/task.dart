import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/rule_lists.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:yaml/yaml.dart' show YamlException, YamlMap, loadYaml;

Future<T> decodeJSONTask<T>(String data) async {
  return await compute<String, T>(_decodeJSON, data);
}

Future<T> _decodeJSON<T>(String content) async {
  return json.decode(content);
}

Future<String> encodeYamlTask<T>(T data) async {
  return await compute<T, String>(_encodeYaml, data);
}

Future<String> _encodeYaml<T>(T content) async {
  return yaml.encode(content);
}

Future<List<Group>> toGroupsTask(ComputeGroupsState data) async {
  return await compute<ComputeGroupsState, List<Group>>(_toGroupsTask, data);
}

Future<List<Group>> _toGroupsTask(ComputeGroupsState state) async {
  final proxiesData = state.proxiesData;
  final all = proxiesData.all;
  final sortType = state.sortType;
  final delayMap = state.delayMap;
  final selectedMap = state.selectedMap;
  final defaultTestUrl = state.defaultTestUrl;
  final proxies = proxiesData.proxies;
  if (proxies.isEmpty) return [];
  final groupsRaw = all
      .where((name) {
        final proxy = proxies[name] ?? {};
        return GroupTypeExtension.valueList.contains(proxy['type']);
      })
      .map((groupName) {
        final group = proxies[groupName];
        group['all'] = ((group['all'] ?? []) as List)
            .map((name) => proxies[name])
            .where((proxy) => proxy != null)
            .toList();
        return group;
      })
      .toList();
  final groups = groupsRaw.map((e) => Group.fromJson(e)).toList();
  return computeSort(
    groups: groups,
    sortType: sortType,
    delayMap: delayMap,
    selectedMap: selectedMap,
    defaultTestUrl: defaultTestUrl,
  );
}

bool profileSetsKey(String profileYaml, String key) => RegExp(
  '^\\uFEFF?["\']?${RegExp.escape(key)}["\']?\\s*:',
  multiLine: true,
).hasMatch(profileYaml);

// The core parses a profile into mihomo's RawConfig, which fills these in when
// the YAML leaves them out; dropping them lets the app settings apply. Of
// `geox-url`, only the addresses the profile gives stay.
Map<String, dynamic> dropCoreDefaults(
  Map<String, dynamic> rawConfig,
  String profileYaml,
) {
  const keys = [
    'find-process-mode',
    'global-ua',
    'geo-auto-update',
    'geo-update-interval',
  ];
  final config = {
    for (final entry in rawConfig.entries)
      if (!keys.contains(entry.key) || profileSetsKey(profileYaml, entry.key))
        entry.key: entry.value,
  };
  if (!config.containsKey('sniffer') && !config.containsKey('geox-url')) {
    return config;
  }
  final Object? source;
  try {
    source = loadYaml(profileYaml);
  } on YamlException {
    // Keep the blocks if only the core could parse the profile.
    return config;
  }
  final profile = source is YamlMap ? source : const <Object?, Object?>{};
  if (!profile.containsKey('sniffer')) config.remove('sniffer');
  final geoXUrl = config.remove('geox-url');
  final own = profile['geox-url'];
  if (geoXUrl is Map && own is Map) {
    config['geox-url'] = {
      for (final MapEntry(:key, :value) in geoXUrl.entries)
        if (own[key] is String && (own[key] as String).isNotEmpty) key: value,
    };
  }
  return config;
}

typedef _RealProfile = ({
  Map<String, dynamic> config,
  List<CachedProvider> cached,
});

/// The config the core runs, built away from the UI. Then the files of its
/// http providers the cache still has under their old names move to the
/// new ones ([moveLegacyProviderCache]); a move that fails is tried again by
/// the next build.
Future<Map<String, dynamic>> makeRealProfileTask(
  MakeRealProfileState data,
) async {
  final built = await compute<MakeRealProfileState, _RealProfile>(
    _makeRealProfileTask,
    data,
  );
  try {
    await moveLegacyProviderCache(
      join(data.profilesPath, 'providers'),
      built.cached,
    );
  } catch (e) {
    commonPrint.log('moveLegacyProviderCache: ${errorText(e)}');
  }
  return built.config;
}

Future<_RealProfile> _makeRealProfileTask(MakeRealProfileState data) async {
  final cached = <CachedProvider>[];
  // Where an http provider is cached, noted for the move of the old names.
  String cachePath(
    String type,
    String name,
    Map<Object?, Object?> provider,
    Object? userAgent,
  ) {
    final key = providerCacheKey(name, provider, userAgent: userAgent);
    cached.add((type: type, key: key));
    return providerCachePath(join(data.profilesPath, 'providers'), type, key);
  }

  final rawConfig = Map.from(data.rawConfig);
  final realPatchConfig = data.realPatchConfig;
  final overrideDns = data.overrideDns;
  final addedRules = data.addedRules;
  final appendSystemDns = data.appendSystemDns;
  final defaultUA = data.defaultUA;
  rawConfig['external-ui'] = '';
  rawConfig['interface-name'] = '';
  rawConfig['external-ui-url'] = '';
  rawConfig['tcp-concurrent'] = realPatchConfig.tcpConcurrent;
  rawConfig['ipv6'] = realPatchConfig.ipv6;
  rawConfig['log-level'] = realPatchConfig.logLevel.name;
  rawConfig['mixed-port'] = realPatchConfig.mixedPort;
  rawConfig['port'] = realPatchConfig.port;
  rawConfig['socks-port'] = realPatchConfig.socksPort;
  // Transparent proxy ports need root on Android: a profile's never open.
  rawConfig.remove('redir-port');
  rawConfig.remove('tproxy-port');
  // A profile that sets find-process-mode keeps it; see dropCoreDefaults.
  rawConfig['find-process-mode'] ??= realPatchConfig.findProcessMode.name;
  rawConfig['allow-lan'] = realPatchConfig.allowLan;
  rawConfig['mode'] = realPatchConfig.mode.name;
  final tun = _mapAt(rawConfig, 'tun');
  tun['enable'] = realPatchConfig.tun.enable;
  tun['device'] = realPatchConfig.tun.device;
  tun['dns-hijack'] = realPatchConfig.tun.dnsHijack;
  // The tunnel takes its stack from the VPN options, not from this key.
  tun['stack'] = realPatchConfig.tun.stack.name;
  tun['route-address'] = realPatchConfig.tun.routeAddress;
  tun['auto-route'] = realPatchConfig.tun.autoRoute;
  rawConfig['geodata-loader'] = realPatchConfig.geodataLoader.name;
  final snifferSettings = realPatchConfig.sniffer;
  if (snifferSettings.config.enable &&
      (snifferSettings.policy == SnifferPolicy.replace ||
          !rawConfig.containsKey('sniffer'))) {
    rawConfig['sniffer'] = snifferSettings.toCoreJson();
  }
  final sniffer = rawConfig['sniffer'];
  final sniff = sniffer is Map ? sniffer['sniff'] : null;
  if (sniff is Map) {
    for (final value in sniff.values) {
      final ports = value is Map ? value['ports'] : null;
      if (ports is List) {
        value['ports'] = [for (final port in ports) port.toString()];
      }
    }
  }
  // Default proxy: DIRECT routes the provider's own download via
  // SpecialProxy and skips user rules; otherwise a trailing MATCH,REJECT
  // REJECTs the fetch and the provider never loads.
  void confineProviders(String key, String type) {
    final providers = rawConfig[key];
    if (providers is! Map) {
      return;
    }
    for (final MapEntry(:key, value: provider) in providers.entries) {
      if (provider is! Map || provider['type'] != 'http') {
        continue;
      }
      if (provider['url'] is String) {
        provider['path'] = cachePath(
          type,
          '$key',
          provider,
          rawConfig['global-ua'] ?? defaultUA,
        );
      }
      provider['proxy'] ??= 'DIRECT';
    }
  }

  confineProviders('proxy-providers', 'proxies');
  confineProviders('rule-providers', 'rules');
  _mapAt(rawConfig, 'profile')['store-selected'] = false;
  // The app's addresses, but for any the profile gives itself.
  final ownGeoXUrl = rawConfig['geox-url'];
  rawConfig['geox-url'] = {
    ...realPatchConfig.geoXUrl.toJson(),
    if (ownGeoXUrl is Map) ...ownGeoXUrl,
  };
  // The core keeps the databases in use fresh on this schedule, the app
  // open or closed. A profile that schedules it itself keeps its own
  // values; see dropCoreDefaults.
  final geoHours = data.geoUpdateInterval.duration?.inHours ?? 0;
  rawConfig['geo-auto-update'] ??= geoHours > 0;
  if (geoHours > 0) {
    rawConfig['geo-update-interval'] ??= geoHours;
  }
  rawConfig['global-ua'] ??= defaultUA;
  // The core dropped `global-client-fingerprint` (it only warns about it):
  // every TLS node without a fingerprint of its own gets the profile's, or
  // chrome. Nodes from a subscription keep what it sends.
  final global = rawConfig.remove('global-client-fingerprint');
  final fingerprint = global is String && global.isNotEmpty ? global : 'chrome';
  final proxies = rawConfig['proxies'];
  if (proxies is List) {
    for (final proxy in proxies.whereType<Map<dynamic, dynamic>>()) {
      withDefaultFingerprint(proxy, fingerprint);
    }
    for (final warning in collectWeakCipherWarnings(
      proxies.whereType<Map<dynamic, dynamic>>(),
    )) {
      commonPrint.log(warning, logLevel: LogLevel.warning);
    }
  }
  final hosts = _mapAt(rawConfig, 'hosts');
  for (final host in realPatchConfig.hosts.entries) {
    hosts[host.key] = host.value.splitByMultipleSeparators;
  }
  var dnsConfig = _mapAt(rawConfig, 'dns');
  final isEnableDns = dnsConfig['enable'] == true;
  const systemDns = 'system://';
  if (overrideDns || !isEnableDns) {
    // An emptied server list never reaches the core, which refuses it: a
    // partial override keeps the profile's list, a full one Flint's default.
    final ownDns = realPatchConfig.dns;
    final emptyLists = emptyDnsServerKeys(ownDns);
    final filled = ownDns.withServersFilled();
    final dns = switch (!isEnableDns) {
      true => filled.copyWith(nameserver: [...filled.nameserver, systemDns]),
      false => filled,
    };
    final appDns = dns.supportedByCore().toJson()
      ..['nameserver-policy'] = {
        for (final entry in dns.nameserverPolicy.entries)
          entry.key: entry.value.splitByMultipleSeparators,
      }
      ..['proxy-server-nameserver-policy'] = {
        for (final entry in dns.proxyServerNameserverPolicy.entries)
          entry.key: entry.value.splitByMultipleSeparators,
      };
    final keys = realPatchConfig.dnsOverrideKeys;
    if (!isEnableDns || keys.containsAll(allDnsKeys)) {
      dnsConfig = rawConfig['dns'] = appDns;
    } else {
      for (final key in keys) {
        if (emptyLists.contains(key)) continue;
        if (appDns.containsKey(key)) dnsConfig[key] = appDns[key];
      }
    }
  }
  // proxy-server-nameserver resolves the proxy node's own domain. Without a
  // system:// fallback it strands the whole tunnel when the configured DoT/DoH
  // is blocked (RU drops :853); unconditional because that failure is total.
  final proxyServerNameserver = _stringsAt(
    dnsConfig,
    'proxy-server-nameserver',
  );
  dnsConfig['proxy-server-nameserver'] = [
    if (!proxyServerNameserver.contains(systemDns)) systemDns,
    ...proxyServerNameserver,
  ];
  if (appendSystemDns) {
    final nameserver = _stringsAt(dnsConfig, 'nameserver');
    dnsConfig['nameserver'] = [
      ...nameserver,
      if (!nameserver.contains(systemDns)) systemDns,
    ];
  }
  List<String> rules = _stringsAt(rawConfig, 'rules');
  rawConfig.remove('rules');
  // IN-TYPE matches Type and ignores Process: covers both INNER paths
  // (GeoX fetch with Process=mihomo, DoH with Process="") so a trailing
  // MATCH,REJECT in whitelist profiles doesn't strand them.
  const innerBypassRule = 'IN-TYPE,INNER,DIRECT';
  final hasUserInnerRule = rules.any(
    (r) =>
        r.startsWith('IN-TYPE,INNER,') || r.startsWith('PROCESS-NAME,mihomo,'),
  );
  if (!hasUserInnerRule) rules.insert(0, innerBypassRule);
  rawConfig['rules'] = rules;
  if (addedRules.isNotEmpty) {
    final parsedNewRules = addedRules
        .map((item) => ParsedRule.parseString(item.value))
        .toList();
    final hasMatchPlaceholder = parsedNewRules.any(
      (item) => item.ruleTarget?.toUpperCase() == 'MATCH',
    );
    String? replacementTarget;

    if (hasMatchPlaceholder) {
      for (int i = rules.length - 1; i >= 0; i--) {
        final parsed = ParsedRule.parseString(rules[i]);
        if (parsed.ruleAction == RuleAction.MATCH) {
          final target = parsed.ruleTarget;
          if (target != null && target.isNotEmpty) {
            replacementTarget = target;
            break;
          }
        }
      }
    }
    final List<String> finalAddedRules;

    finalAddedRules = [];
    int droppedMatchPlaceholderCount = 0;
    final exitGroup = exitGroupOfConfig(rawConfig);
    // A rule sent via VPN goes to the exit group of this config. Without
    // one the build is refused: left out, the rule would let its traffic
    // fall to the rules below, often straight past the VPN.
    final viaVpn = parsedNewRules
        .where((r) => r.ruleTarget == overrideVpnTarget)
        .length;
    if (viaVpn > 0 && exitGroup == null) throw NoExitGroupException(viaVpn);
    for (int i = 0; i < parsedNewRules.length; i++) {
      final parsed = parsedNewRules[i];
      if (parsed.ruleTarget == overrideVpnTarget) {
        finalAddedRules.add(parsed.copyWith(ruleTarget: exitGroup).value);
        continue;
      }
      final isMatchPlaceholder = parsed.ruleTarget?.toUpperCase() == 'MATCH';
      if (!isMatchPlaceholder) {
        finalAddedRules.add(addedRules[i].value);
        continue;
      }
      if (replacementTarget?.isNotEmpty == true) {
        finalAddedRules.add(
          parsed.copyWith(ruleTarget: replacementTarget).value,
        );
      } else {
        droppedMatchPlaceholderCount++;
      }
    }
    if (droppedMatchPlaceholderCount > 0) {
      commonPrint.log(
        'Dropped $droppedMatchPlaceholderCount added rule(s) with target=MATCH: '
        'no concrete MATCH rule in base config to derive replacement target. '
        'These would have produced an invalid mihomo config.',
        logLevel: LogLevel.warning,
      );
    }
    rules = [..._withOnDemandLists(data, rawConfig, finalAddedRules), ...rules];
  }
  rawConfig['rules'] = rules;
  return (config: Map<String, dynamic>.from(rawConfig), cached: cached);
}

// The user's GEOSITE and GEOIP rules with lists downloaded on demand before
// them, when that is on; the profile's own rules stay as written.
List<String> _withOnDemandLists(
  MakeRealProfileState data,
  Map<dynamic, dynamic> rawConfig,
  List<String> addedRules,
) {
  if (!data.realPatchConfig.onDemandLists) return addedRules;
  final own = rawConfig['rule-providers'];
  // A malformed block is the core's to refuse, not ours to replace.
  if (own != null && own is! Map) return addedRules;
  final lists = onDemandLists(
    addedRules,
    exit: exitGroupOfConfig(rawConfig),
    taken: own is Map ? own.keys : const [],
  );
  if (lists.providers.isEmpty) return lists.rules;
  final ruleProviders = _mapAt(rawConfig, 'rule-providers');
  for (final MapEntry(key: name, value: provider) in lists.providers.entries) {
    // In the cache every profile shares: offline, the last copy is used.
    provider['path'] = providerCachePath(
      join(data.profilesPath, 'providers'),
      'rules',
      providerCacheKey(name, provider, userAgent: rawConfig['global-ua']),
    );
    ruleProviders[name] = provider;
  }
  return lists.rules;
}

Map<dynamic, dynamic> _mapAt(Map<dynamic, dynamic> config, String key) {
  final value = config[key];
  if (value is Map) {
    return value;
  }
  return config[key] = <String, dynamic>{};
}

List<String> _stringsAt(Map<dynamic, dynamic> config, String key) {
  final value = config[key];
  return value is List ? value.whereType<String>().toList() : [];
}

typedef _ShakeArgs = ({
  Iterable<int> profileIds,
  Iterable<int> scriptIds,
  RootIsolateToken token,
});

Future<List<String>> shakingProfileTask({
  required Iterable<int> profileIds,
  required Iterable<int> scriptIds,
}) async {
  return await compute<_ShakeArgs, List<String>>(_shakingProfileTask, (
    profileIds: profileIds,
    scriptIds: scriptIds,
    token: RootIsolateToken.instance!,
  ));
}

Future<List<String>> _shakingProfileTask(_ShakeArgs args) async {
  final (:profileIds, :scriptIds, :token) = args;
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  return storeFilesExcept(
    profilesDir: await appPath.profilesPath,
    scriptsDir: await appPath.scriptsDirPath,
    profileIds: profileIds,
    scriptIds: scriptIds,
  );
}

/// The files in [profilesDir] and [scriptsDir] of no profile in [profileIds]
/// and no script in [scriptIds]; what is kept beside a profile file, in
/// folders, stays.
List<String> storeFilesExcept({
  required String profilesDir,
  required String scriptsDir,
  required Iterable<int> profileIds,
  required Iterable<int> scriptIds,
}) {
  final List<String> targets = [];
  void scanDirectory(
    Directory dir,
    Iterable<int> baseNames, {
    bool skipProvidersFolder = false,
  }) {
    if (!dir.existsSync()) return;
    final entities = dir.listSync(recursive: false, followLinks: false);

    for (final entity in entities) {
      if (entity is File) {
        final id = basenameWithoutExtension(entity.path);
        if (!baseNames.contains(int.tryParse(id))) {
          targets.add(entity.path);
        }
      } else if (skipProvidersFolder && entity is Directory) {
        if (basename(entity.path) == 'providers') {
          continue;
        }
      }
    }
  }

  scanDirectory(Directory(profilesDir), profileIds, skipProvidersFolder: true);
  scanDirectory(Directory(scriptsDir), scriptIds);
  return targets;
}

/// Gives a TLS node of a type that takes `client-fingerprint` [fingerprint]
/// when it sets none: vless and vmess with TLS or Reality, trojan and
/// anytls always.
void withDefaultFingerprint(Map<dynamic, dynamic> proxy, String fingerprint) {
  final own = proxy['client-fingerprint'];
  if (own is String && own.isNotEmpty) return;
  final tls = switch ('${proxy['type']}'.toLowerCase()) {
    'trojan' || 'anytls' => true,
    'vless' || 'vmess' => proxy['tls'] == true || proxy['reality-opts'] is Map,
    _ => false,
  };
  if (tls) proxy['client-fingerprint'] = fingerprint;
}
