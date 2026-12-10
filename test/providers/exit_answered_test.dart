import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const info = IpInfo(ip: '203.0.113.7', countryCode: 'NL');

  test('an answer through what runs says the exit is up', () {
    for (final route in [
      CheckRoute.none,
      CheckRoute.viaCore,
      CheckRoute.direct,
      CheckRoute.unconfirmed,
    ]) {
      expect(
        exitAnswered(checkedIp(Result.success(info), route: route)),
        isTrue,
        reason: '$route',
      );
    }
  });

  test('no answer, a check under way or a dead tunnel do not', () {
    expect(exitAnswered(checkedIp(Result.success(null))), isFalse);
    expect(exitAnswered(checkedIp(Result.error('timeout'))), isFalse);
    expect(exitAnswered(checkedIp(Result.error(checkIpBusy))), isFalse);
    expect(
      exitAnswered(
        checkedIp(Result.success(info), route: CheckRoute.tunnelBroken),
      ),
      isFalse,
    );
    expect(
      exitAnswered(const NetworkDetectionState(isLoading: true, ipInfo: null)),
      isFalse,
    );
  });
}
