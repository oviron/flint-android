import 'package:flint/common/geo.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('updateGeoThroughCore', () {
    test('a core with its own update is asked once', () async {
      final asked = <GeoItem>[];
      final answer = await updateGeoThroughCore(
        updateAll: () async => '',
        updateOne: (item) async {
          asked.add(item);
          return '';
        },
        inUse: {geoSite, geoMmdb},
        onDevice: (_) => true,
      );
      expect(answer, '');
      expect(asked, isEmpty);
    });

    test('its refusal is the answer', () async {
      final answer = await updateGeoThroughCore(
        updateAll: () async => 'GEO database is updating, skip',
        updateOne: (_) async => fail('not asked'),
        inUse: {geoSite},
        onDevice: (_) => true,
      );
      expect(answer, 'GEO database is updating, skip');
    });

    test('an older core updates each database in use', () async {
      final asked = <GeoItem>[];
      final answer = await updateGeoThroughCore(
        updateAll: () async => 'unknown method: updateGeoDatabases',
        updateOne: (item) async {
          asked.add(item);
          return item == geoSite ? 'blocked' : '';
        },
        inUse: {geoSite, geoMmdb, geoAsn, geoIpDat},
        // The MMDB and ASN it never loaded would end its process.
        onDevice: (item) => item == geoSite || item == geoMmdb,
      );
      expect(asked, [geoSite, geoMmdb, geoIpDat]);
      expect(answer, 'GEOSITE: blocked');
    });
  });

  group('geoUpdateAnswer', () {
    test('every database checked is done', () {
      expect(
        geoUpdateAnswer(
          Result.success([
            {'type': 'GEOSITE', 'file': 'GEOSITE.dat', 'updated': true},
            {'type': 'MMDB', 'file': 'GEOIP.metadb', 'updated': false},
          ]),
        ),
        '',
      );
      expect(geoUpdateAnswer(Result.success(const [])), '');
    });

    test('a failed one is named', () {
      expect(
        geoUpdateAnswer(
          Result.success([
            {'type': 'GEOSITE', 'file': 'GEOSITE.dat', 'updated': true},
            {
              'type': 'ASN',
              'file': 'ASN.mmdb',
              'updated': false,
              'error': 'timeout',
            },
          ]),
        ),
        'ASN: timeout',
      );
    });

    test('an older core says it has no such action', () {
      final answer = geoUpdateAnswer(
        Result.error('unknown method: updateGeoDatabases'),
      );
      expect(isUnknownCoreMethod(answer), isTrue);
    });
  });
}
