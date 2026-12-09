// Pure rules behind the settings screens, kept apart so they are tested
// without widgets.

import 'package:flint/common/task.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:yaml/yaml.dart';

/// mihomo keeps several values of a map entry in one comma-separated
/// string; this trims them and drops the empty ones.
String normalizeMapValue(String value) =>
    value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).join(',');

/// Why a port value is refused.
enum PortError { empty, notNumber, range, conflict }

/// Checks a port the person typed. [allowZero] lets 0 mean «off»; [others]
/// are the ports already taken by the other inbounds.
PortError? validatePort(
  String value, {
  required bool allowZero,
  Iterable<int> others = const [],
}) {
  final text = value.trim();
  if (text.isEmpty) return PortError.empty;
  final port = int.tryParse(text);
  if (port == null) return PortError.notNumber;
  if (allowZero && port == 0) return null;
  if (port < 1024 || port > 49151) return PortError.range;
  if (others.contains(port)) return PortError.conflict;
  return null;
}

/// The User-Agents offered besides the app's own.
const vergeUserAgent = 'clash-verge/v2.4.2';
const cfwUserAgent = 'ClashforWindows/0.19.23';

/// Which segment the stored User-Agent belongs to.
enum UserAgentChoice { standard, verge, cfw, custom }

UserAgentChoice userAgentChoiceOf(String userAgent) => switch (userAgent) {
  '' => UserAgentChoice.standard,
  vergeUserAgent => UserAgentChoice.verge,
  cfwUserAgent => UserAgentChoice.cfw,
  _ => UserAgentChoice.custom,
};

final _userAgentPattern = RegExp(r'^[\x20-\x7E]+$');

/// A User-Agent goes into an HTTP header: printable ASCII on one line.
bool isValidUserAgent(String value) => _userAgentPattern.hasMatch(value);

/// The MTU values offered as segments; anything else is «Своё».
const mtuPresets = [1280, 1400, 1500];
const minMtu = 1280;
const maxMtu = 9000;

bool isValidMtu(int? value) =>
    value != null && value >= minMtu && value <= maxMtu;

/// The transport of a DNS server address, as a short tag.
enum DnsServerKind { doh, dot, doq, system, plain }

DnsServerKind dnsServerKindOf(String value) {
  final v = value.toLowerCase();
  if (v.startsWith('https://') || v.startsWith('http3://')) {
    return DnsServerKind.doh;
  }
  if (v.startsWith('tls://')) return DnsServerKind.dot;
  if (v.startsWith('quic://')) return DnsServerKind.doq;
  if (v.startsWith('system')) return DnsServerKind.system;
  return DnsServerKind.plain;
}

final _portToken = RegExp(r'^(\d+)(?:-(\d+))?$');

/// Parses «80, 8080-8880» into sniffer ports; null when any part is not a
/// port or a range of ports.
List<String>? parseSniffPorts(String value) {
  final parts = value
      .split(RegExp(r'[,\s]+'))
      .map((e) => e.trim().replaceAll('–', '-'))
      .where((e) => e.isNotEmpty)
      .toList();
  if (parts.isEmpty) return null;
  for (final part in parts) {
    final match = _portToken.firstMatch(part);
    if (match == null) return null;
    final from = int.parse(match.group(1)!);
    final to = int.parse(match.group(2) ?? match.group(1)!);
    if (from < 1 || to > 65535 || from > to) return null;
  }
  return parts;
}

/// «80, 8080–8880».
String sniffPortsLabel(List<String> ports) =>
    ports.map((p) => p.replaceAll('-', '–')).join(', ');

/// The protocols the sniffer screen lists, in order.
const sniffProtocols = ['HTTP', 'TLS', 'QUIC'];

/// Whether a protocol of the sniffer is switched on.
bool sniffProtocolOn(SnifferSettings settings, String protocol) =>
    settings.config.sniff.containsKey(protocol) &&
    !settings.offProtocols.contains(protocol);

/// Switches one protocol of the sniffer on or off. Off keeps its ports, so
/// switching it back on brings them back; a protocol never set gets its
/// defaults.
SnifferSettings toggleSniffProtocol(
  SnifferSettings settings,
  String protocol,
  bool on,
) {
  final sniff = settings.config.sniff;
  if (!on) {
    return settings.copyWith(
      offProtocols: {...settings.offProtocols, protocol},
    );
  }
  return settings.copyWith(
    config: sniff.containsKey(protocol)
        ? settings.config
        : settings.config.copyWith(
            sniff: {
              ...sniff,
              protocol: defaultSniff[protocol] ?? const SnifferConfig(),
            },
          ),
    offProtocols: {...settings.offProtocols}..remove(protocol),
  );
}

/// The `sniffer:` block of a profile YAML: absent, on, or written but off.
enum ProfileSniffer { none, on, off }

/// Reads [ProfileSniffer] from a profile. mihomo leaves the sniffer off
/// unless the block says `enable: true`.
ProfileSniffer profileSnifferOf(String yaml) {
  if (!profileSetsKey(yaml, 'sniffer')) return ProfileSniffer.none;
  try {
    final doc = loadYaml(yaml);
    final block = doc is YamlMap ? doc['sniffer'] : null;
    return block is YamlMap && block['enable'] == true
        ? ProfileSniffer.on
        : ProfileSniffer.off;
  } on YamlException {
    // Only the core could read it; the block is there, assume it counts.
    return ProfileSniffer.on;
  }
}

