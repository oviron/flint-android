import 'dart:io';

import 'package:flint/enum/enum.dart';

// What the single «new rule» value field understood from free text: the rule
// type it detected, the value normalized for that type, and the types the user
// may switch the chip to (the detected one first). An input nothing fits has
// no type and no alternatives.
final class RuleInputGuess {
  final RuleAction? type;
  final String value;
  final List<RuleAction> alternatives;

  const RuleInputGuess._(this.type, this.value, this.alternatives);

  static const invalid = RuleInputGuess._(null, '', []);

  bool get isValid => type != null;
}

// Classifies what a person typed or pasted into a rule type. Pure: the only
// outside fact is [installedPackages], which turns a package-shaped name into
// an app instead of a domain.
RuleInputGuess classifyRuleInput(
  String input, {
  Set<String> installedPackages = const {},
}) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) {
    return RuleInputGuess.invalid;
  }

  final prefixed = _prefixedType(text);
  if (prefixed != null) {
    return _guess(text, prefixed, [prefixed]);
  }

  final url = _urlHost(text);
  if (url != null) return classifyRuleInput(url);

  if (text.contains(',') || _portShape.hasMatch(text)) {
    return _guess(text, RuleAction.DST_PORT, const [
      RuleAction.DST_PORT,
      RuleAction.SRC_PORT,
    ]);
  }
  if (_asn.hasMatch(text)) {
    return _guess(text, RuleAction.IP_ASN, const [RuleAction.IP_ASN]);
  }
  if (_ipv4Shape.hasMatch(text)) {
    return _guess(text, RuleAction.IP_CIDR, const [
      RuleAction.IP_CIDR,
      RuleAction.SRC_IP_CIDR,
    ]);
  }
  if (text.contains(':')) {
    return _guess(text, RuleAction.IP_CIDR6, const [
      RuleAction.IP_CIDR6,
      RuleAction.SRC_IP_CIDR,
    ]);
  }
  if (installedPackages.contains(text)) {
    return _guess(text, RuleAction.PROCESS_NAME, const [
      RuleAction.PROCESS_NAME,
      ..._domainTypes,
    ]);
  }
  if (_wildcardShape.hasMatch(text) && text.contains(RegExp(r'[*?]'))) {
    return _guess(text, RuleAction.DOMAIN_WILDCARD, const [
      RuleAction.DOMAIN_WILDCARD,
      RuleAction.DOMAIN_SUFFIX,
    ]);
  }
  if (text.contains(_regexChars) && !_suffixMark.hasMatch(text)) {
    return _guess(text, RuleAction.DOMAIN_REGEX, const [
      RuleAction.DOMAIN_REGEX,
    ]);
  }
  if (_networkName.hasMatch(text)) {
    return _guess(text, RuleAction.NETWORK, const [
      RuleAction.NETWORK,
      RuleAction.DOMAIN_KEYWORD,
    ]);
  }
  if (!text.contains('.')) {
    final word = text.toLowerCase();
    if (word.startsWith('category-') || word.contains('@')) {
      return _guess(text, RuleAction.GEOSITE, const [
        RuleAction.GEOSITE,
        RuleAction.DOMAIN_KEYWORD,
      ]);
    }
    if (_countryCode.hasMatch(text)) {
      return _guess(text, RuleAction.GEOIP, const [
        RuleAction.GEOIP,
        RuleAction.DOMAIN_KEYWORD,
      ]);
    }
    return _guess(text, RuleAction.DOMAIN_KEYWORD, const [
      RuleAction.DOMAIN_KEYWORD,
      RuleAction.GEOSITE,
      RuleAction.PROCESS_NAME,
    ]);
  }
  if (_domain(text) == null && _packageShape.hasMatch(text)) {
    return _guess(text, RuleAction.PROCESS_NAME, const [
      RuleAction.PROCESS_NAME,
    ]);
  }
  return _guess(text, RuleAction.DOMAIN_SUFFIX, const [
    ..._domainTypes,
    RuleAction.PROCESS_NAME,
  ]);
}

