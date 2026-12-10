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
    // The quiet recheck of a dead tunnel shows no loading: its new answer
    // ends a check too, the same one again does not.
    const broken = NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '203.0.113.9', countryCode: 'RU'),
      route: CheckRoute.tunnelBroken,
    );
    expect(checkSettled(broken, broken), isFalse);
    expect(
      checkSettled(broken, broken.copyWith(route: CheckRoute.viaCore)),
      isTrue,
    );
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
    final start = DateTime(2026, 12, 9, 8);
    NetworkDetectionState checked(CheckRoute route, {IpInfo? info}) =>
        NetworkDetectionState(
          isLoading: false,
          ipInfo: info ?? const IpInfo(ip: '198.51.100.7', countryCode: 'NL'),
          route: route,
          ranUnder: start,
        );
    // With the VPN: only an answer that passed the core.
    expect(
      checkWorked(checked(CheckRoute.viaCore), vpn: true, started: start),
      isTrue,
    );
    // Sent out directly by a rule, it still passed the core.
    expect(
      checkWorked(checked(CheckRoute.direct), vpn: true, started: start),
      isTrue,
    );
    for (final route in [
      CheckRoute.tunnelBroken,
      CheckRoute.around,
      CheckRoute.unconfirmed,
      CheckRoute.none,
    ]) {
      expect(
        checkWorked(checked(route), vpn: true, started: start),
        isFalse,
        reason: route.name,
      );
    }
    // «Только порт»: the core's answer through the port, as the check has it.
    expect(
      checkWorked(checked(CheckRoute.none), vpn: false, started: start),
      isTrue,
    );
    // A check by the tunnel, its answer come in after a switch to «Только
    // порт»: it tells nothing of the port.
    for (final route in [
      CheckRoute.viaCore,
      CheckRoute.around,
      CheckRoute.tunnelBroken,
      CheckRoute.unconfirmed,
    ]) {
      expect(
        checkWorked(checked(route), vpn: false, started: start),
        isFalse,
        reason: route.name,
      );
    }
    // Nor a check of an earlier start, or of none.
    final later = start.add(const Duration(minutes: 1));
    expect(
      checkWorked(checked(CheckRoute.viaCore), vpn: true, started: later),
      isFalse,
    );
    expect(
      checkWorked(checked(CheckRoute.viaCore), vpn: true, started: null),
      isFalse,
    );
    // Never on a failure, in either mode.
    for (final vpn in [true, false]) {
      expect(
        checkWorked(
          checked(CheckRoute.viaCore, info: IpInfo.rejected()),
          vpn: vpn,
          started: start,
        ),
        isFalse,
      );
      expect(
        checkWorked(
          const NetworkDetectionState(isLoading: false, ipInfo: null),
          vpn: vpn,
          started: start,
        ),
        isFalse,
      );
    }
  });
}
