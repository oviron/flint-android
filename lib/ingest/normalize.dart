import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/common/share_link.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/ingest/sip008.dart';
import 'package:flint/ingest/singbox.dart';
import 'package:flint/ingest/xray.dart';
import 'package:yaml/yaml.dart';

// The single conversion result every content format collapses to. `groups` is
// non-null only for grouped xray-JSON (one url-test group per remark-profile);
// every flat source leaves it null. `skipped` counts recognized-but-unparseable
// share links and refused xray outbounds so a partial loss is never silent;
// `refused` says why each of them refused was refused
// (`ShareLinkRefusal.describe`).
typedef Normalized = ({
  List<Map<String, dynamic>> proxies,
  List<XrayGroup>? groups,
  int skipped,
  List<String> refused,
});

const Normalized _empty = (
  proxies: <Map<String, dynamic>>[],
  groups: null,
  skipped: 0,
  refused: <String>[],
);

// Pure content -> proxies, tried cheap/structural-first, never throwing and
// never fetching. http(s) URLs and raw clash docs are the caller's fetch and
// passthrough boundary and deliberately fall through to empty here.
Normalized normalize(String text, {int depth = 0}) {
  final t = text.trim();
  if (t.isEmpty || depth > 3) return _empty;

  // 1. Share link, or a newline list of them.
  final schemeIdx = t.indexOf('://');
  if (schemeIdx > 0) {
    final scheme = t.substring(0, schemeIdx).toLowerCase();
    if (shareLinkSchemes.contains(scheme)) {
      final res = parseSubscriptionContent(t);
      if (res.proxies.isNotEmpty || res.skipped > 0) {
        return (
          proxies: res.proxies,
          groups: null,
          skipped: res.skipped,
          refused: res.refused,
        );
      }
    }
  }

  // 2. JSON: xray array (grouped), xray object, SIP008, sing-box.
  final json = _tryJson(t);
  if (json != null) {
    final fromJson = _fromJson(json, t);
    if (fromJson != null) return fromJson;
  }

  // 3. Node-only Clash YAML (`proxies:` without `proxy-groups`/`rules`/etc.).
  final clash = _classifyClashYaml(t);
  if (clash.kind == _ClashYamlKind.nodeOnly) {
    return (
      proxies: clash.proxies,
      groups: null,
      skipped: clash.skipped,
      refused: clash.refused,
    );
  }

  // 4. base64 layer -> recurse on the decoded payload.
  final decoded = decodeBase64Text(t);
  if (decoded != null) {
    final d = decoded.trim();
    if (d != t &&
        (d.contains('://') ||
            d.startsWith('{') ||
            d.startsWith('[') ||
            d.contains('proxies'))) {
      return normalize(decoded, depth: depth + 1);
    }
  }

  return _empty;
}

// Boundary predicates the pipeline uses around the pure normalizer: an http(s)
// URL is fetched first, a full clash document is passed through unchanged, and
// anything normalize can turn into proxies is ingestable.
bool isSubscriptionUrl(String text) {
  final t = text.trim();
  final i = t.indexOf('://');
  if (i <= 0) return false;
  final scheme = t.substring(0, i).toLowerCase();
  return (scheme == 'http' || scheme == 'https') && !t.contains('\n');
}

bool isClashDocument(String text) =>
    _classifyClashYaml(text).kind == _ClashYamlKind.fullConfig;

bool isEmptyProxiesClashYaml(String text) =>
    _classifyClashYaml(text).kind == _ClashYamlKind.emptyProxies;

/// True when [bytes] is a valid YAML map with neither non-empty `proxy-groups`
/// nor non-empty `rules` (e.g. a `proxy-providers:`-only config).
bool isClashConfigWithoutRouting(Uint8List bytes) {
  try {
    final doc = loadYaml(utf8.decode(bytes));
    if (doc is! Map) return false;
    final groups = doc['proxy-groups'];
    final rules = doc['rules'];
    final hasGroups = groups is List && groups.isNotEmpty;
    final hasRules = rules is List && rules.isNotEmpty;
    return !hasGroups && !hasRules;
  } catch (_) {
    return false;
  }
}

enum _ClashYamlKind { none, nodeOnly, emptyProxies, fullConfig }