// The value [input] takes as a rule of [type], or null when it does not fit:
// a bare IP gains /32 or /128, domains are lower-cased, a port list uses the
// core's `/` separator, a country code is upper-cased. Used again when the user
// switches the type chip, so the field keeps what they typed.
String? normalizeRuleValue(RuleAction type, String input) {
  // A pasted link stands for its host, whatever type it is switched to.
  final text = _urlHost(input.trim()) ?? input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final unprefixed = _stripPrefix(type, text);
  if (unprefixed.isEmpty) return null;
  return switch (type) {
    RuleAction.DOMAIN => _domain(_stripSuffixMark(unprefixed)),
    RuleAction.DOMAIN_SUFFIX => _domainSuffix(_stripSuffixMark(unprefixed)),
    RuleAction.DOMAIN_KEYWORD => _keyword(unprefixed),
    RuleAction.DOMAIN_WILDCARD => _wildcard(unprefixed),
    RuleAction.DOMAIN_REGEX => _regex(unprefixed),
    RuleAction.GEOSITE => _geosite(unprefixed),
    RuleAction.GEOIP || RuleAction.SRC_GEOIP => _geoip(unprefixed),
    RuleAction.IP_CIDR => _cidr(unprefixed, v6: false),
    RuleAction.IP_CIDR6 => _cidr(unprefixed, v6: true),
    RuleAction.SRC_IP_CIDR =>
      _cidr(unprefixed, v6: false) ?? _cidr(unprefixed, v6: true),
    RuleAction.IP_ASN || RuleAction.SRC_IP_ASN => _asnNumber(unprefixed),
    RuleAction.DST_PORT ||
    RuleAction.SRC_PORT ||
    RuleAction.IN_PORT => _ports(unprefixed),
    RuleAction.IP_SUFFIX || RuleAction.SRC_IP_SUFFIX =>
      _cidr(unprefixed, v6: false) ?? _cidr(unprefixed, v6: true),
    RuleAction.NETWORK =>
      _networkName.hasMatch(unprefixed) ? unprefixed.toUpperCase() : null,
    RuleAction.UID => int.tryParse(unprefixed)?.toString(),
    RuleAction.PROCESS_NAME => _processName(unprefixed),
    RuleAction.PROCESS_NAME_REGEX ||
    RuleAction.PROCESS_PATH_REGEX => _regex(unprefixed),
    RuleAction.MATCH ||
    RuleAction.AND ||
    RuleAction.OR ||
    RuleAction.NOT ||
    RuleAction.SUB_RULE => null,
    _ => unprefixed.contains(',') ? null : unprefixed,
  };
}

// A suffix may be a single label (`local` matches printer.local), as the
// core accepts; anything longer must be a domain.
String? _domainSuffix(String text) {
  final domain = _domain(text);
  if (domain != null) return domain;
  final label = text.replaceFirst(RegExp(r'^\.'), '').toLowerCase();
  return _label.hasMatch(label) ? label : null;
}

const _domainTypes = [
  RuleAction.DOMAIN_SUFFIX,
  RuleAction.DOMAIN,
  RuleAction.DOMAIN_KEYWORD,
  RuleAction.DOMAIN_REGEX,
];

// v2ray/geosite style prefixes a pasted list line may carry.
const _prefixes = {
  'geosite:': RuleAction.GEOSITE,
  'geoip:': RuleAction.GEOIP,
  'full:': RuleAction.DOMAIN,
  'domain:': RuleAction.DOMAIN_SUFFIX,
  'keyword:': RuleAction.DOMAIN_KEYWORD,
  'regexp:': RuleAction.DOMAIN_REGEX,
};

final _portShape = RegExp(r'^[0-9][0-9/-]*$');
final _asn = RegExp(r'^AS[0-9]+$', caseSensitive: false);
final _ipv4Shape = RegExp(r'^[0-9.]+(/[0-9]*)?$');
final _ipv4 = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$');
final _wildcardShape = RegExp(r'^[a-zA-Z0-9.*?-]+$');
final _regexChars = RegExp(r'[\^$\\()\[\]{}|+]');
final _suffixMark = RegExp(r'^\+\.[^\^$\\()\[\]{}|+]+$');
final _networkName = RegExp(r'^(tcp|udp)$', caseSensitive: false);
final _countryCode = RegExp(r'^[a-zA-Z]{2}$');
final _label = RegExp(r'^[a-z0-9]([a-z0-9-]*[a-z0-9])?$');
final _unicodeLabel = RegExp(
  r'^[\p{L}\p{N}\p{M}]([\p{L}\p{N}\p{M}-]*[\p{L}\p{N}\p{M}])?$',
  unicode: true,
);
final _packageShape = RegExp(r'^[A-Za-z][\w]*(\.[A-Za-z][\w]*)+$');
final _geoTag = RegExp(r'^[a-z0-9][a-z0-9_.!@-]*$');

