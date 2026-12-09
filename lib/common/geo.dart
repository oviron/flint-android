import 'dart:convert';
import 'dart:io';

import 'package:flint/common/constant.dart';
import 'package:flint/common/path.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

// One geo database. Filenames are scrambled (MMDB=GEOIP.metadb, ASN=ASN.mmdb),
// so the config key is explicit, never derived from the name.
class GeoItem {
  final String label;
  final String key;
  final String fileName;

  const GeoItem({
    required this.label,
    required this.key,
    required this.fileName,
  });
}

const geoMmdb = GeoItem(label: 'MMDB', fileName: MMDB, key: 'mmdb');
const geoSite = GeoItem(label: 'GEOSITE', fileName: GEOSITE, key: 'geosite');
const geoAsn = GeoItem(label: 'ASN', fileName: ASN, key: 'asn');
const geoIpDat = GeoItem(label: 'GEOIP', fileName: GEOIP, key: 'geoip');

const geoItems = <GeoItem>[geoIpDat, geoSite, geoMmdb, geoAsn];

/// The databases [config], a config built for the core, makes it load: the
/// ones it downloads when missing while it parses the config. A rule
/// provider's file is not read, so its rules are not counted.
Set<GeoItem> geoItemsInUse(Map<dynamic, dynamic> config) {
  final used = <GeoItem>{};
  var geoip = false;

  void rule(String line) {
    for (final match in _geoRule.allMatches(line)) {
      switch (match.group(1)!.toUpperCase()) {
        case 'GEOSITE':
          used.add(geoSite);
        case 'IP-ASN' || 'SRC-IP-ASN':
          used.add(geoAsn);
        default:
          // `GEOIP,lan` is the private ranges, no database.
          if (match.group(2)!.trim().toLowerCase() != 'lan') geoip = true;
      }
    }
  }

  void rules(Object? list) {
    if (list is! List) return;
    for (final line in list) {
      if (line is String) rule(line);
    }
  }

  // `geosite:` and `geoip:` sets are taken wherever a domain or an address
  // list is: DNS policies and filters, the sniffer, the tunnel's routes.
  void prefixed(Object? node) {
    switch (node) {
      case String():
        final lower = node.trimLeft().toLowerCase();
        if (lower.startsWith('geosite:')) used.add(geoSite);
        if (lower.startsWith('geoip:') && !lower.startsWith('geoip:lan')) {
          geoip = true;
        }
      case Map():
        for (final MapEntry(:key, :value) in node.entries) {
          prefixed(key);
          prefixed(value);
        }
      case List():
        node.forEach(prefixed);
    }
  }

  rules(config['rules']);
  final subRules = config['sub-rules'];
  if (subRules is Map) subRules.values.forEach(rules);
  final ruleProviders = config['rule-providers'];
  if (ruleProviders is Map) {
    for (final provider in ruleProviders.values) {
      if (provider is Map) rules(provider['payload']);
    }
  }
  for (final key in const ['dns', 'sniffer', 'tun']) {
    prefixed(config[key]);
  }
  final dns = config['dns'];
  if (dns is Map) {
    final fallback = dns['fallback'];
    final filter = dns['fallback-filter'];
    if (fallback is List && fallback.isNotEmpty) {
      // The core's default filter checks the country of every answer.
      if (filter is! Map || filter['geoip'] != false) geoip = true;
      if (filter is Map && filter['geosite'] is List) {
        if ((filter['geosite'] as List).isNotEmpty) used.add(geoSite);
      }
    }
  }
  if (geoip) used.add(config['geodata-mode'] == true ? geoIpDat : geoMmdb);
  return used;
}

// A rule, or one inside a logical rule: `GEOSITE,x`, `AND,((GEOIP,CN),…)`.
final _geoRule = RegExp(
  r'(?:^|[(,])\s*(GEOSITE|GEOIP|SRC-GEOIP|IP-ASN|SRC-IP-ASN)\s*,([^,)]*)',
  caseSensitive: false,
);

/// The databases of [used] that are not on the device in [homeDir].
Set<GeoItem> missingGeoItems(Iterable<GeoItem> used, String homeDir) => {
  for (final item in used)
    if (!_present(File(join(homeDir, item.fileName)))) item,
};

bool _present(File file) => file.existsSync() && file.lengthSync() > 0;

/// Whether the core's [message] is about a geo database it could not load:
/// missing and not downloaded, or unreadable.
bool isGeoDataError(String message) {
  final lower = message.toLowerCase();
  return _geoErrors.any(lower.contains) ||
      (lower.contains('decode') && lower.contains('geo'));
}

const _geoErrors = [
  'geosite data error',
  'geoip data error',
  "can't download geosite",
  "can't download geoip",
  "can't download mmdb",
  "can't download asn",
  "can't remove invalid",
  "can't load mmdb",
  "can't load asn",
  'load geoip dns fallback filter error',
];

/// What a config the core refused with [message] says: a geo database it
/// could not load is named with the way out, [missing] being those the
/// device lacked before; any other refusal is the core's own words.
String refusalText(
  AppLocalizations l,
  String message,
  Iterable<GeoItem> missing,
) {
  if (!isGeoDataError(message)) return message;
  if (missing.isEmpty) return l.geoRefusedUnreadable(message);
  return l.geoRefusedMissing(missing.map((item) => item.label).join(', '));
}