({
  _ClashYamlKind kind,
  List<Map<String, dynamic>> proxies,
  int skipped,
  List<String> refused,
})
_classifyClashYaml(String text) {
  try {
    final t = text.trim();
    if (t.isEmpty) {
      return (
        kind: _ClashYamlKind.none,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    if (!t.contains('proxies')) {
      final hasClashKey =
          RegExp(
            r'(^|\n)\s*(proxy-groups|rules|proxy-providers)\s*:',
          ).hasMatch(t) ||
          t.contains('proxy-groups:') ||
          t.contains('proxy-providers:');
      return (
        kind: hasClashKey ? _ClashYamlKind.fullConfig : _ClashYamlKind.none,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    if (RegExp(r'(^|\n)\s*(rules|proxy-providers)\s*:').hasMatch(t)) {
      return (
        kind: _ClashYamlKind.fullConfig,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    final doc = loadYaml(t);
    if (doc is! Map) {
      return (
        kind: _ClashYamlKind.fullConfig,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    if (!doc.containsKey('proxies')) {
      final hasClashKey =
          doc.containsKey('proxy-groups') ||
          doc.containsKey('rules') ||
          doc.containsKey('proxy-providers');
      return (
        kind: hasClashKey ? _ClashYamlKind.fullConfig : _ClashYamlKind.none,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    for (final entry in doc.entries) {
      final k = entry.key.toString();
      if (k == 'proxies') continue;
      if (k == 'proxy-groups' &&
          (entry.value == null ||
              (entry.value is List && (entry.value as List).isEmpty))) {
        continue;
      }
      return (
        kind: _ClashYamlKind.fullConfig,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    final rawProxies = doc['proxies'];
    if (rawProxies == null || (rawProxies is List && rawProxies.isEmpty)) {
      return (
        kind: _ClashYamlKind.emptyProxies,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    if (rawProxies is! List) {
      return (
        kind: _ClashYamlKind.fullConfig,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    final proxies = <Map<String, dynamic>>[];
    final refused = <String>[];
    var skipped = 0;
    for (var i = 0; i < rawProxies.length; i++) {
      final item = rawProxies[i];
      if (item is Map) {
        final converted = yamlToDart(item);
        if (converted is Map<String, dynamic>) {
          final rawName = converted['name'];
          if (rawName != null && rawName is! String) {
            if (rawName is num || rawName is bool) {
              converted['name'] = rawName.toString();
            } else {
              skipped++;
              refused.add('entry #${i + 1}: invalid proxy name');
              continue;
            }
          }
          proxies.add(converted);
          continue;
        }
      }
      skipped++;
      refused.add('entry #${i + 1}: expected a proxy map');
    }
    if (proxies.isEmpty) {
      return (
        kind: _ClashYamlKind.fullConfig,
        proxies: const <Map<String, dynamic>>[],
        skipped: 0,
        refused: const <String>[],
      );
    }
    return (
      kind: _ClashYamlKind.nodeOnly,
      proxies: proxies,
      skipped: skipped,
      refused: refused,
    );
  } catch (_) {
    return (
      kind: _ClashYamlKind.fullConfig,
      proxies: const <Map<String, dynamic>>[],
      skipped: 0,
      refused: const <String>[],
    );
  }
}

bool isIngestable(String text) =>
    isSubscriptionUrl(text) ||
    isClashDocument(text) ||
    normalize(text).proxies.isNotEmpty;

/// First payload the importer can actually ingest, or null if none can be.
/// An image may hold several barcodes; a non-importable one must not mask a
/// usable one behind it.
String? firstIngestable(List<String?> rawValues) {
  for (final raw in rawValues) {
    final text = raw?.trim();
    if (text == null || text.isEmpty) continue;
    if (isIngestable(text)) return raw;
  }
  return null;
}

/// Why the first payload that names refused servers refused them, for when
/// [firstIngestable] found none to import; empty when none did.
List<String> firstRefused(List<String?> rawValues) {
  for (final raw in rawValues) {
    final text = raw?.trim();
    if (text == null || text.isEmpty) continue;
    final refused = normalize(text).refused;
    if (refused.isNotEmpty) return refused;
  }
  return const [];
}

Object? _tryJson(String t) {
  if (!(t.startsWith('{') || t.startsWith('['))) return null;
  try {
    return jsonDecode(t);
  } on FormatException {
    // Starts like JSON but is not: one of the other formats reads it.
    return null;
  }
}

Normalized? _fromJson(Object json, String rawText) {
  if (json is List) {
    final refused = <String>[];
    final groups = parseXrayJsonGroups(rawText, refused: refused);
    if (groups.isEmpty && refused.isEmpty) return null;
    return (
      proxies: [for (final g in groups) ...g.proxies],
      groups: groups.isEmpty ? null : groups,
      skipped: refused.length,
      refused: refused,
    );
  }
  if (json is! Map) return null;

  final outbounds = json['outbounds'];
  if (outbounds is List) {
    if (_isXrayOutbounds(outbounds)) {
      // v2rayN single-config object: wrap its outbounds as one unnamed profile
      // so the shared xray walk converts them (flat, no grouping).
      final refused = <String>[];
      final proxies = parseXrayJson(
        jsonEncode([
          {'remarks': '', 'outbounds': outbounds},
        ]),
        refused: refused,
      );
      return proxies.isEmpty && refused.isEmpty
          ? null
          : (
              proxies: proxies,
              groups: null,
              skipped: refused.length,
              refused: refused,
            );
    }
    final proxies = parseSingbox(json);
    return (proxies == null || proxies.isEmpty)
        ? null
        : (proxies: proxies, groups: null, skipped: 0, refused: const []);
  }

  if (json['servers'] is List) {
    final proxies = parseSip008(json);
    return (proxies == null || proxies.isEmpty)
        ? null
        : (proxies: proxies, groups: null, skipped: 0, refused: const []);
  }
  return null;
}

// xray outbounds carry protocol + settings/streamSettings; sing-box outbounds
// carry type + server_port. Sniff the first proxy-shaped element to pick.
bool _isXrayOutbounds(List<dynamic> outbounds) {
  for (final ob in outbounds) {
    if (ob is! Map) continue;
    if (ob.containsKey('protocol') &&
        (ob.containsKey('settings') || ob.containsKey('streamSettings'))) {
      return true;
    }
    if (ob.containsKey('type') && ob.containsKey('server_port')) return false;
  }
  return false;
}
