import 'package:flint/controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a refused apply puts the file back and applies that', () async {
    final calls = <String>[];
    var applies = 0;
    final result = await applyOrRestore(
      apply: () async {
        calls.add('apply');
        return applies++ > 0;
      },
      restore: () async => calls.add('restore'),
      refusal: 'refused',
    );
    expect(result, 'refused');
    expect(calls, ['apply', 'restore', 'apply']);
  });

  test('an accepted apply keeps the edit', () async {
    var restored = false;
    final result = await applyOrRestore(
      apply: () async => true,
      restore: () async => restored = true,
      refusal: 'refused',
    );
    expect(result, isNull);
    expect(restored, isFalse);
  });

  test('without a way back a refusal is left to the apply', () async {
    final result = await applyOrRestore(
      apply: () async => false,
      refusal: 'refused',
    );
    expect(result, isNull);
  });
}
