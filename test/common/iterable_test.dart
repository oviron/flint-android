import 'package:flint/common/iterable.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IterableExt', () {
    test('separated interleaves the separator', () {
      expect([1, 2, 3].separated(0).toList(), [1, 0, 2, 0, 3]);
      expect(<int>[].separated(0), isEmpty);
      expect([1].separated(0).toList(), [1]);
    });

    test('chunks splits with a short tail', () {
      expect([1, 2, 3, 4, 5].chunks(2).toList(), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect(<int>[].chunks(3), isEmpty);
    });

    test('fill pads to length and truncates past it', () {
      expect([1].fill(3, filler: (i) => i * 10).toList(), [1, 10, 20]);
      expect([1, 2, 3, 4].fill(2, filler: (i) => 0).toList(), [1, 2]);
    });
  });

  group('ListExt', () {
    test('truncate drops the oldest entries, 0 means unlimited', () {
      final l = [1, 2, 3, 4, 5];
      l.truncate(2);
      expect(l, [4, 5]);
      final unlimited = [1, 2, 3];
      unlimited.truncate(0);
      expect(unlimited, [1, 2, 3]);
    });

    test('batch splits by max concurrency', () {
      expect([1, 2, 3, 4, 5].batch(2), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect(<int>[].batch(3), isEmpty);
    });

    test('safeGet returns the default outside the range', () {
      expect([1, 2].safeGet(1), 2);
      expect([1, 2].safeGet(2, defaultValue: -1), -1);
      expect([1, 2].safeGet(-1, defaultValue: -1), -1);
    });

    test('addOrRemove toggles membership', () {
      final l = [1];
      l.addOrRemove(2);
      expect(l, [1, 2]);
      l.addOrRemove(2);
      expect(l, [1]);
    });
  });
}
