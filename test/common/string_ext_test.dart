import 'package:flint/common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isUrl', () {
    test('http(s)/ftp are urls', () {
      expect('https://example.com'.isUrl, isTrue);
      expect('http://example.com'.isUrl, isTrue);
      expect('ftp://example.com'.isUrl, isTrue);
      expect('vless://uuid@host:443'.isUrl, isFalse);
      expect('example.com'.isUrl, isFalse);
    });
  });

  group('takeFirstValid', () {
    test('first non-blank wins, else the default', () {
      expect('a'.takeFirstValid(['b']), 'a');
      expect('  '.takeFirstValid([null, ' b ']), 'b');
      String? none;
      expect(none.takeFirstValid([null, '  ']), '');
      expect(none.takeFirstValid([], defaultValue: 'd'), 'd');
    });
  });

  group('splitByMultipleSeparators', () {
    test('splits on commas, spaces and semicolons or passes through', () {
      expect('a, b;c  d'.splitByMultipleSeparators, ['a', 'b', 'c', 'd']);
      expect('single'.splitByMultipleSeparators, 'single');
    });
  });

  group('countryCodeToEmoji', () {
    test('builds the regional-indicator pair, case-insensitively', () {
      expect(countryCodeToEmoji('US'), '🇺🇸');
      expect(countryCodeToEmoji('us'), '🇺🇸');
      expect(countryCodeToEmoji('jp'), '🇯🇵');
    });

    test('rejects anything that is not exactly two letters', () {
      expect(countryCodeToEmoji('REJECT'), isNull);
      expect(countryCodeToEmoji(''), isNull);
      expect(countryCodeToEmoji('U'), isNull);
      expect(countryCodeToEmoji('12'), isNull);
    });
  });
}
