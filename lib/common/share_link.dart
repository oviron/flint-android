import 'dart:convert';

import 'package:flint/common/yaml.dart';
import 'package:flint/l10n/l10n.dart';

/// uTLS fingerprints whose ClientHello carries the X25519MLKEM768 key share,
/// which REALITY keeps only when `support-x25519mlkem768: true` is set.
const Set<String> mlkemCapableFingerprints = {'firefox', 'chrome155'};

/// Returns true if [fingerprint] sends an X25519MLKEM768 key share.
bool carriesMlkemFingerprint(String? fingerprint) =>
    fingerprint != null && mlkemCapableFingerprints.contains(fingerprint);

const Set<String> _legacySsStreamCiphers = {
  'none',
  'table',
  'rc4',
  'rc4-md5',
  'bf-cfb',
  'des-cfb',
  'cast5-cfb',
  'idea-cfb',
  'rc2-cfb',
  'seed-cfb',
  'salsa20',
  'chacha20',
  'xsalsa20',
  'camellia-128-cfb',
  'camellia-192-cfb',
  'camellia-256-cfb',
  'aes-128-cfb',
  'aes-192-cfb',
  'aes-256-cfb',
  'aes-128-ctr',
  'aes-192-ctr',
  'aes-256-ctr',
};

/// Returns a non-blocking warning message if [type] + [cipher] uses a weak or
/// legacy cipher (`aes-128-*`, legacy Shadowsocks stream ciphers, or VMess
/// `auto`), or `null` otherwise.
String? weakCipherWarning(String type, String cipher, {String? name}) {
  final c = cipher.trim().toLowerCase();
  final t = type.trim().toLowerCase();
  if (c.isEmpty) return null;
  final label = (name != null && name.isNotEmpty) ? ' ($name)' : '';
  if (t == 'vmess' && (c == 'auto' || c.startsWith('aes-128-'))) {
    return 'VMess cipher "$cipher" on proxy$label may use aes-128-gcm; prefer chacha20-poly1305.';
  }
  if (c.startsWith('aes-128-')) {
    return 'Weak cipher "$cipher" on $t proxy$label: prefer AES-256-GCM or ChaCha20-Poly1305.';
  }
  if (t == 'ss' && _legacySsStreamCiphers.contains(c)) {
    return 'Legacy Shadowsocks stream cipher "$cipher" on proxy$label: prefer AEAD (aes-256-gcm, chacha20-ietf-poly1305) or 2022-blake3.';
  }
  return null;
}

/// Returns a non-blocking warning if a WireGuard [proxy] omits
/// `pre-shared-key` (either top-level or on any entry in `peers`), or `null`.
String? wireguardPskWarning(Map<dynamic, dynamic> proxy) {
  final type = '${proxy['type'] ?? ''}'.trim().toLowerCase();
  if (type != 'wireguard') return null;

  bool hasNonEmptyPsk(Map<dynamic, dynamic> m) {
    final psk = m['pre-shared-key'];
    return psk is String && psk.trim().isNotEmpty;
  }

  final peers = proxy['peers'];
  var missingPsk = false;
  if (peers is List && peers.isNotEmpty) {
    // When `peers` is non-empty, mihomo uses each peer's `pre-shared-key`
    // and ignores the top-level field.
    for (final peer in peers) {
      if (peer is Map && !hasNonEmptyPsk(peer)) {
        missingPsk = true;
        break;
      }
    }
  } else {
    missingPsk = !hasNonEmptyPsk(proxy);
  }

  if (!missingPsk) return null;
  final name = '${proxy['name'] ?? ''}'.trim();
  final label = name.isNotEmpty ? ' ($name)' : '';
  return 'WireGuard proxy$label omits pre-shared-key; consider configuring a 256-bit pre-shared-key for post-quantum symmetric defense.';
}

/// Collects non-blocking weak-cipher and WireGuard PSK warnings for a list of
/// parsed proxies.
List<String> collectWeakCipherWarnings(
  Iterable<Map<dynamic, dynamic>> proxies,
) {
  final warnings = <String>[];
  for (final p in proxies) {
    final type = '${p['type'] ?? ''}';
    final cipher = '${p['cipher'] ?? ''}';
    final name = '${p['name'] ?? ''}';
    final warning = weakCipherWarning(type, cipher, name: name);
    if (warning != null) warnings.add(warning);
    final wgWarning = wireguardPskWarning(p);
    if (wgWarning != null) warnings.add(wgWarning);
  }
  return warnings;
}

