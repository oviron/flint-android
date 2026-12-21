import 'package:flint/manager/core_manager.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Listener bind conflict detection', () {
    test('matches Concord and mihomo mixed/DNS bind conflicts', () {
      const concordMixed =
          'Start Mixed(http+socks) server error: listen 127.0.0.1:7890: Address already in use (os error 98)';
      const concordDns =
          'Start DNS server error: Address already in use (os error 98)';
      const mihomoMixed =
          'Start Mixed(http+socks) server error: listen tcp 127.0.0.1:7890: bind: address already in use';
      const ipv6Mixed =
          'Start Mixed(http+socks) server error: listen [::1]:7890: Address already in use (os error 98)';

      expect(isListenerBindConflict(concordMixed), isTrue);
      expect(isListenerBindConflict(concordDns), isTrue);
      expect(isListenerBindConflict(mihomoMixed), isTrue);
      expect(isListenerBindConflict(ipv6Mixed), isTrue);
      expect(mixedPortFromBindConflict(concordMixed), 7890);
      expect(mixedPortFromBindConflict(mihomoMixed), 7890);
      expect(mixedPortFromBindConflict(ipv6Mixed), 7890);
      expect(mixedPortFromBindConflict(concordDns), isNull);
    });

    test('ignores unrelated errors', () {
      expect(
        isListenerBindConflict('initial rule provider error: 404'),
        isFalse,
      );
      expect(mixedPortFromBindConflict('dial tcp 1.2.3.4:443 refused'), isNull);
    });
  });
}
