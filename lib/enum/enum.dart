// ignore_for_file: constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

enum GroupType {
  Selector,
  URLTest,
  Fallback,
  LoadBalance,
  Relay;

  static GroupType parseProfileType(String type) {
    return switch (type) {
      'url-test' => URLTest,
      'select' => Selector,
      'fallback' => Fallback,
      'load-balance' => LoadBalance,
      'relay' => Relay,
      String() => throw UnimplementedError(),
    };
  }
}

enum GroupName { GLOBAL, Proxy, Auto, Fallback }

extension GroupTypeExtension on GroupType {
  static final List<String> valueList = GroupType.values
      .map((e) => e.name)
      .toList(growable: false);

  bool get isComputedSelected {
    return [GroupType.URLTest, GroupType.Fallback].contains(this);
  }

  String get value => GroupTypeExtension.valueList[index];
}

enum UsedProxy { GLOBAL, DIRECT, REJECT }

extension UsedProxyExtension on UsedProxy {
  static List<String> get valueList =>
      UsedProxy.values.map((e) => e.name).toList();

  String get value => UsedProxyExtension.valueList[index];
}

enum Mode { rule, global, direct }

enum LogLevel { debug, info, warning, error, silent }

extension LogLevelExt on LogLevel {
  /// This sink level held to no more than [core] lets through: the quieter
  /// of the two, so «Ошибки» above keeps a sink set to «Обычный» quiet.
  LogLevel cappedBy(LogLevel core) =>
      LogLevel.values[index > core.index ? index : core.index];

  bool allows(LogLevel level) =>
      this != LogLevel.silent &&
      level != LogLevel.silent &&
      level.index >= index;
}

enum TrafficUnit { B, KB, MB, GB, TB }

enum ProxiesSortType { none, delay, name }

enum ConnectionsSortType { none, traffic, speed }

enum TunStack { gvisor, system, mixed, mips }

enum AccessControlMode { acceptSelected, rejectSelected }

// How often geo databases (GeoSite/GeoIP/…) auto-refresh in the background.
enum GeoUpdateInterval { off, daily, every3Days, weekly }

extension GeoUpdateIntervalExt on GeoUpdateInterval {
  // The refresh period, or null when auto-update is off.
  Duration? get duration => switch (this) {
    GeoUpdateInterval.off => null,
    GeoUpdateInterval.daily => const Duration(days: 1),
    GeoUpdateInterval.every3Days => const Duration(days: 3),
    GeoUpdateInterval.weekly => const Duration(days: 7),
  };
}

// Baseline applied by the network-rules engine when no rule matches the
// current network: turn the VPN on, off, or leave whatever the user/last
// state had it at.
enum DefaultNetworkAction { turnOn, turnOff, leaveAsIs }

enum AccessSortType { none, name, time }

enum ProfileType { file, url }

/// How the answer of an IP check came, with the VPN on.
enum CheckRoute {
  /// Not known: no answer, or none through a tunnel.
  none,

  /// The app's own request passed the core, which sent it to a proxy: its
  /// exit is the core's.
  viaCore,

  /// The app's own request passed the core, which sent it out directly, by a
  /// rule or a group on DIRECT: the tunnel works, the check's site is not
  /// reached through the VPN.
  direct,

  /// The app's own request was not listed by the core, and its socket's
  /// local address is not the tunnel's: it went around the VPN.
  around,

  /// The app's own request was answered, by the tunnel as far as its socket
  /// tells, but its route is not known: the core's list could not be read,
  /// or no longer held it, or its node could not be told apart from another
  /// of the same name.
  unconfirmed,

  /// The core reaches the internet, the app's own request through the
  /// tunnel does not.
  tunnelBroken;

  /// The app's own request was answered by the tunnel with no sign that it
  /// went around it: the tunnel carries traffic, whichever way the core sent
  /// it on.
  bool get works => this == viaCore || this == direct || this == unconfirmed;
}

enum ResultType {
  @JsonValue(0)
  success,
  @JsonValue(-1)
  error,
}

enum CoreEventType { log, crash, connections, groupDelay }

enum InvokeMessageType { protect, process }

enum FindProcessMode { always, strict, off }

enum RestoreOption { all, onlyProfiles }

enum DnsMode {
  normal,
  @JsonValue('fake-ip')
  fakeIp,
  @JsonValue('redir-host')
  redirHost,
  hosts,
}

// Which DNS block the core actually ends up with, as decided by
// _makeRealProfileTask. Drives the subtitle under the override switch.
enum DnsSource { appOverride, appFallback, profile }

enum RouteMode { bypassPrivate, config }

