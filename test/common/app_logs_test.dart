import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // «[APP] checkIp res: …» is debugging, not something to act on.
  test('only warnings and errors of the app reach the Logs screen', () {
    expect(showsInAppLogs(LogLevel.debug), isFalse);
    expect(showsInAppLogs(LogLevel.info), isFalse);
    expect(showsInAppLogs(LogLevel.warning), isTrue);
    expect(showsInAppLogs(LogLevel.error), isTrue);
  });
}
