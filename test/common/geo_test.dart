import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flint/common/geo.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' show basename;

// A minimal GeoSite entry: GeoSite { string country_code = 1 } wrapped in the
// GeoSiteList { repeated GeoSite entry = 1 } stream. No domain payload.
List<int> _entry(String code) {
  final c = utf8.encode(code);
  final inner = [0x0a, c.length, ...c];
  return [0x0a, inner.length, ...inner];
}

void main() {
  group('parseGeositeCategories', () {
    test('extracts, lowercases and sorts category codes', () {
      final bytes = Uint8List.fromList([
        ..._entry('CATEGORY-RU'),
        ..._entry('GOOGLE'),
        ..._entry('CATEGORY-ADS-ALL'),
      ]);
      expect(parseGeositeCategories(bytes), [
        'category-ads-all',
        'category-ru',
        'google',
      ]);
    });

    test('skips the domain payload trailing a country_code', () {
      final code = utf8.encode('APPLE');
      final domain = utf8.encode('apple.com');
      // Domain field (field 2, length-delimited) after the code inside GeoSite.
      final domainMsg = [0x12, domain.length, ...domain];
      final inner = [0x0a, code.length, ...code, ...domainMsg];
      final entry = [0x0a, inner.length, ...inner];
      final bytes = Uint8List.fromList([...entry, ..._entry('VK')]);
      expect(parseGeositeCategories(bytes), ['apple', 'vk']);
    });

    test('returns empty on empty input', () {
      expect(parseGeositeCategories(Uint8List(0)), isEmpty);
    });

    test('does not throw on a blob truncated mid-varint', () {
      // Trailing 0x80 sets the continuation bit with no next byte: a naive
      // varint read walks off the end. Parser must return what it decoded.
      final bytes = Uint8List.fromList([..._entry('RU'), 0x80]);
      expect(parseGeositeCategories(bytes), ['ru']);
    });
  });

  group('isGeoDataError', () {
    test('knows a geo database the core could not load', () {
      expect(isGeoDataError('GeoSite data error: file is empty'), isTrue);
      expect(isGeoDataError('rules[2]: GeoIP data error'), isTrue);
      expect(isGeoDataError('decode geosite.dat: unexpected EOF'), isTrue);
      expect(
        isGeoDataError(
          "rules[4] [IP-ASN,13335,DIRECT] error: can't download ASN.mmdb: "
          'dial tcp: lookup fastly.jsdelivr.net: no such host',
        ),
        isTrue,
      );
      expect(isGeoDataError("can't download GeoIP.dat: timeout"), isTrue);
      expect(isGeoDataError("can't download MMDB: timeout"), isTrue);
      expect(isGeoDataError('load GeoIP dns fallback filter error, x'), isTrue);
    });

    test('and nothing else', () {
      expect(
        isGeoDataError('yaml: line 3: did not find expected key'),
        isFalse,
      );
      expect(isGeoDataError("proxy group[0]: 'PROXY' not found"), isFalse);
      expect(isGeoDataError('decode proxy: missing field server'), isFalse);
    });
  });

  group('geoItemsInUse', () {
    Set<String> labels(Map<String, dynamic> config) =>
        geoItemsInUse(config).map((item) => item.label).toSet();

    test('a profile without geo rules needs none', () {
      expect(
        labels({
          'rules': ['DOMAIN-SUFFIX,example.com,PROXY', 'GEOIP,lan,DIRECT'],
          'dns': {
            'nameserver': ['1.1.1.1'],
          },
        }),
        isEmpty,
      );
    });

    test('rules, logical rules and sub-rules', () {
      expect(
        labels({
          'rules': ['GEOSITE,google,PROXY', 'MATCH,DIRECT'],
        }),
        {'GEOSITE'},
      );
      expect(
        labels({
          'rules': ['AND,((NETWORK,UDP),(geoip,RU)),DIRECT'],
        }),
        {'MMDB'},
      );
      expect(
        labels({
          'sub-rules': {
            'x': ['SRC-IP-ASN,13335,DIRECT'],
          },
        }),
        {'ASN'},
      );
      expect(
        labels({
          'rule-providers': {
            'p': {
              'type': 'inline',
              'payload': ['IP-ASN,1,DIRECT'],
            },
          },
        }),
        {'ASN'},
      );
    });

    test('geodata mode reads GEOIP.dat for countries', () {
      expect(
        labels({
          'geodata-mode': true,
          'rules': ['GEOIP,CN,DIRECT'],
        }),
        {'GEOIP'},
      );
    });

    test('DNS fallback checks countries unless told not to', () {
      expect(
        labels({
          'dns': {
            'fallback': ['tls://1.1.1.1'],
          },
        }),
        {'MMDB'},
      );
      expect(
        labels({
          'dns': {
            'fallback': ['tls://1.1.1.1'],
            'fallback-filter': {
              'geoip': false,
              'geosite': ['gfw'],
            },
          },
        }),
        {'GEOSITE'},
      );
      expect(
        labels({
          'dns': {
            'fallback-filter': {'geoip': true},
          },
        }),
        isEmpty,
      );
    });

    test('geosite: and geoip: sets in DNS, the sniffer and the tunnel', () {
      expect(
        labels({
          'dns': {
            'nameserver-policy': {
              'geosite:category-ru': ['77.88.8.8'],
            },
          },
        }),
        {'GEOSITE'},
      );
      expect(
        labels({
          'sniffer': {
            'skip-dst-address': ['geoip:telegram'],
          },
        }),
        {'MMDB'},
      );
    });
  });

  test('files are found by the core\'s names, in any case', () {
    final home = Directory.systemTemp.createTempSync('geo');
    addTearDown(() => home.deleteSync(recursive: true));
    // What the core creates, before anything is there.
    expect(basename(geoFileOf(geoIpDat, home.path).path), 'GeoIP.dat');
    expect(basename(geoFileOf(geoMmdb, home.path).path), 'geoip.metadb');
    File('${home.path}/GEOSITE.dat').writeAsStringSync('x');
    File('${home.path}/ASN.mmdb').writeAsStringSync('');
    File('${home.path}/Country.mmdb').writeAsStringSync('x');
    File('${home.path}/geoip.db').writeAsStringSync('x');
    expect(basename(geoFileOf(geoSite, home.path).path), 'GEOSITE.dat');
    // The first by name, as the core walks the directory.
    expect(basename(geoFileOf(geoMmdb, home.path).path), 'Country.mmdb');
    expect(missingGeoItems({geoSite, geoAsn, geoMmdb, geoIpDat}, home.path), {
      geoAsn,
      geoIpDat,
    });
    expect(geoItemNamed('GeoIP.DAT'), geoIpDat);
    expect(geoItemNamed('config.yaml'), isNull);
  });

  group('refusalText', () {
    late AppLocalizations l;
    setUpAll(() async {
      l = await AppLocalizations.load(const Locale('en'));
    });

    test('a database the device lacked is named with the way out', () {
      final text = refusalText(l, "can't download ASN.mmdb: no such host", [
        geoAsn,
      ]);
      expect(text, contains('ASN'));
      expect(text, contains('import it from a file'));
    });

    test('an unreadable one says what the core said', () {
      expect(
        refusalText(l, 'load GeoSite data error, list not found', const []),
        contains('list not found'),
      );
    });

    test('any other refusal is the core\'s own words', () {
      expect(
        refusalText(l, "proxy 'a' not found", [geoAsn]),
        "proxy 'a' not found",
      );
    });
  });

  group('the bundled GEOSITE.dat', () {
    final dat = File('assets/geo/GEOSITE.dat');
    final index = File('assets/geo/categories.txt');

    // `flutter test --update-goldens` writes the index again after the file
    // is replaced.
    test('ships with its category index', () {
      final data = dat.readAsBytesSync();
      if (autoUpdateGoldenFiles) index.writeAsStringSync(geositeIndexOf(data));
      final categories = geositeIndexFor(
        index.readAsStringSync(),
        sha256.convert(data).toString(),
      );
      expect(categories, parseGeositeCategories(data));
      expect(categories, contains('category-ru'));
    });

    test('an index of another file is not used', () {
      expect(geositeIndexFor(index.readAsStringSync(), 'other'), isNull);
      expect(geositeIndexFor('', ''), isNull);
    });

    test('is told from the other databases', () {
      final head = Uint8List.fromList(dat.readAsBytesSync().take(64).toList());
      expect(looksLikeGeoDatabase(geoSite, head, Uint8List(0)), isTrue);
      expect(looksLikeGeoDatabase(geoIpDat, head, Uint8List(0)), isFalse);
      expect(looksLikeGeoDatabase(geoMmdb, head, head), isFalse);
    });
  });

  test('looksLikeGeoDatabase knows an MMDB and a GeoIP list', () {
    final mmdb = File('assets/geo/GEOIP.metadb').readAsBytesSync();
    final tail = Uint8List.sublistView(mmdb, mmdb.length - 128 * 1024);
    expect(looksLikeGeoDatabase(geoMmdb, Uint8List(0), tail), isTrue);
    expect(looksLikeGeoDatabase(geoAsn, Uint8List(0), tail), isTrue);
    expect(looksLikeGeoDatabase(geoSite, tail, Uint8List(0)), isFalse);
    // GeoIPList { GeoIP { country_code: "RU", cidr { ip: 1.2.3.0 prefix: 24 } } }
    final cidr = [0x0a, 4, 1, 2, 3, 0, 0x10, 24];
    final geoip = [0x0a, 2, ...utf8.encode('RU'), 0x12, cidr.length, ...cidr];
    final list = Uint8List.fromList([0x0a, geoip.length, ...geoip]);
    expect(looksLikeGeoDatabase(geoIpDat, list, Uint8List(0)), isTrue);
    expect(looksLikeGeoDatabase(geoSite, list, Uint8List(0)), isFalse);
  });

  test('geositeCategoriesInUse names what an imported GeoSite must have', () {
    expect(
      geositeCategoriesInUse({
        'rules': [
          'GEOSITE,Google,PROXY',
          'AND,((NETWORK,UDP),(GEOSITE,youtube)),DIRECT',
          'GEOIP,RU,DIRECT',
        ],
        'sub-rules': {
          'x': ['GEOSITE,apple,DIRECT'],
        },
        'dns': {
          'nameserver-policy': {
            'geosite:category-ru,cn': ['77.88.8.8'],
          },
        },
      }),
      {'google', 'youtube', 'apple', 'category-ru', 'cn'},
    );
    expect(
      geositeCategoriesInUse({
        'rules': ['MATCH,DIRECT'],
      }),
      isEmpty,
    );
  });
}