// Recognized single-proxy schemes; only vless/vmess/ss/trojan/hysteria2 parse,
// the rest return null so the artifact still classifies as a share link.
const shareLinkSchemes = [
  'vless',
  'vmess',
  'ss',
  'ssr',
  'trojan',
  'hysteria2',
  'hy2',
  'tuic',
  'anytls',
];

// base64 (standard or url-safe, padding optional) -> UTF-8, null if invalid.
String? decodeBase64Text(String input) {
  var s = input
      .replaceAll('-', '+')
      .replaceAll('_', '/')
      .replaceAll(RegExp(r'\s'), '');
  if (s.isEmpty) return null;
  final pad = s.length % 4;
  if (pad > 0) s += '=' * (4 - pad);
  try {
    return utf8.decode(base64.decode(s));
  } catch (_) {
    return null;
  }
}

/// One problem of a refused share link: the parameter and what is wrong.
class ShareLinkProblem {
  final String param;
  final String message;

  const ShareLinkProblem(this.param, this.message);

  @override
  String toString() => '$param: $message';
}

/// A link that would connect otherwise than its author meant: it holds a
/// setting the app cannot carry over as written, so it is not imported.
class ShareLinkRefusal implements Exception {
  final List<ShareLinkProblem> problems;

  /// The server's name from the link, when it has one.
  final String name;

  const ShareLinkRefusal(this.problems, {this.name = ''});

  String get reason => problems.join('; ');

  /// The reason with the server's name in front, for a list of links.
  String describe() => name.isEmpty ? reason : '$name: $reason';

  @override
  String toString() => reason;
}

/// What a share link gives: a proxy, a refusal with its reason, or neither
/// for a link of a kind or shape the app does not read.
typedef ShareLinkResult = ({
  Map<String, dynamic>? proxy,
  ShareLinkRefusal? refusal,
});

/// One share link -> a clash/mihomo proxy map, or the reason it is refused.
ShareLinkResult readShareLink(String raw) {
  final text = raw.trim();
  final schemeIdx = text.indexOf('://');
  if (schemeIdx <= 0) return (proxy: null, refusal: null);
  final scheme = text.substring(0, schemeIdx).toLowerCase();
  try {
    final proxy = switch (scheme) {
      'vless' => _parseVless(text),
      'vmess' => _parseVmess(text),
      'ss' => _parseSs(text),
      'trojan' => _parseTrojan(text),
      'hysteria2' || 'hy2' => _parseHysteria2(text),
      _ => null,
    };
    return (proxy: proxy, refusal: null);
  } on ShareLinkRefusal catch (e) {
    final uri = Uri.tryParse(text);
    final name = uri == null ? '' : _nameFromFragment(uri).trim();
    return (proxy: null, refusal: ShareLinkRefusal(e.problems, name: name));
  } catch (_) {
    return (proxy: null, refusal: null);
  }
}

// One share link -> a clash/mihomo proxy map, or null if unsupported,
// malformed or refused.
Map<String, dynamic>? parseShareLink(String raw) => readShareLink(raw).proxy;

/// What to tell about refused links ([refused] as `Normalized.refused`
/// holds them): the reason alone when [nothingImported] and there was one
/// link, otherwise the first few of them; null when none was refused.
String? refusalMessage(
  List<String> refused,
  AppLocalizations l10n, {
  required bool nothingImported,
}) {
  if (refused.isEmpty) return null;
  if (nothingImported && refused.length == 1) {
    return l10n.linkRefused(refused.first);
  }
  const shown = 3;
  final lines = refused.take(shown).toList();
  if (refused.length > shown) {
    lines.add(l10n.refusedMore(refused.length - shown));
  }
  return l10n.serversRefused(lines.join('\n'));
}

// v2ray subscription (base64 blob or newline list) -> proxy maps; `skipped`
// counts recognized-but-unparseable links (hy2/tuic) so the loss is not
// silent, and `refused` says why each refused one of them was refused.
({List<Map<String, dynamic>> proxies, int skipped, List<String> refused})
parseSubscriptionContent(String body) {
  final decoded = decodeBase64Text(body.trim());
  final text = (decoded != null && decoded.contains('://')) ? decoded : body;
  final out = <Map<String, dynamic>>[];
  final refused = <String>[];
  var skipped = 0;
  for (final line in text.split(RegExp(r'[\r\n]+'))) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final (:proxy, :refusal) = readShareLink(trimmed);
    if (proxy != null) {
      out.add(proxy);
    } else if (_isRecognizedScheme(trimmed)) {
      skipped++;
      if (refusal != null) refused.add(refusal.describe());
    }
  }
  return (proxies: out, skipped: skipped, refused: refused);
}

