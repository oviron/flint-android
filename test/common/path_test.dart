import 'package:flint/common/path.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // One test: the app keeps one AppPath, which keeps a directory once found,
  // so a failure can only be seen before the first success.
  test('a path_provider failure reaches the caller instead of hanging, and '
      'is retried on the next call', () async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'unavailable'),
    );
    await expectLater(
      AppPath().databasePath.timeout(const Duration(seconds: 5)),
      throwsA(isA<PlatformException>()),
    );

    messenger.setMockMethodCallHandler(channel, (call) async => '/data/app');
    expect(await AppPath().databasePath, '/data/app/database.sqlite');
  });
}
