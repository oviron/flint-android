import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an IP check is logged by how it ended, not by what it found', () {
    const info = IpInfo(ip: '203.0.113.7', countryCode: 'NL');
    final outcomes = {
      checkIpOutcome(Result.success(info)): 'ok',
      checkIpOutcome(Result.success(IpInfo.rejected())): 'blocked',
      checkIpOutcome(
        const Result<IpInfo?>(
          data: null,
          type: ResultType.success,
          message: '',
        ),
      ): 'no answer',
      checkIpOutcome(Result.error(checkIpBusy)): 'busy',
      checkIpOutcome(Result.error('203.0.113.7 timed out')): 'failed',
      checkIpOutcome(Result.success(info), route: CheckRoute.viaCore):
          'ok via tunnel',
      checkIpOutcome(Result.success(info), route: CheckRoute.tunnelBroken):
          'tunnel passes no traffic',
      checkIpOutcome(Result.success(info), route: CheckRoute.around):
          'answered outside VPN',
      checkIpOutcome(Result.success(info), route: CheckRoute.unconfirmed):
          'answered, route not confirmed',
    };
    for (final MapEntry(key: logged, value: expected) in outcomes.entries) {
      expect(logged, expected);
      expect(logged, isNot(contains('203.0.113.7')));
      expect(logged, isNot(contains('NL')));
    }
  });
}