bool _isRecognizedScheme(String link) {
  final idx = link.indexOf('://');
  return idx > 0 &&
      shareLinkSchemes.contains(link.substring(0, idx).toLowerCase());
}

String _nameFromFragment(Uri uri) {
  if (uri.fragment.isEmpty) return '';
  try {
    return Uri.decodeComponent(uri.fragment);
  } catch (_) {
    return uri.fragment;
  }
}

String _network(String? type) {
  switch (type) {
    case 'ws':
    case 'grpc':
    case 'h2':
    case 'http':
    case 'xhttp':
    case 'httpupgrade':
      return type!;
    case 'splithttp': // legacy xray name for xhttp
      return 'xhttp';
    default:
      return 'tcp';
  }
}

List<String>? _alpnList(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final list = raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  return list.isEmpty ? null : list;
}

void _applyTransport(
  Map<String, dynamic> proxy,
  String network,
  Map<String, String> q, [
  Map<String, List<String>> all = const {},
]) {
  if (network == 'ws' || network == 'httpupgrade') {
    proxy['ws-opts'] = {
      'path': q['path']?.isNotEmpty == true ? q['path'] : '/',
      'headers': {'Host': q['host'] ?? q['sni'] ?? ''},
    };
  } else if (network == 'grpc') {
    proxy['grpc-opts'] = {'grpc-service-name': q['serviceName'] ?? ''};
  } else if (network == 'xhttp') {
    proxy['xhttp-opts'] = _XhttpReader(q, all).read();
  }
}

// Xray's `extra` keys -> mihomo `xhttp-opts` keys.
const _xhttpExtra = {
  'xPaddingBytes': 'x-padding-bytes',
  'xPaddingObfsMode': 'x-padding-obfs-mode',
  'xPaddingKey': 'x-padding-key',
  'xPaddingHeader': 'x-padding-header',
  'xPaddingPlacement': 'x-padding-placement',
  'xPaddingMethod': 'x-padding-method',
  'uplinkHTTPMethod': 'uplink-http-method',
  'uplinkDataPlacement': 'uplink-data-placement',
  'uplinkDataKey': 'uplink-data-key',
  'scMaxEachPostBytes': 'sc-max-each-post-bytes',
  'scMinPostsIntervalMs': 'sc-min-posts-interval-ms',
  'noGRPCHeader': 'no-grpc-header',
};

// The keys of `extra` the core reads as a number or a range; a zero in any of
// them is Xray's default.
const _xhttpRangeKeys = {
  'xPaddingBytes',
  'scMaxEachPostBytes',
  'scMinPostsIntervalMs',
};

// Xray's `extra.xmux` keys -> mihomo `reuse-settings` keys, besides
// `hKeepAlivePeriod`, which is a whole number.
const _xmuxKeys = {
  'maxConcurrency': 'max-concurrency',
  'maxConnections': 'max-connections',
  'cMaxReuseTimes': 'c-max-reuse-times',
  'hMaxRequestTimes': 'h-max-request-times',
  'hMaxReusableSecs': 'h-max-reusable-secs',
};

// The parameters Throne reads from a link besides `extra`, each one key of
// Xray's `extra`; the ones under `xmux` are marked.
const _xhttpAliases = [
  ('x_padding_bytes', 'xPaddingBytes', false),
  ('no_grpc_header', 'noGRPCHeader', false),
  ('sc_max_each_post_bytes', 'scMaxEachPostBytes', false),
  ('sc_min_posts_interval_ms', 'scMinPostsIntervalMs', false),
  ('max_concurrency', 'maxConcurrency', true),
  ('max_connections', 'maxConnections', true),
  ('max_reuse_times', 'cMaxReuseTimes', true),
  ('max_request_times', 'hMaxRequestTimes', true),
  ('max_reusable_secs', 'hMaxReusableSecs', true),
  ('keep_alive_period', 'hKeepAlivePeriod', true),
];

final _wholeNumber = RegExp(r'^[+-]?\d+$');

// Reads the XHTTP part of a link: path, host and mode, Xray's `extra` and
// Throne's aliases of its keys. A contradiction or a value the core would
// read otherwise than Xray refuses the link.
class _XhttpReader {
  final Map<String, String> q;
  final Map<String, List<String>> all;
  final problems = <ShareLinkProblem>[];

  _XhttpReader(this.q, this.all);