RuleInputGuess _guess(String text, RuleAction type, List<RuleAction> types) {
  final value = normalizeRuleValue(type, text);
  if (value == null) return RuleInputGuess.invalid;
  return RuleInputGuess._(type, value, [
    for (final t in types)
      if (t == type || normalizeRuleValue(t, text) != null) t,
  ]);
}

RuleAction? _prefixedType(String text) {
  final lower = text.toLowerCase();
  for (final MapEntry(:key, :value) in _prefixes.entries) {
    if (lower.startsWith(key)) return value;
  }
  return null;
}

// Removes the prefix that belongs to [type]; another type's prefix stays, so
// `geosite:x` never silently becomes a keyword `x`.
String _stripPrefix(RuleAction type, String text) {
  final lower = text.toLowerCase();
  for (final MapEntry(:key, :value) in _prefixes.entries) {
    if (value == type && lower.startsWith(key)) {
      return text.substring(key.length);
    }
  }
  return text;
}

// The host of a pasted URL, read by hand: [Uri] percent-encodes a non-ASCII
// host, which would hide an international domain.
String? _urlHost(String text) {
  final scheme = text.indexOf('://');
  if (scheme <= 0) return null;
  var rest = text.substring(scheme + 3);
  final end = rest.indexOf(RegExp('[/?#]'));
  if (end != -1) rest = rest.substring(0, end);
  rest = rest.substring(rest.lastIndexOf('@') + 1);
  if (rest.startsWith('[')) {
    final close = rest.indexOf(']');
    return close <= 1 ? null : rest.substring(1, close);
  }
  final colon = rest.indexOf(':');
  final host = colon == -1 ? rest : rest.substring(0, colon);
  return host.isEmpty ? null : host;
}

String _stripSuffixMark(String text) {
  for (final mark in const ['+.', '*.', '.']) {
    if (text.startsWith(mark)) return text.substring(mark.length);
  }
  return text;
}

String? _domain(String text) {
  var host = text.toLowerCase();
  if (host.endsWith('.')) host = host.substring(0, host.length - 1);
  final labels = host.split('.');
  if (labels.length < 2 || host.length > 253) return null;
  final ascii = <String>[];
  for (final l in labels) {
    final a = _asciiLabel(l);
    if (a == null || a.length > 63 || !_label.hasMatch(a)) return null;
    ascii.add(a);
  }
  // An all-numeric last label is a broken IP, not a top-level domain.
  if (RegExp(r'^[0-9]+$').hasMatch(ascii.last)) return null;
  final out = ascii.join('.');
  return out.length > 253 ? null : out;
}

// The core compares rules with the host as sent (ASCII) and only lower-cases
// the rule, so an international label is written as punycode (`xn--`).
String? _asciiLabel(String label) {
  if (_isAscii(label)) return label;
  if (!_unicodeLabel.hasMatch(label)) return null;
  return 'xn--${_punycode(label)}';
}

bool _isAscii(String text) => text.runes.every((c) => c < 0x80);

// RFC 3492 punycode encoding of one label.
String _punycode(String label) {
  const base = 36, tMin = 1, tMax = 26;
  final cps = label.runes.toList();
  final out = StringBuffer();
  for (final c in cps) {
    if (c < 0x80) out.writeCharCode(c);
  }
  final basic = out.length;
  var handled = basic;
  if (basic > 0) out.write('-');
  String digit(int d) => String.fromCharCode(d < 26 ? 0x61 + d : 0x30 + d - 26);
  var n = 0x80, delta = 0, bias = 72;
  while (handled < cps.length) {
    final m = cps.where((c) => c >= n).reduce((a, b) => a < b ? a : b);
    delta += (m - n) * (handled + 1);
    n = m;
    for (final c in cps) {
      if (c < n) delta++;
      if (c != n) continue;
      var q = delta;
      for (var k = base; ; k += base) {
        final t = k <= bias ? tMin : (k >= bias + tMax ? tMax : k - bias);
        if (q < t) break;
        out.write(digit(t + (q - t) % (base - t)));
        q = (q - t) ~/ (base - t);
      }
      out.write(digit(q));
      bias = _adaptBias(delta, handled + 1, first: handled == basic);
      delta = 0;
      handled++;
    }
    delta++;
    n++;
  }
  return out.toString();
}

