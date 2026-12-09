import 'package:flint/enum/enum.dart';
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
      askBatteryNow(
        checkDone: true,
        started: true,
        onboarding: false,
        verified: true,
      ),
      isTrue,
    );
    expect(
      askBatteryNow(
        checkDone: true,
        started: true,
        onboarding: true,
        verified: true,
      ),
      isFalse,
    );
    expect(
      askBatteryNow(
        checkDone: true,
        started: false,
        onboarding: false,
        verified: true,
      ),
      isFalse,
    );
  });

  test('the dialog waits for a check verified through the VPN', () {
    expect(
      askBatteryNow(
        checkDone: true,
        started: true,
        onboarding: false,
        verified: false,
      ),
      isFalse,
    );
    NetworkDetectionState checked(CheckRoute route, {IpInfo? info}) =>
        NetworkDetectionState(
          isLoading: false,
          ipInfo: info ?? const IpInfo(ip: '198.51.100.7', countryCode: 'NL'),
          route: route,
        );
    expect(verifiedThroughVpn(checked(CheckRoute.viaCore)), isTrue);
    for (final route in [
      CheckRoute.tunnelBroken,
      CheckRoute.around,
      CheckRoute.unconfirmed,
      CheckRoute.none,
    ]) {
      expect(verifiedThroughVpn(checked(route)), isFalse, reason: route.name);
    }
    expect(
      verifiedThroughVpn(checked(CheckRoute.viaCore, info: IpInfo.rejected())),
      isFalse,
    );
  });
}