  void _fail(String param, String message) =>
      problems.add(ShareLinkProblem(param, message));

  // The values [param] is given, in order: from the link, or the one value a
  // VMess profile has.
  List<String> _values(String param) => all[param] ?? [?q[param]];

  // One parameter's value. Empty repeats say nothing; a repeat with another
  // value refuses the link rather than pick one of them.
  String _single(String param) {
    var value = '';
    for (final v in _values(param)) {
      if (v.isEmpty || v == value) continue;
      if (value.isEmpty) {
        value = v;
      } else {
        _fail(param, '"$v" contradicts "$value"');
      }
    }
    return value;
  }

  Map<String, dynamic> read() {
    Map<String, dynamic>? extra;
    final raw = _single('extra');
    if (raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        // `null` is no extra at all.
        if (decoded is Map<String, dynamic>) {
          extra = decoded;
        } else if (decoded != null) {
          _fail('extra', 'is not a JSON object');
        }
      } on FormatException {
        _fail('extra', 'is not a JSON object');
      }
    }
    extra = _aliases(extra);
    final path = _single('path');
    final host = _single('host');
    final mode = _single('mode');
    Map<String, dynamic>? opts;
    try {
      opts = xhttpOpts(path: path, host: host, mode: mode, extra: extra);
    } on ShareLinkRefusal catch (e) {
      problems.addAll(e.problems);
    }
    if (problems.isNotEmpty || opts == null) {
      throw ShareLinkRefusal(problems);
    }
    return opts;
  }

  // Puts the aliases into extra, as Throne does. An alias that says otherwise
  // than extra, or than itself repeated, refuses the link.
  Map<String, dynamic>? _aliases(Map<String, dynamic>? extra) {
    for (final (param, key, inXmux) in _xhttpAliases) {
      final raw = _single(param);
      if (raw.isEmpty) continue;
      Object value = raw;
      if (key == 'noGRPCHeader') {
        // The flag is read from the first value, as the desktop app does.
        final first = _values(param).first;
        switch (first) {
          case '' || '0' || 'false':
            value = false;
          case '1' || 'true':
            value = true;
          default:
            _fail(param, 'expected 0 or 1, got "$first"');
            continue;
        }
      } else if (key == 'hKeepAlivePeriod') {
        final trimmed = raw.trim();
        final n = _wholeNumber.hasMatch(trimmed) ? int.tryParse(trimmed) : null;
        if (n == null || !_inBounds(n)) {
          _fail(param, 'expected a whole number, got "$raw"');
          continue;
        }
        value = n;
      }
      extra ??= <String, dynamic>{};
      var into = extra;
      var where = 'extra.$key';
      if (inXmux) {
        final xmux = extra.putIfAbsent('xmux', () => <String, dynamic>{});
        // The reading of extra says what is wrong with it.
        if (xmux is! Map<String, dynamic>) continue;
        into = xmux;
        where = 'extra.xmux.$key';
      }
      if (into.containsKey(key)) {
        final old = into[key];
        if (_plain(old) != _plain(value) && !(_isZero(old) && _isZero(value))) {
          _fail(param, '"$raw" contradicts $where ${_plain(old)}');
        }
        continue;
      }
      into[key] = value;
    }
    return extra;
  }
}