enum ActionMethod {
  message,
  initClash,
  getIsInit,
  shutdown,
  validateConfig,
  validateFilter,
  updateConfig,
  getConfig,
  resetTraffic,
  resetConnections,
  updateGeoDatabases,
  sideLoadExternalProvider,
  startLog,
  stopLog,
  startListener,
  stopListener,
  getCountryCode,
  crash,
  setupConfig,
  deleteFile,
  getProxies,
  changeProxy,
  testDelay,
  testGroups,
  probeCurrentProxyIp,
  queryExternalProviders,
  getExternalProvider,
  updateExternalProvider,
  getTraffic,
  getTotalTraffic,
  getMemory,
  getConnections,
  subscribeConnections,
  unsubscribeConnections,
  closeConnection,
  closeAllConnections,
  getDnsQueries,
  clearDnsQueries,
  queryProxyGroupOrder,
  setLogcatLevel,
  setFileLevel,
  setFileEnabled,
  setLogFilePath,
  forwardHostLog,
}

enum FunctionTag {
  updateConfig,
  setupConfig,
  updateStatus,
  updateGroups,
  addCheckIpNum,
  applyProfile,
  savePreferences,
  changeProxy,
  checkIp,
  handleWill,
  updateDelay,
  autoLaunch,
  renderPause,
  updatePageIndex,
  pageChange,
  loadedProvider,
  saveSharedFile,
}

enum GeodataLoader { standard, memconservative }

enum IpType { residential, mobile, business, hosting }

enum IpQualityLevel { good, normal, risky }

// ip-api.com is dropped: its free plan is HTTP-only, and Android's network
// security config denies cleartext outside localhost.
enum IpQualitySource {
  identMe('ident.me'),
  ipQuery('api.ipquery.io'),
  ipLocate('iplocate.io'),
  proxyCheck('proxycheck.io'),
  ipApiIs('api.ipapi.is');

  const IpQualitySource(this.label);

  final String label;
}

enum IpQualitySourceStatus { noType, timeout, rateLimited, failed, ipMismatch }

enum PageLabel { dashboard, proxies, tools }

enum RuleAction {
  DOMAIN('DOMAIN'),
  DOMAIN_SUFFIX('DOMAIN-SUFFIX'),
  DOMAIN_KEYWORD('DOMAIN-KEYWORD'),
  DOMAIN_REGEX('DOMAIN-REGEX'),
  DOMAIN_WILDCARD('DOMAIN-WILDCARD'),
  GEOSITE('GEOSITE'),
  IP_CIDR('IP-CIDR'),
  IP_CIDR6('IP-CIDR6'),
  IP_SUFFIX('IP-SUFFIX'),
  IP_ASN('IP-ASN'),
  GEOIP('GEOIP'),
  SRC_GEOIP('SRC-GEOIP'),
  SRC_IP_ASN('SRC-IP-ASN'),
  SRC_IP_CIDR('SRC-IP-CIDR'),
  SRC_IP_SUFFIX('SRC-IP-SUFFIX'),
  DST_PORT('DST-PORT'),
  SRC_PORT('SRC-PORT'),
  IN_PORT('IN-PORT'),
  IN_TYPE('IN-TYPE'),
  IN_USER('IN-USER'),
  IN_NAME('IN-NAME'),
  PROCESS_PATH('PROCESS-PATH'),
  PROCESS_PATH_REGEX('PROCESS-PATH-REGEX'),
  PROCESS_NAME('PROCESS-NAME'),
  PROCESS_NAME_REGEX('PROCESS-NAME-REGEX'),
  PROCESS_NAME_WILDCARD('PROCESS-NAME-WILDCARD'),
  PROCESS_PATH_WILDCARD('PROCESS-PATH-WILDCARD'),
  UID('UID'),
  NETWORK('NETWORK'),
  DSCP('DSCP'),
  RULE_SET('RULE-SET'),
  AND('AND'),
  OR('OR'),
  NOT('NOT'),
  SUB_RULE('SUB-RULE'),
  MATCH('MATCH');

  final String value;

  const RuleAction(this.value);

  static List<RuleAction> get addedRuleActions {
    return RuleAction.values
        .where(
          (item) => ![
            RuleAction.MATCH,
            RuleAction.RULE_SET,
            RuleAction.SUB_RULE,
          ].contains(item),
        )
        .toList();
  }
}

extension RuleActionExt on RuleAction {
  bool get hasParams => [
    RuleAction.GEOIP,
    RuleAction.IP_ASN,
    RuleAction.SRC_IP_ASN,
    RuleAction.IP_CIDR,
    RuleAction.IP_CIDR6,
    RuleAction.IP_SUFFIX,
    RuleAction.RULE_SET,
  ].contains(this);
}

enum OverwriteType { standard, script }

enum RestoreStrategy { compatible, override }

enum Language { yaml, javaScript, json }

enum LoadingTag { profiles, backup_restore, access, proxies }

enum CoreStatus { connecting, connected, disconnected }

enum RuleScene { added, disabled, custom }
