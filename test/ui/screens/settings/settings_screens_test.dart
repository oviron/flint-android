import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/providers/applied_port_auth.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/appearance.dart';
import 'package:flint/ui/screens/settings/backup.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/geodata.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/widgets.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';
import '../../finders.dart';
import 'settings_fakes.dart';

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
      final diag = tester.widget<DiagnosticsView>(find.byType(DiagnosticsView));
      expect(diag.initialSegment, DiagSegment.logs);
    });
  });

  group('geo databases', () {
    test('the core\'s answer is what the page says', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await runGeoUpdate(container, update: () async => ''), '');
      expect(
        await runGeoUpdate(container, update: () async => 'blocked'),
        'blocked',
      );
      expect(
        await runGeoUpdate(container, update: () async => throw 'gone'),
        'gone',
      );
      expect(container.read(isUpdatingProvider(geoUpdatingKey)), isFalse);
    });
  });

  group('Work mode', () {
    testWidgets('a profile with its own logins shows those', (tester) async {
      await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {
          appliedPortAuthProvider: appliedPortAuthProvider.overrideWithBuild(
            (_, _) => ['alice:s3cret'],
          ),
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
      final library = FakeLibrary();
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
      await tester.tap(findTooltip('More'));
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
      find.bySemanticsLabel(RegExp(r'^Colour: ')).first,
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

  group('Port logins and list editors', () {
    test('the port logins are those the core accepted', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final auth = container.read(appliedPortAuthProvider.notifier);
      expect(container.read(appliedPortAuthProvider), isNull);
      auth.publish(const {
        'mixed-port': 7890,
        'authentication': ['alice:a'],
      }, accepted: true);
      expect(container.read(appliedPortAuthProvider), ['alice:a']);
      // A refused config is not shown, and the last one is gone with it.
      auth.publish(const {
        'authentication': ['bob:b'],
      }, accepted: false);
      expect(container.read(appliedPortAuthProvider), isNull);
      auth.publish(const {'mixed-port': 7890}, accepted: true);
      expect(container.read(appliedPortAuthProvider), isEmpty);
      // No profile yet: the core runs no port, and its logins say nothing
      // of those the port will take.
      auth.publish(const <String, dynamic>{}, accepted: true);
      expect(container.read(appliedPortAuthProvider), isNull);
      expect(isFlintAuthentication(['fl-clash:x'], 'fl-clash'), isTrue);
      expect(
        isFlintAuthentication(['fl-clash:x', 'bob:y'], 'fl-clash'),
        isFalse,
      );
    });

    testWidgets('the page follows a config the core accepts later', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.text('After connecting'), findsOneWidget);
      container.read(appliedPortAuthProvider.notifier).publish(const {
        'mixed-port': 7890,
        'authentication': ['alice:a'],
      }, accepted: true);
      await tester.pumpAndSettle();
      expect(find.text('From the profile'), findsOneWidget);
    });

    testWidgets('a port refused while «Только порт» runs is said here', (
      tester,
    ) async {
      final container = await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {isStartProvider: isStartProvider.overrideWithValue(true)},
      );
      final config = container.read(patchClashConfigProvider.notifier);
      config.update((c) => c.copyWith(mixedPort: 7890));
      config.update((c) => c.copyWith(mixedPort: 7891));
      container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
      await tester.pump();
      expect(
        find.text('Port 7891 is taken by another program'),
        findsOneWidget,
      );
      // The row shows the port that runs, not the one refused.
      expect(find.text('7890'), findsWidgets);
      expect(find.text('7891'), findsNothing);
    });

    testWidgets('a port refused with Flint off is said here too', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      final config = container.read(patchClashConfigProvider.notifier);
      config.update((c) => c.copyWith(mixedPort: 7890));
      config.update((c) => c.copyWith(mixedPort: 7891));
      container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
      await tester.pump();
      expect(
        find.text('Port 7891 is taken by another program'),
        findsOneWidget,
      );
    });

    testWidgets('before the first connection the logins are not guessed', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.text('After connecting'), findsOneWidget);
      // The core's config without a profile opens no port: not «Not needed».
      container
          .read(appliedPortAuthProvider.notifier)
          .publish(const <String, dynamic>{}, accepted: true);
      await tester.pumpAndSettle();
      expect(find.text('After connecting'), findsOneWidget);
      expect(find.text('Not needed'), findsNothing);
    });

    testWidgets('Flint\'s own login reads as set', (tester) async {
      await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {
          appliedPortAuthProvider: appliedPortAuthProvider.overrideWithBuild(
            (_, _) => ['flint:abc', 'fl-clash:abc'],
          ),
        },
      );
      expect(find.text('Set'), findsOneWidget);
    });

    test('a download in flight is not started twice', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final gate = Completer<String>();
      var calls = 0;
      Future<String> slow() {
        calls++;
        return gate.future;
      }

      final first = runGeoUpdate(container, update: slow);
      // Time for an unwatched auto-dispose provider to go away.
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(await runGeoUpdate(container, update: slow), isNull);
      expect(calls, 1);
      gate.complete('');
      expect(await first, '');
      expect(container.read(isUpdatingProvider(geoUpdatingKey)), isFalse);
    });

    testWidgets('a nested list brings back its default', (tester) async {
      final writes = <List<String>>[];
      await pumpSettings(
        tester,
        SetListEditorPage(
          title: 'list',
          items: const ['mine'],
          onChanged: writes.add,
          addLabel: 'Add',
          fieldLabel: 'Value',
          resetTo: const ['default'],
        ),
      );
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(writes.last, ['default']);
      expect(find.text('default'), findsOneWidget);
    });

    testWidgets('hosts keep several values and lose only the removed one', (
      tester,
    ) async {
      final writes = <Map<String, String>>[];
      await pumpSettings(
        tester,
        SetMapEditorPage(
          title: 'hosts',
          map: const {'a.example': '1.1.1.1'},
          onChanged: writes.add,
          addLabel: 'Add',
          keyLabel: 'Key',
          valueLabel: 'Value',
        ),
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'b.example');
      await tester.enterText(find.byType(TextField).at(1), '2.2.2.2, 3.3.3.3');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(writes.last, {
        'a.example': '1.1.1.1',
        'b.example': '2.2.2.2,3.3.3.3',
      });
      await tester.tap(findTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(writes.last, {'b.example': '2.2.2.2,3.3.3.3'});
    });
  });

  testWidgets('a linked WebDAV shows when the last backup was made', (
    tester,
  ) async {
    final container = await pumpSettings(
      tester,
      const BackupView(),
      overrides: {
        davLastBackupProvider: davLastBackupProvider.overrideWith(
          (_) async => DateTime.now().subtract(const Duration(days: 2)),
        ),
      },
    );
    container.read(davSettingProvider.notifier).value = const DAVProps(
      uri: 'https://dav.example',
      user: 'me',
      password: 'p',
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Last backup: 2 days ago'), findsOneWidget);
    // Let the connection check of the made-up server time out.
    await tester.pump(const Duration(minutes: 2));
  });
}