int _adaptBias(int delta, int points, {required bool first}) {
  const base = 36, tMin = 1, tMax = 26, skew = 38, damp = 700;
  var d = first ? delta ~/ damp : delta ~/ 2;
  d += d ~/ points;
  var k = 0;
  while (d > ((base - tMin) * tMax) ~/ 2) {
    d ~/= base - tMin;
    k += base;
  }
  return k + (base - tMin + 1) * d ~/ (d + skew);
}

// Keyword, wildcard and regex match the ASCII host as it is, so non-ASCII
// text in them could never match.
String? _keyword(String text) {
  if (!_isAscii(text) || text.contains(',') || text.contains(_regexChars)) {
    return null;
  }
  return text.toLowerCase();
}

String? _wildcard(String text) {
  if (!_wildcardShape.hasMatch(text)) return null;
  return text.toLowerCase();
}

// The core keeps commas in a regex (`a{1,3}`): only the last field of the
// rule is its target.
String? _regex(String text) {
  if (!_isAscii(text)) return null;
  try {
    RegExp(text);
  } on FormatException {
    return null;
  }
  return text;
}

String? _geosite(String text) {
  final tag = text.toLowerCase();
  return _geoTag.hasMatch(tag) ? tag : null;
}

// Two letters are an ISO country (upper case, as the country list stores
// them); a longer tag such as `private` or `telegram` stays lower case.
String? _geoip(String text) {
  if (_countryCode.hasMatch(text)) return text.toUpperCase();
  final tag = text.toLowerCase();
  return tag.length > 2 && RegExp(r'^[a-z0-9_-]+$').hasMatch(tag) ? tag : null;
}

String? _cidr(String text, {required bool v6}) {
  var body = text;
  if (body.startsWith('[')) {
    final close = body.indexOf(']');
    if (close == -1) return null;
    body = body.substring(1, close) + body.substring(close + 1);
  }
  final slash = body.indexOf('/');
  final addr = slash == -1 ? body : body.substring(0, slash);
  final max = v6 ? 128 : 32;
  final prefix = slash == -1 ? max : int.tryParse(body.substring(slash + 1));
  if (prefix == null || prefix < 0 || prefix > max) return null;
  if (v6) {
    if (!addr.contains(':')) return null;
    final ip = InternetAddress.tryParse(addr);
    if (ip == null || ip.type != InternetAddressType.IPv6) return null;
    return '${addr.toLowerCase()}/$prefix';
  }
  final m = _ipv4.firstMatch(addr);
  if (m == null) return null;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return null;
  }
  return '$addr/$prefix';
}

String? _asnNumber(String text) {
  final digits = text.toUpperCase().startsWith('AS') ? text.substring(2) : text;
  final n = int.tryParse(digits);
  return n == null || n <= 0 || digits != '$n' ? null : digits;
}

// One port, a range `a-b`, or several joined by `/` (the core's form) or `,`.
String? _ports(String text) {
  final parts = text.split(RegExp('[/,]'));
  for (final p in parts) {
    final bounds = p.split('-');
    if (bounds.length > 2) return null;
    final nums = [for (final b in bounds) int.tryParse(b)];
    if (nums.any((n) => n == null || n < 1 || n > 65535)) return null;
    if (nums.length == 2 && nums[0]! > nums[1]!) return null;
  }
  return parts.join('/');
}

// An Android package or process name such as `com.app:remote`; case kept.
String? _processName(String text) =>
    RegExp(r'^[A-Za-z0-9_][A-Za-z0-9_.:-]*$').hasMatch(text) ? text : null;
