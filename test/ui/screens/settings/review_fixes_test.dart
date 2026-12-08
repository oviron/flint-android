import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/appearance.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/geodata.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:flint/views/logs.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';

class _FakeLibrary extends LibraryController {
  final resets = <String>[];

  @override
  Future<void> resetToBundled(String label, {required bool wasRunning}) async {
    resets.add(label);
  }
}

void main() {
  group('Logging', () {
    testWidgets('the core can be told to log nothing', (tester) async {
      final container = await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('Log nothing'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).logLevel,
        LogLevel.silent,
      );
    });

    testWidgets('logcat can be silenced too', (tester) async {
      final container = await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('File and logcat level'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nothing').first);
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).logcatLevel, LogLevel.silent);
    });

    testWidgets('«Open the logs» opens the logs', (tester) async {
      await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('Open the logs'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LogsView), findsOneWidget);
    });
  });

  group('geo databases', () {
    Future<String> ok(GeoItem _) async => '';

    test('one database does not postpone the others', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await updateGeoDatabases(container, [geoItems.last], fetch: ok);
      expect(container.read(appSettingProvider).lastGeoUpdate, isNull);
    });

    test('a full update moves the clock', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await updateGeoDatabases(container, geoItems, fetch: ok);
      expect(container.read(appSettingProvider).lastGeoUpdate, isNotNull);
    });

    test('a total failure does not', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final errors = await updateGeoDatabases(
        container,
        geoItems,
        fetch: (_) async => 'blocked',
      );
      expect(errors, hasLength(geoItems.length));
      expect(container.read(appSettingProvider).lastGeoUpdate, isNull);
    });
  });

  group('Work mode', () {
    testWidgets('a profile with its own logins shows those', (tester) async {
      await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {
          profileAuthenticationProvider: profileAuthenticationProvider
              .overrideWith((_) async => ['alice:s3cret']),
        },
      );
      expect(find.text('From the profile'), findsOneWidget);
      await tester.tap(find.text('Password'));
      await tester.pumpAndSettle();
      expect(find.text('alice'), findsOneWidget);
      expect(find.text('s3cret'), findsOneWidget);
    });

    testWidgets('without a local address the port is named alone', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      container.read(localIpProvider.notifier).value = '';
      await tester.pumpAndSettle();
      expect(find.text('Other devices can connect to 7890'), findsOneWidget);
    });
  });

  group('Core version', () {
    testWidgets('⋮ «Reset» asks once', (tester) async {
      final library = _FakeLibrary();
      await pumpSettings(
        tester,
        const CoreVersionView(),
        overrides: {
          activeLibraryDirsProvider: activeLibraryDirsProvider.overrideWith(
            (_) async => const {kLibMihomo: '/libs/mihomo-v0.3.15'},
          ),
          libraryControllerProvider: libraryControllerProvider.overrideWith(
            () => library,
          ),
        },
      );
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(find.text('Switch core version'), findsNothing);
      expect(library.resets, [kLibMihomo]);
    });

    testWidgets('no releases say so instead of an empty card', (tester) async {
      await pumpSettings(tester, const CoreVersionView());
      expect(
        find.text('No other versions for this phone yet.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('connecting at boot says it also follows an update', (
    tester,
  ) async {
    await pumpSettings(tester, const SettingsView());
    expect(find.text('And after Flint updates'), findsOneWidget);
  });

  testWidgets('accent swatches can be tapped by TalkBack', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSettings(tester, const AppearanceView());
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^Colour #')).first,
    );
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('an added colour can be removed alone', (tester) async {
    final container = await pumpSettings(tester, const AppearanceView());
    const custom = 0xFF123456;
    container
        .read(themeSettingProvider.notifier)
        .update(
          (s) => s.copyWith(
            primaryColor: custom,
            primaryColors: [...defaultPrimaryColors, custom],
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove this colour'));
    await tester.pumpAndSettle();
    final theme = container.read(themeSettingProvider);
    expect(theme.primaryColors, defaultPrimaryColors);
    expect(theme.primaryColor, defaultPrimaryColor);
    expect(find.text('Remove this colour'), findsNothing);
  });
}
