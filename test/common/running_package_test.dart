import 'package:flint/common/constant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => overrideRunningPackageName(null));

  test('before startup sets it, the running package is the stable one', () {
    expect(runningPackageName, packageName);
  });

  test('startup sets it once; another package later is a mistake', () {
    initRunningPackageName(canaryPackageName);
    expect(runningPackageName, canaryPackageName);
    // The same again, as a second start of the app's state does, is fine.
    initRunningPackageName(canaryPackageName);
    expect(() => initRunningPackageName('$packageName.dev'), throwsStateError);
    expect(runningPackageName, canaryPackageName);
  });
}
