import 'package:flint/common/constant.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/behavior.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(
    WidgetTester tester, {
    required bool supported,
    required bool allowed,
    bool on = true,
  }) async {
    final c = await pumpSettings(
      tester,
      const BehaviorView(),
      overrides: {
        liveUpdateStateProvider: liveUpdateStateProvider.overrideWithBuild(
          (_, _) => (supported: supported, allowed: allowed),
        ),
      },
    );
    c
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(liveUpdate: on));
    await tester.pumpAndSettle();
  }

  testWidgets('the row is hidden where live updates do not exist', (
    tester,
  ) async {
    await pump(tester, supported: false, allowed: false);
    expect(find.text('Live update'), findsNothing);
    expect(find.textContaining('off for Flint'), findsNothing);
  });

  testWidgets('the row shows with no note when the system allows it', (
    tester,
  ) async {
    await pump(tester, supported: true, allowed: true);
    expect(find.text('Live update'), findsOneWidget);
    expect(find.textContaining('off for Flint'), findsNothing);
  });

  testWidgets('no note while the app switch is off', (tester) async {
    await pump(tester, supported: true, allowed: false, on: false);
    expect(find.text('Live update'), findsOneWidget);
    expect(find.textContaining('off for Flint'), findsNothing);
  });

  testWidgets('the note shows when the system has it off', (tester) async {
    await pump(tester, supported: true, allowed: false);
    expect(find.text('Live update'), findsOneWidget);
    expect(find.textContaining('off for Flint'), findsOneWidget);
  });

  group('the plugin calls', () {
    const channel = MethodChannel('$packageName/app');
    late Object? Function(MethodCall) answer;

    setUp(() {
      App();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => answer(call));
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('state is read from the map', () async {
      answer = (_) => {'supported': true, 'allowed': false};
      final s = await App().getLiveUpdateState();
      expect((s.supported, s.allowed), (true, false));
    });

    test('a missing or failed call is unsupported', () async {
      answer = (_) => null;
      expect((await App().getLiveUpdateState()).supported, false);
      answer = (_) => throw PlatformException(code: 'x');
      expect((await App().getLiveUpdateState()).supported, false);
      expect(await App().openLiveUpdateSettings(), false);
    });
  });
}