/// Xray's XHTTP settings -> mihomo `xhttp-opts`, the one reading of them for
/// share links and Xray JSON alike: [path], [host] and [mode] as given at the
/// top, [extra] holding the rest under Xray's names (`extra` of a link or of
/// `xhttpSettings`, or the top of `xhttpSettings` without one). [where] names
/// that object in a problem. Throws a [ShareLinkRefusal] when the core would
/// read a value otherwise than Xray, or when a key would be lost.
///
/// [xrayJson] reads a client's own Xray config, which may also carry
/// `headers`, Xray's `{from, to}` ranges and keys of the server side; a share
/// link refuses them, as the desktop app does.
Map<String, dynamic> xhttpOpts({
  String path = '',
  String host = '',
  String mode = '',
  Map<String, dynamic>? extra,
  String where = 'extra',
  bool xrayJson = false,
}) {
  final problems = <ShareLinkProblem>[];
  void fail(String param, String message) =>
      problems.add(ShareLinkProblem(param, message));

  final opts = <String, dynamic>{'path': path.isEmpty ? '/' : path};

  // Without a pool mihomo opens a connection per session, where Xray applies
  // its xmux defaults; a CDN in front then cuts a long upload. So settings
  // with no xmux get Xray's defaults spelled out.
  Map<String, dynamic> reuse = {
    'max-concurrency': '16-32',
    'max-connections': '0',
    'c-max-reuse-times': '0',
    'h-max-request-times': '600-900',
    'h-max-reusable-secs': '1800-3000',
    'h-keep-alive-period': 0,
  };
  final given = xrayJson && extra != null
      ? _xrayJsonExtra(extra, opts, where, fail)
      : extra;
  if (given != null) {
    final extra = given;
    // Throne repeats host and mode inside extra.
    String same(String key, String top) {
      if (!extra.containsKey(key)) return top;
      // An explicit null reads as an empty string, as on the desktop.
      final v = extra[key] ?? '';
      if (v is! String) {
        fail('$where.$key', 'expected a string');
        return top;
      }
      if (top.isNotEmpty && v != top) {
        fail('$where.$key', '"$v" contradicts "$top"');
      }
      return v;
    }

    host = same('host', host);
    mode = same('mode', mode);
    // A key this reader does not carry over refuses the settings rather than
    // connect without it.
    final unsupported = [
      for (final key in extra.keys)
        if (!_xhttpExtra.containsKey(key) &&
            !const {'host', 'mode', 'xmux'}.contains(key))
          key,
      if (extra['xmux'] case final Map<dynamic, dynamic> xmux)
        for (final key in xmux.keys)
          if (!_xmuxKeys.containsKey(key) && key != 'hKeepAlivePeriod')
            'xmux.$key',
    ]..sort();
    if (unsupported.isNotEmpty) {
      fail(where, 'unsupported fields: ${unsupported.join(', ')}');
    }
    for (final MapEntry(key: from, value: to) in _xhttpExtra.entries) {
      if (!extra.containsKey(from)) continue;
      final raw = extra[from];
      if (from == 'noGRPCHeader') {
        if (raw == null || raw is bool) {
          opts[to] = raw ?? false;
        } else {
          fail('$where.$from', 'expected true or false');
        }
        continue;
      }
      final v = _scalar(raw);
      if (v == null) {
        fail('$where.$from', 'expected a plain value');
        continue;
      }
      if (_xhttpRangeKeys.contains(from) && !_isRange(v)) {
        fail('$where.$from', 'expected a number or a range like 100-1000');
        continue;
      }
      // Xray reads a zero here as its default; the core refuses it or pads
      // with nothing.
      if (_xhttpRangeKeys.contains(from) && _isZero(v)) continue;
      opts[to] = v;
    }
    final xmux = extra['xmux'];
    if (extra.containsKey('xmux')) {
      if (xmux is! Map) {
        fail('$where.xmux', 'expected an object');
      } else {
        // A partly set xmux turns the defaults of its other keys off in
        // Xray; one with nothing but zeros keeps them.
        final set = <String, dynamic>{};
        for (final MapEntry(key: from, value: to) in _xmuxKeys.entries) {
          if (!xmux.containsKey(from)) continue;
          final v = _scalar(xmux[from]);
          if (v == null || !_isRange(v)) {
            fail(
              '$where.xmux.$from',
              'expected a number or a range like 100-1000',
            );
            continue;
          }
          set[to] = '$v';
        }
        if (xmux.containsKey('hKeepAlivePeriod')) {
          // An explicit null is 0, as on the desktop.
          final keepAlive = _scalar(xmux['hKeepAlivePeriod'] ?? 0);
          if (keepAlive is int && _inBounds(keepAlive)) {
            set['h-keep-alive-period'] = keepAlive;
          } else {
            fail('$where.xmux.hKeepAlivePeriod', 'expected a whole number');
          }
        }
        if (!set.values.every(_isZero)) reuse = set;
      }
    }
  }
  if (problems.isNotEmpty) throw ShareLinkRefusal(problems);
  if (host.isNotEmpty) opts['host'] = host;
  opts['mode'] = mode.isNotEmpty ? mode : 'auto';
  opts['reuse-settings'] = reuse;
  return opts;
}

