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
    // With the VPN: only an answer that passed the core.
    expect(checkWorked(checked(CheckRoute.viaCore), vpn: true), isTrue);
    for (final route in [
      CheckRoute.tunnelBroken,
      CheckRoute.around,
      CheckRoute.unconfirmed,
      CheckRoute.none,
    ]) {
      expect(
        checkWorked(checked(route), vpn: true),
        isFalse,
        reason: route.name,
      );
    }
    // «Только порт»: the core's answer through the port, as the check has it.
    expect(checkWorked(checked(CheckRoute.none), vpn: false), isTrue);
    // Never on a failure, in either mode.
    for (final vpn in [true, false]) {
      expect(
        checkWorked(
          checked(CheckRoute.viaCore, info: IpInfo.rejected()),
          vpn: vpn,
        ),
        isFalse,
      );
      expect(
        checkWorked(
          const NetworkDetectionState(isLoading: false, ipInfo: null),
          vpn: vpn,
        ),
        isFalse,
      );
    }
  });
}
