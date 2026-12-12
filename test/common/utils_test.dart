import 'package:flint/common/utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sortByChar', () {
    test('is case-insensitive and stable on equals', () {
      expect(utils.sortByChar('apple', 'Banana'), lessThan(0));
      expect(utils.sortByChar('a', 'a'), 0);
    });
  });

  group('getFileNameForDisposition', () {
    test('prefers RFC 5987 filename*, falls back to filename', () {
      expect(
        utils.getFileNameForDisposition(
          "attachment; filename*=UTF-8''na%C3%AFve.yaml",
        ),
        'naïve.yaml',
      );
      expect(
        utils.getFileNameForDisposition('attachment; filename="config.yaml"'),
        'config.yaml',
      );
      expect(utils.getFileNameForDisposition('attachment'), isNull);
      expect(utils.getFileNameForDisposition(null), isNull);
    });

    test('reads filename*= with a language', () {
      expect(
        utils.getFileNameForDisposition(
          "attachment; filename*=UTF-8'ru'%D0%94%D0%BE%D0%BC.yaml",
        ),
        'Дом.yaml',
      );
    });

    test('a header that does not parse gives no name, not an error', () {
      expect(
        utils.getFileNameForDisposition('attachment; filename="Broken.yaml'),
        isNull,
      );
    });
  });

  group('getOverwriteLabel', () {
    test('appends and increments the copy counter', () {
      expect(utils.getOverwriteLabel('name'), 'name(1)');
      expect(utils.getOverwriteLabel('name(1)'), 'name(2)');
      expect(utils.getOverwriteLabel('name(9)'), 'name(10)');
      expect(utils.getOverwriteLabel('Berlin (2026)'), 'Berlin (2027)');
      expect(utils.getOverwriteLabel('name(99)'), 'name(100)');
      expect(
        utils.getOverwriteLabel('n (12345678901234567890)'),
        'n (12345678901234567891)',
      );
    });
  });
}