/// What runs as the sniffer of the active profile, given Flint's setting
/// and the profile's own block. Mirrors the patch in `makeRealProfileTask`.
enum SnifferSource {
  /// The profile has none; Flint's setting runs.
  flint,

  /// The profile has its own, switched on, and keeps it.
  profile,

  /// The profile has its own, switched off, and keeps it: none runs.
  profileOff,

  /// The profile has its own and Flint replaces it.
  flintOverProfile,

  /// Neither: Flint's is off and the profile has none.
  none,
}

SnifferSource snifferSourceOf({
  required bool enabled,
  required SnifferPolicy policy,
  required ProfileSniffer profile,
}) {
  if (profile == ProfileSniffer.none) {
    return enabled ? SnifferSource.flint : SnifferSource.none;
  }
  if (enabled && policy == SnifferPolicy.replace) {
    return SnifferSource.flintOverProfile;
  }
  return profile == ProfileSniffer.on
      ? SnifferSource.profile
      : SnifferSource.profileOff;
}

/// The part of geo database addresses they share, e.g.
/// `fastly.jsdelivr.net/gh/MetaCubeX/meta-rules-dat`; null when they come
/// from different places.
String? geoSourceOf(Iterable<String> urls) {
  String? common;
  for (final url in urls) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return null;
    final segments = [...uri.pathSegments];
    if (segments.isNotEmpty) segments.removeLast();
    // A tag such as `@release` belongs to the version, not the source.
    final path = segments.map((s) => s.split('@').first).join('/');
    final source = path.isEmpty ? uri.host : '${uri.host}/$path';
    if (common == null) {
      common = source;
    } else if (common != source) {
      return null;
    }
  }
  return common;
}

/// Counts taps on the version in «О программе»; seven in a row, each within
/// [window] of the last, turn on developer mode.
class TapStreak {
  static const needed = 7;
  final Duration window;
  int _count = 0;
  DateTime? _last;

  TapStreak({this.window = const Duration(seconds: 1)});

  /// Records a tap at [now]; true on the tap that completes the streak.
  bool tap(DateTime now) {
    final last = _last;
    _count = last != null && now.difference(last) <= window ? _count + 1 : 1;
    _last = now;
    if (_count < needed) return false;
    _count = 0;
    _last = null;
    return true;
  }
}

/// Whether [auth] is only the login Flint makes for itself.
bool isFlintAuthentication(List<String> auth, String flintUser) =>
    auth.isNotEmpty && auth.every((e) => e.startsWith('$flintUser:'));

/// Whether [content] fits a rule of [action], by the same check the rule
/// editor uses (`normalizeRuleValue`): an `IP-CIDR` with a /33 prefix or a
/// domain with spaces is refused before it reaches the core. Rules without
/// such content (MATCH, logic and rule sets) are not judged here.
bool ruleContentValid(RuleAction action, String content) {
  switch (action) {
    case RuleAction.MATCH ||
        RuleAction.AND ||
        RuleAction.OR ||
        RuleAction.NOT ||
        RuleAction.SUB_RULE ||
        RuleAction.RULE_SET:
      return true;
    default:
      return normalizeRuleValue(action, content) != null;
  }
}

/// [ruleContentValid] for a whole stored rule line.
bool ruleValueValid(String value) {
  final parsed = ParsedRule.parseString(value);
  return ruleContentValid(parsed.ruleAction, parsed.content ?? '');
}

const _dnsSchemes = {'udp', 'tcp', 'tls', 'https', 'http3', 'quic', 'dhcp'};

/// Whether [value] is a DNS server mihomo can use: `system`, an address
/// with an optional port, or one of its schemes with a host.
bool dnsServerValid(String value) {
  final v = value.trim();
  if (v == 'system' || v == 'system://') return true;
  if (v.contains(RegExp(r'\s'))) return false;
  final uri = Uri.tryParse(v.contains('://') ? v : 'udp://$v');
  if (uri == null || uri.host.isEmpty) return false;
  return _dnsSchemes.contains(uri.scheme);
}

/// A bootstrap server resolves the others, so its host must be a bare IP;
/// plain, TLS, HTTPS or QUIC to that IP are all fine (`https://1.1.1.1/…`).
bool dnsBootstrapValid(String value) {
  final v = value.trim();
  final uri = Uri.tryParse(v.contains('://') ? v : 'udp://$v');
  if (uri == null || !_dnsSchemes.contains(uri.scheme)) return false;
  if (uri.scheme == 'dhcp') return false;
  final host = uri.host;
  return _ipv4.hasMatch(host) || (host.contains(':') && !host.contains('.'));
}

final _ipv4 = RegExp(
  r'^((25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(25[0-5]|2[0-4]\d|1?\d?\d)$',
);

/// `host:port` for the DNS server Flint listens on.
bool listenAddressValid(String value) {
  final uri = Uri.tryParse('udp://${value.trim()}');
  return uri != null && uri.host.isNotEmpty && uri.hasPort && uri.port > 0;
}

/// The names of the profiles with no proxy group, read from their files
/// ([readYaml]: null for none): there an Override rule «Через VPN» has no
/// group to go to, and the config builder leaves it out.
Future<List<String>> profilesWithoutGroups(
  Iterable<({String name, int id})> profiles,
  Future<String?> Function(int id) readYaml,
) async => [
  for (final p in profiles)
    if (await readYaml(p.id) case final yaml?)
      if (ProfileRulesDocument(yaml).proxyGroups.isEmpty) p.name,
];