// What an Xray client config adds to extra, read into [opts] or brought to a
// link's shape: `headers`, `{from, to}` ranges, and keys of the server side.
Map<String, dynamic> _xrayJsonExtra(
  Map<String, dynamic> extra,
  Map<String, dynamic> opts,
  String where,
  void Function(String param, String message) fail,
) {
  final out = {...extra}
    // They configure the server side; a client's Xray ignores them too.
    ..remove('noSSEHeader')
    ..remove('scMaxBufferedPosts')
    ..remove('scStreamUpServerSecs')
    // Xray puts path, host and mode of the top over those of `extra`, set or
    // not, and reads them from the top without one.
    ..remove('path')
    ..remove('host')
    ..remove('mode');
  // Older feeds spell xmux as reuseSettings.
  if (out.containsKey('reuseSettings')) {
    final reuse = out.remove('reuseSettings');
    if (out.containsKey('xmux')) {
      fail('$where.reuseSettings', 'contradicts xmux');
    } else {
      out['xmux'] = reuse;
    }
  }
  if (out.containsKey('headers')) {
    final headers = out.remove('headers');
    if (headers is Map &&
        headers.entries.every((e) => e.key is String && e.value is String)) {
      if (headers.keys.any((k) => '$k'.toLowerCase() == 'host')) {
        // Xray refuses it: the host field is the Host header.
        fail('$where.headers', 'a Host header; Xray takes it from host');
      } else if (headers.isNotEmpty) {
        opts['headers'] = {...headers};
      }
    } else if (headers != null) {
      fail('$where.headers', 'expected an object of strings');
    }
  }
  for (final key in _xhttpRangeKeys) {
    if (out.containsKey(key)) out[key] = _rangeObject(out[key]);
  }
  if (out['xmux'] case final Map<dynamic, dynamic> xmux) {
    out['xmux'] = <String, dynamic>{
      for (final MapEntry(:key, :value) in xmux.entries)
        '$key': _xmuxKeys.containsKey(key) ? _rangeObject(value) : value,
    };
  }
  return out;
}

// Xray's `{"from": n, "to": m}` -> the "n-m" the core reads; anything else
// as it is, and a broken one as it is too, for the reading to refuse.
Object? _rangeObject(Object? v) {
  if (v is! Map || v.length != 2) return v;
  final from = _scalar(v['from']);
  final to = _scalar(v['to']);
  if (from is! int || to is! int) return v;
  return '$from-$to';
}

// The largest number the core reads here: Go's int on 32-bit ARM.
const _maxInt = 0x7fffffff;

// Whether [n] fits Go's int on 32-bit ARM. Not by abs(): the least 64-bit
// int is its own abs, and negative.
bool _inBounds(int n) => n >= -_maxInt - 1 && n <= _maxInt;

// A plain value of extra: a string, a bool or a number, a whole number in
// the core's bounds as an int (JSON's 1e+06 is 1000000); null for anything
// else.
Object? _scalar(Object? v) => switch (v) {
  String() || bool() || int() => v,
  double() when v == v.truncateToDouble() && v.abs() <= _maxInt => v.toInt(),
  double() => v,
  _ => null,
};

// A value of extra as a link writes it: JSON's 1e+06 as 1000000.
String _plain(Object? v) => '${_scalar(v) ?? v}';

// Whether a value reads as the core's number or range: n or n-m, with
// n <= m.
bool _isRange(Object v) => switch (v) {
  int() => v >= 0 && v <= _maxInt,
  String() => _rangeParts(v)?.every((n) => n >= 0) ?? false,
  _ => false,
};

// Whether a value of extra is 0, or a range from 0 to 0.
bool _isZero(Object? v) => switch (v) {
  num() => v == 0,
  String() => _rangeParts(v)?.every((n) => n == 0) ?? false,
  _ => false,
};

List<int>? _rangeParts(String v) {
  final parts = v.split('-');
  if (parts.length > 2) return null;
  final out = <int>[];
  for (final part in parts) {
    final trimmed = part.trim();
    final n = _wholeNumber.hasMatch(trimmed) ? int.tryParse(trimmed) : null;
    // Past the core's bounds, or a range that runs backwards, the core
    // refuses.
    if (n == null || n > _maxInt) return null;
    out.add(n);
  }
  if (out.length == 2 && out[0] > out[1]) return null;
  return out;
}

// A raw `;` in the query splits a parameter where some readers see one and
// others drop it; only `%3B` means the same everywhere.
void _refuseRawSemicolon(Uri uri) {
  if (uri.query.contains(';')) {
    throw const ShareLinkRefusal([
      ShareLinkProblem('query', 'a raw ";" in the parameters; write it as %3B'),
    ]);
  }
}

