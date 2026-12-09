import 'package:flint/core/interface.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('geoUpdateAnswer', () {
    test('every database checked is done', () {
      expect(
        geoUpdateAnswer(
          Result.success([
            {'type': 'GEOSITE', 'file': 'GeoSite.dat', 'updated': true},
            {'type': 'MMDB', 'file': 'geoip.metadb', 'updated': false},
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
            {'type': 'GEOSITE', 'file': 'GeoSite.dat', 'updated': true},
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

    test('an error code is its message', () {
      expect(
        geoUpdateAnswer(Result.error('GEO database is updating, skip')),
        'GEO database is updating, skip',
      );
    });
  });
}
