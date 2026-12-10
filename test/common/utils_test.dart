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
  });

  group('getOverwriteLabel', () {
    test('appends and increments the copy counter', () {
      expect(utils.getOverwriteLabel('name'), 'name(1)');
      expect(utils.getOverwriteLabel('name(1)'), 'name(2)');
      expect(utils.getOverwriteLabel('name(9)'), 'name(10)');
    });
  });
}
