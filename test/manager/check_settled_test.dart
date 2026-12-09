import 'package:flint/manager/app_manager.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const loading = NetworkDetectionState(isLoading: true, ipInfo: null);
  const failed = NetworkDetectionState(isLoading: false, ipInfo: null);

  // The battery dialog waits for this, so it never covers the first check.
  test('a check is settled when it stops loading, answered or not', () {
    expect(checkSettled(loading, failed), isTrue);
    expect(checkSettled(null, failed), isFalse);
    expect(checkSettled(failed, loading), isFalse);
    expect(checkSettled(failed, failed), isFalse);
  });

  test('the dialog waits for the first-run check screen', () {
    expect(
      askBatteryNow(checkDone: true, started: true, onboarding: false),
      isTrue,
    );
    expect(
      askBatteryNow(checkDone: true, started: true, onboarding: true),
      isFalse,
    );
    expect(
      askBatteryNow(checkDone: true, started: false, onboarding: false),
      isFalse,
    );
  });
}
