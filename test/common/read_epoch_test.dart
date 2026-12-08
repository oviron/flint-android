import 'package:flint/common/read_epoch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A group poll that began on profile A must not overwrite what an apply of
  // B read after it replaced the config.
  test('a read begun before the config was replaced is stale', () {
    final epoch = ReadEpoch();
    final pollA = epoch.begin();
    epoch.replace();
    final applyB = epoch.begin();
    expect(epoch.isCurrent(applyB), isTrue);
    expect(epoch.isCurrent(pollA), isFalse);
  });
}