Map<String, dynamic>? _parseVless(String text) {
  final uri = Uri.parse(text);
  _refuseRawSemicolon(uri);
  final server = uri.host;
  final port = uri.port;
  if (server.isEmpty || port == 0 || uri.userInfo.isEmpty) return null;
  final q = uri.queryParameters;
  final security = q['security'] ?? 'none';
  final network = _network(q['type']);
  final proxy = <String, dynamic>{
    'name': _nameFromFragment(uri),
    'type': 'vless',
    'server': server,
    'port': port,
    'uuid': uri.userInfo,
    'network': network,
    'udp': true,
    'tls': security == 'tls' || security == 'reality' || security == 'xtls',
  };
  final fp = q['fp'] ?? '';
  if ((q['sni'] ?? '').isNotEmpty) proxy['servername'] = q['sni'];
  if (fp.isNotEmpty) proxy['client-fingerprint'] = fp;
  // vision flow is tcp/raw-only; mihomo rejects it on ws/grpc/xhttp.
  if ((q['flow'] ?? '').isNotEmpty && network == 'tcp') {
    proxy['flow'] = q['flow'];
  }
  final enc = q['encryption'] ?? '';
  if (enc.isNotEmpty && enc != 'none') proxy['encryption'] = enc;
  final alpn = _alpnList(q['alpn']);
  if (alpn != null) proxy['alpn'] = alpn;
  if (security == 'reality') {
    final pbk = q['pbk'] ?? '';
    if (pbk.isEmpty) return null; // a reality node with no key is dead
    final reality = <String, dynamic>{'public-key': pbk};
    if ((q['sid'] ?? '').isNotEmpty) reality['short-id'] = q['sid'];
    if (carriesMlkemFingerprint(fp)) {
      reality['support-x25519mlkem768'] = true;
    }
    proxy['reality-opts'] = reality;
  }
  _applyTransport(proxy, network, q, uri.queryParametersAll);
  return proxy;
}

Map<String, dynamic>? _parseVmess(String text) {
  final decoded = decodeBase64Text(text.substring('vmess://'.length));
  if (decoded == null) return null;
  final json = jsonDecode(decoded) as Map<String, dynamic>;
  final server = '${json['add'] ?? ''}';
  final port = asInt(json['port']);
  if (server.isEmpty || port == null || port == 0) return null;
  final network = _network('${json['net']}');
  if (network == 'xhttp') {
    throw ShareLinkRefusal([
      ShareLinkProblem('net', 'transport "${json['net']}" is not supported'),
    ]);
  }
  final proxy = <String, dynamic>{
    'name': '${json['ps'] ?? ''}',
    'type': 'vmess',
    'server': server,
    'port': port,
    'uuid': '${json['id'] ?? ''}',
    'alterId': asInt(json['aid']) ?? 0,
    'cipher': '${json['scy'] ?? 'auto'}',
    'network': network,
    'udp': true,
    'tls': '${json['tls'] ?? ''}' == 'tls',
  };
  final sni = '${json['sni'] ?? json['host'] ?? ''}';
  if (sni.isNotEmpty) proxy['servername'] = sni;
  _applyTransport(proxy, network, {
    'path': '${json['path'] ?? ''}',
    'host': '${json['host'] ?? ''}',
    'serviceName':
        '${json['path'] ?? ''}', // vmess grpc puts serviceName in path
  });
  return proxy;
}

Map<String, dynamic>? _parseSs(String text) {
  var rest = text.substring('ss://'.length);
  var name = '';
  final hashIdx = rest.indexOf('#');
  if (hashIdx >= 0) {
    final frag = rest.substring(hashIdx + 1);
    name = Uri.decodeComponent(frag);
    rest = rest.substring(0, hashIdx);
  }
  final qIdx = rest.indexOf('?');
  String? pluginParam;
  if (qIdx >= 0) {
    pluginParam = Uri.splitQueryString(rest.substring(qIdx + 1))['plugin'];
    rest = rest.substring(0, qIdx);
  }

  String method;
  String password;
  String hostPort;
  if (rest.contains('@')) {
    final atIdx = rest.lastIndexOf('@');
    final userInfo = rest.substring(0, atIdx);
    hostPort = rest.substring(atIdx + 1);
    final creds = decodeBase64Text(userInfo) ?? Uri.decodeComponent(userInfo);
    final ci = creds.indexOf(':');
    if (ci < 0) return null;
    method = creds.substring(0, ci);
    password = creds.substring(ci + 1);
  } else {
    final creds = decodeBase64Text(rest);
    if (creds == null || !creds.contains('@')) return null;
    final atIdx = creds.lastIndexOf('@');
    final mp = creds.substring(0, atIdx);
    hostPort = creds.substring(atIdx + 1);
    final ci = mp.indexOf(':');
    if (ci < 0) return null;
    method = mp.substring(0, ci);
    password = mp.substring(ci + 1);
  }
  final colon = hostPort.lastIndexOf(':');
  if (colon < 0) return null;
  final server = hostPort.substring(0, colon);
  final port = int.tryParse(hostPort.substring(colon + 1));
  if (server.isEmpty || port == null || port == 0) return null;
  final proxy = <String, dynamic>{
    'name': name,
    'type': 'ss',
    'server': server,
    'port': port,
    'cipher': method,
    'password': password,
    'udp': true,
  };
  if (pluginParam != null && pluginParam.isNotEmpty) {
    final plugin = ssPlugin(pluginParam);
    if (plugin == null) return null; // unsupported plugin -> honest no-node
    proxy.addAll(plugin);
  }
  return proxy;
}