/// The category index shipped beside the bundled GEOSITE.dat.
const geositeIndexAsset = 'assets/geo/categories.txt';

/// The category index of a GEOSITE.dat: a first line with the size of the
/// file it was made from, then one category per line.
String geositeIndexOf(Uint8List data) =>
    '# ${data.length}\n${parseGeositeCategories(data).join('\n')}\n';

/// The categories of [index] when it was made from a file of [length]
/// bytes, else null.
List<String>? geositeIndexFor(String index, int length) {
  final lines = const LineSplitter().convert(index);
  if (lines.isEmpty || lines.first != '# $length') return null;
  return [
    for (final line in lines.skip(1))
      if (line.isNotEmpty) line,
  ];
}

(int, int) _varint(Uint8List b, int i) {
  var shift = 0;
  var result = 0;
  while (i < b.length) {
    final byte = b[i];
    i++;
    result |= (byte & 0x7f) << shift;
    if (byte & 0x80 == 0) break;
    shift += 7;
  }
  return (result, i);
}

// GEOSITE.dat category codes, lowercased + sorted. Walks the protobuf directly:
// GeoSiteList { repeated GeoSite entry=1 }, each GeoSite's first field is
// `string country_code=1`; the rest of the entry is skipped.
List<String> parseGeositeCategories(Uint8List data) {
  final codes = <String>[];
  final n = data.length;
  var i = 0;
  while (i < n) {
    final (tag, afterTag) = _varint(data, i);
    i = afterTag;
    final field = tag >> 3;
    if (tag & 7 != 2) {
      (_, i) = _varint(data, i); // non length-delimited: skip its payload
      continue;
    }
    final (len, afterLen) = _varint(data, i);
    i = afterLen;
    final end = i + len;
    if (end > n) break;
    if (field == 1) {
      final (t2, afterT2) = _varint(data, i);
      if (t2 >> 3 == 1 && t2 & 7 == 2) {
        final (l2, afterL2) = _varint(data, afterT2);
        if (afterL2 + l2 <= end) {
          codes.add(
            utf8
                .decode(
                  data.sublist(afterL2, afterL2 + l2),
                  allowMalformed: true,
                )
                .toLowerCase(),
          );
        }
      }
    }
    i = end;
  }
  codes.sort();
  return codes;
}

List<String> _parseGeositeFile(String path) =>
    parseGeositeCategories(File(path).readAsBytesSync());

({int length, DateTime modified, List<String> codes})? _parsed;

/// The categories of the GEOSITE.dat on the device; empty when it is missing
/// or cannot be read. The bundled file's come from its index; another
/// (updated, imported) file is parsed once on a background isolate.
Future<List<String>> loadGeositeCategories() async {
  try {
    final file = File(join(await appPath.homeDirPath, GEOSITE));
    if (!file.existsSync()) return const [];
    final length = await file.length();
    final modified = await file.lastModified();
    final bundled = geositeIndexFor(
      await rootBundle.loadString(geositeIndexAsset, cache: false),
      length,
    );
    if (bundled != null) return bundled;
    final parsed = _parsed;
    if (parsed != null &&
        parsed.length == length &&
        parsed.modified == modified) {
      return parsed.codes;
    }
    final codes = await compute(_parseGeositeFile, file.path);
    _parsed = (length: length, modified: modified, codes: codes);
    return codes;
  } catch (_) {
    return const [];
  }
}

/// Whether [head] and [tail], the first and last bytes of a file, look like
/// [item]: MaxMind's metadata marker near the end of an MMDB, the first
/// entry of a geodata list for a `.dat` (a GeoSite's domains and a GeoIP's
/// ranges are told apart by their first field). The core checks the rest.
bool looksLikeGeoDatabase(GeoItem item, Uint8List head, Uint8List tail) {
  if (item == geoMmdb || item == geoAsn) {
    return _indexOf(tail, _maxMindMarker) >= 0;
  }
  if (head.length < 4 || head[0] != 0x0a) return false;
  var (_, i) = _varint(head, 1);
  final (codeTag, afterCode) = _varint(head, i);
  if (codeTag != 0x0a) return false;
  final (codeLength, codeStart) = _varint(head, afterCode);
  i = codeStart + codeLength;
  if (codeLength == 0 || i + 2 >= head.length || head[i] != 0x12) return false;
  final (_, inner) = _varint(head, i + 1);
  if (inner >= head.length) return false;
  // Domain { type = 1 varint; value = 2 } vs CIDR { ip = 1 bytes }.
  final first = head[inner];
  return item == geoSite ? first == 0x08 || first == 0x12 : first == 0x0a;
}

final _maxMindMarker = Uint8List.fromList([
  0xab,
  0xcd,
  0xef,
  ...ascii.encode('MaxMind.com'),
]);

int _indexOf(Uint8List data, Uint8List pattern) {
  outer:
  for (var i = data.length - pattern.length; i >= 0; i--) {
    for (var j = 0; j < pattern.length; j++) {
      if (data[i + j] != pattern[j]) continue outer;
    }
    return i;
  }
  return -1;
}