// SIP002 `plugin=` spec (`name;k=v;flag;...`) -> mihomo plugin + plugin-opts;
// null for a plugin mihomo has no mapping for.
Map<String, dynamic>? ssPlugin(String param) {
  final parts = param.split(';');
  final opts = <String, String>{};
  for (final p in parts.skip(1)) {
    final eq = p.indexOf('=');
    if (eq < 0) {
      opts[p] = '';
    } else {
      opts[p.substring(0, eq)] = p.substring(eq + 1);
    }
  }
  switch (parts.first) {
    case 'obfs-local':
    case 'simple-obfs':
      return {
        'plugin': 'obfs',
        'plugin-opts': {
          'mode': opts['obfs'] ?? 'http',
          if ((opts['obfs-host'] ?? '').isNotEmpty) 'host': opts['obfs-host'],
        },
      };
    case 'v2ray-plugin':
      return {
        'plugin': 'v2ray-plugin',
        'plugin-opts': {
          'mode': opts['mode'] ?? 'websocket',
          if ((opts['host'] ?? '').isNotEmpty) 'host': opts['host'],
          if ((opts['path'] ?? '').isNotEmpty) 'path': opts['path'],
          if (opts.containsKey('tls')) 'tls': true,
        },
      };
    default:
      return null;
  }
}

Map<String, dynamic>? _parseTrojan(String text) {
  final uri = Uri.parse(text);
  _refuseRawSemicolon(uri);
  final server = uri.host;
  final port = uri.port;
  if (server.isEmpty || port == 0 || uri.userInfo.isEmpty) return null;
  final q = uri.queryParameters;
  final network = _network(q['type']);
  if (network == 'xhttp') {
    throw const ShareLinkRefusal([
      ShareLinkProblem('type', 'XHTTP is supported for VLESS only'),
    ]);
  }
  final proxy = <String, dynamic>{
    'name': _nameFromFragment(uri),
    'type': 'trojan',
    'server': server,
    'port': port,
    'password': Uri.decodeComponent(uri.userInfo),
    'udp': true,
  };
  if ((q['sni'] ?? '').isNotEmpty) proxy['sni'] = q['sni'];
  if ((q['fp'] ?? '').isNotEmpty) proxy['client-fingerprint'] = q['fp'];
  if ((q['flow'] ?? '').isNotEmpty && network == 'tcp') {
    proxy['flow'] = q['flow'];
  }
  final alpn = _alpnList(q['alpn']);
  if (alpn != null) proxy['alpn'] = alpn;
  if (network != 'tcp') proxy['network'] = network;
  _applyTransport(proxy, network, q, uri.queryParametersAll);
  return proxy;
}

Map<String, dynamic>? _parseHysteria2(String text) {
  final uri = Uri.parse(text);
  _refuseRawSemicolon(uri);
  final server = uri.host;
  final port = uri.port;
  if (server.isEmpty || port == 0 || uri.userInfo.isEmpty) return null;
  final q = uri.queryParameters;
  final proxy = <String, dynamic>{
    'name': _nameFromFragment(uri),
    'type': 'hysteria2',
    'server': server,
    'port': port,
    'password': Uri.decodeComponent(uri.userInfo),
    'udp': true,
  };
  if ((q['sni'] ?? '').isNotEmpty) proxy['sni'] = q['sni'];
  final alpn = _alpnList(q['alpn']);
  if (alpn != null) proxy['alpn'] = alpn;
  final obfs = q['obfs'] ?? '';
  if (obfs.isNotEmpty) {
    proxy['obfs'] = obfs;
    final op = q['obfs-password'] ?? '';
    if (op.isNotEmpty) proxy['obfs-password'] = op;
  }
  if (q['insecure'] == '1') proxy['skip-cert-verify'] = true;
  return proxy;
}
