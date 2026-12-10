import 'dart:io';
import 'dart:typed_data';

import 'package:flint/enum/enum.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/about.dart';
import 'package:flint/ui/screens/settings/advanced.dart';
import 'package:flint/ui/screens/settings/appearance.dart';
import 'package:flint/ui/screens/settings/backup.dart';
import 'package:flint/ui/screens/settings/behavior.dart';
import 'package:flint/ui/screens/settings/core.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/geodata.dart';
import 'package:flint/ui/screens/settings/global_rules.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flint/ui/screens/settings/sniffer.dart';
import 'package:flint/ui/screens/settings/tile.dart';
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsAction;
import 'package:flutter/services.dart' show FontLoader;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';
import '../../finders.dart';

class _FakeGlobalRules extends GlobalRules {
  final List<Rule> initial;
  final List<int> deleted;

  _FakeGlobalRules(this.initial, [List<int>? deleted])
    : deleted = deleted ?? [];

  @override
  Stream<List<Rule>> build() => Stream.value(initial);

  @override
  void delAll(Iterable<int> ruleIds) {
    deleted.addAll(ruleIds);
    value = [
      for (final r in value)
        if (!ruleIds.contains(r.id)) r,
    ];
  }

  @override
  void put(Rule rule) => value = [...value, rule];
}

Future<void> _typeAndSave(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  group('Appearance', () {
    testWidgets('theme mode is a segment', (tester) async {
      final container = await pumpSettings(tester, const AppearanceView());
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(container.read(themeSettingProvider).themeMode, ThemeMode.light);
    });

    testWidgets('«From wallpaper» clears the accent; a swatch sets it', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const AppearanceView());
      container
          .read(themeSettingProvider.notifier)
          .update((_) => defaultThemeProps);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(IskraSwitch).first);
      await tester.pumpAndSettle();
      expect(container.read(themeSettingProvider).primaryColor, isNull);

      final color = container.read(themeSettingProvider).primaryColors.first;
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Colour: ')).first);
      await tester.pumpAndSettle();
      expect(container.read(themeSettingProvider).primaryColor, color);
    });

    testWidgets('accents are called by their colours', (tester) async {
      const added = 0xFF1A73E8;
      final container = await pumpSettings(
        tester,
        const AppearanceView(),
        locale: const Locale('ru'),
      );
      container
          .read(themeSettingProvider.notifier)
          .update(
            (s) => s.copyWith(primaryColors: [...s.primaryColors, added]),
          );
      await tester.pumpAndSettle();
      for (final name in [
        'коричневый',
        'голубой',
        'жёлтый',
        'серый',
        'зелёный',
        'коралловый',
        'фиолетовый',
        // One of one's own may have a namesake.
        'синий #1A73E8',
      ]) {
        expect(find.bySemanticsLabel('Цвет: $name'), findsOneWidget);
      }
    });

    testWidgets('a custom text size shows its slider', (tester) async {
      await pumpSettings(tester, const AppearanceView());
      expect(find.byType(Slider), findsNothing);
      await tester.tap(find.text('Custom text size'));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('Now 100%'), findsOneWidget);
    });
  });

  group('Backups', () {
    testWidgets('unlinked WebDAV offers to link; strategy is a segment', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const BackupView());
      expect(find.text('Not linked'), findsOneWidget);
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingProvider).restoreStrategy,
        RestoreStrategy.override,
      );

      await tester.tap(find.text('Link'));
      await tester.pumpAndSettle();
      expect(find.text('WebDAV server'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an address like https://…'), findsOneWidget);
      expect(container.read(davSettingProvider), isNull);
    });

    testWidgets('moving from another build shows only when it is there', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        const BackupView(),
        overrides: {
          siblingBuildProvider: siblingBuildProvider.overrideWith(
            (_) async => 'Flint Dev',
          ),
        },
      );
      expect(find.text('Move over from another Flint build'), findsOneWidget);
      expect(find.text('From Flint Dev on this phone'), findsOneWidget);
    });
  });

  group('Advanced', () {
    testWidgets('the developer row appears only in developer mode', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const AdvancedView());
      expect(find.text('Developer'), findsNothing);
      expect(find.text('Stack mixed · MTU 1400'), findsOneWidget);
      expect(find.text('No rules'), findsOneWidget);
      container
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(developerMode: true));
      await tester.pumpAndSettle();
      expect(find.text('Developer'), findsOneWidget);
    });

    testWidgets('resetting all data asks first', (tester) async {
      await pumpSettings(tester, const AdvancedView());
      await tester.tap(find.text('Reset all data'));
      await tester.pumpAndSettle();
      expect(find.text('Reset all data?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });
  });

  group('About', () {
    testWidgets('seven taps on the version turn on developer mode', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const AboutView());
      expect(find.text('Version 0.2.7'), findsOneWidget);
      for (var i = 0; i < TapStreak.needed - 1; i++) {
        await tester.tap(find.text('Version 0.2.7'));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(container.read(appSettingProvider).developerMode, isFalse);
      await tester.tap(find.text('Version 0.2.7'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).developerMode, isTrue);
    });

    testWidgets('a build without updates says so', (tester) async {
      await pumpSettings(tester, const AboutView());
      expect(
        find.text('Updates are delivered to release builds'),
        findsOneWidget,
      );
    });

    testWidgets('the upstream line is a link a screen reader can follow', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSettings(tester, const AboutView());
      final line = find.textContaining('FlClash');
      await tester.scrollUntilVisible(line, 200);
      final data = tester.getSemantics(line).getSemanticsData();
      expect(data.flagsCollection.isLink, isTrue);
      expect(data.linkUrl, Uri.parse('https://github.com/chen08209/FlClash'));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      semantics.dispose();
    });
  });

  group('Core', () {
    testWidgets('a known User-Agent is a segment', (tester) async {
      final container = await pumpSettings(tester, const CoreView());
      await tester.tap(find.text('Verge'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).userAgent, vergeUserAgent);
      await tester.tap(find.text('Default'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).userAgent, isEmpty);
    });

    testWidgets('a custom User-Agent is typed in and trimmed', (tester) async {
      final container = await pumpSettings(tester, const CoreView());
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      await _typeAndSave(tester, '  MyClient/1.0 ');
      expect(container.read(appSettingProvider).userAgent, 'MyClient/1.0');
      expect(find.text('Custom: MyClient/1.0'), findsOneWidget);
      // Opened again, the editor starts from the saved value.
      await tester.tap(find.text('Edit the custom User-Agent'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'MyClient/1.0'), findsOneWidget);
    });

    testWidgets('a User-Agent with a line break is refused', (tester) async {
      final container = await pumpSettings(tester, const CoreView());
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      await _typeAndSave(tester, 'a\r\nX-Evil: 1');
      expect(container.read(appSettingProvider).userAgent, isEmpty);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('process lookup is a segment', (tester) async {
      final container = await pumpSettings(tester, const CoreView());
      await tester.tap(find.text('Always'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).findProcessMode,
        FindProcessMode.always,
      );
    });
  });

  group('Core version', () {
    testWidgets('the bundled core is in use and cannot be restored again', (
      tester,
    ) async {
      await pumpSettings(tester, const CoreVersionView());
      expect(find.text('Not running'), findsOneWidget);
      expect(find.text('v0.3.14-compat.2'), findsNWidgets(2));
      expect(find.text('In use'), findsOneWidget);
      expect(find.text('The bundled core is already chosen'), findsOneWidget);
    });

    testWidgets('a running core shows its state', (tester) async {
      await pumpSettings(
        tester,
        const CoreVersionView(),
        overrides: {
          runningCoreProvider: runningCoreProvider.overrideWith(
            (_) async =>
                const RunningCore(selectedDir: null, cores: ['bundled']),
          ),
        },
      );
      expect(find.text('Running'), findsOneWidget);
      expect(
        find.text('The chosen and the running core are the same.'),
        findsOneWidget,
      );
    });

    testWidgets('releases are looked up', (tester) async {
      await pumpSettings(
        tester,
        const CoreVersionView(),
        overrides: {
          libraryReleasesProvider(kLibMihomo): libraryReleasesProvider(
            kLibMihomo,
          ).overrideWith((_) => Future.error('offline')),
        },
      );
      expect(
        find.textContaining('offline', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('Site detection', () {
    testWidgets('says whose sniffer runs for the active profile', (
      tester,
    ) async {
      await pumpSettings(tester, const SnifferView(), profile: testProfile);
      expect(
        find.textContaining(
          'Mobile.yaml sets no site detection',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('«Replace» puts Flint\'s over the profile\'s', (tester) async {
      final container = await pumpSettings(
        tester,
        const SnifferView(),
        profile: testProfile,
        overrides: {
          profileSnifferProvider: profileSnifferProvider.overrideWith(
            (_) async => ProfileSniffer.on,
          ),
        },
      );
      expect(
        find.textContaining('and it runs', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Replace with this'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).sniffer.policy,
        SnifferPolicy.replace,
      );
      expect(
        find.textContaining('Flint replaces it', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a profile that switches it off is not said to run it', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        const SnifferView(),
        profile: testProfile,
        overrides: {
          profileSnifferProvider: profileSnifferProvider.overrideWith(
            (_) async => ProfileSniffer.off,
          ),
        },
      );
      expect(
        find.textContaining('Flint leaves it off', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a protocol switches off and its ports are edited', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const SnifferView());
      expect(find.text('Ports 80, 8080–8880 · rewrite the address'), findsOne);
      await tester.tap(find.byType(IskraSwitch).at(3));
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).sniffer.offProtocols, {
        'QUIC',
      });

      await tester.tap(find.text('TLS'));
      await tester.pumpAndSettle();
      await _typeAndSave(tester, 'https');
      expect(
        find.text('Use ports from 1 to 65535 or ranges like 8080-8880'),
        findsOneWidget,
      );
      await _typeAndSave(tester, '443, 9443');
      expect(
        container
            .read(patchClashConfigProvider)
            .sniffer
            .config
            .sniff['TLS']!
            .ports,
        ['443', '9443'],
      );
    });
  });

  group('Geo databases', () {
    // The test font draws every glyph a full em wide; the label is measured
    // in the app's own font.
    setUpAll(() async {
      final inter = FontLoader(IskraFonts.body)
        ..addFont(
          File(
            'assets/fonts/Inter-Variable.ttf',
          ).readAsBytes().then((b) => ByteData.sublistView(b)),
        );
      await inter.load();
    });

    for (final (locale, label) in [
      (const Locale('en'), 'Update the ones in use'),
      (const Locale('ru'), 'Обновить используемые'),
    ]) {
      testWidgets('the update button keeps its whole label on a narrow '
          'screen with large text (${locale.languageCode})', (tester) async {
        await pumpSettings(
          tester,
          const GeodataView(),
          locale: locale,
          size: const Size(360, 800),
          textScale: 1.3,
        );
        final text = find.descendant(
          of: find.widgetWithText(IskraButton, label),
          matching: find.text(label),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: text, matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('interval is a segment; databases say what they are for', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const GeodataView());
      expect(find.textContaining('Country by IP address'), findsOneWidget);
      expect(
        find.text(
          'Source: fastly.jsdelivr.net/gh/MetaCubeX/meta-rules-dat. '
          'Tap a database to change its address.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Daily'));
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingProvider).geoUpdateInterval,
        GeoUpdateInterval.daily,
      );
      expect(find.text('Update the ones in use'), findsOneWidget);
      // A row offers its file in place of a download.
      expect(
        findTooltip('Import ASN from a file', skipOffstage: false),
        findsOneWidget,
      );
    });
  });

  group('Rules for all profiles', () {
    testWidgets('empty, it explains itself and offers to add', (tester) async {
      await pumpSettings(tester, const GlobalRulesView());
      expect(find.text('No rules of your own'), findsOneWidget);
      expect(find.text('Add a rule'), findsOneWidget);
    });

    testWidgets('a rule is added in the same sheet as a profile override', (
      tester,
    ) async {
      await pumpSettings(tester, const GlobalRulesView());
      await tester.tap(find.text('Add a rule'));
      await tester.pumpAndSettle();
      expect(find.text('New rule'), findsOneWidget);
      // A rule of every profile goes around the VPN unless told otherwise.
      expect(find.textContaining('Bypass VPN'), findsWidgets);
    });

    testWidgets('undo brings a rule back before anything is deleted', (
      tester,
    ) async {
      const rule = Rule(id: 1, value: 'DOMAIN-SUFFIX,bank.example,DIRECT');
      final fake = _FakeGlobalRules([rule]);
      await pumpSettings(
        tester,
        const GlobalRulesView(),
        overrides: {
          globalRulesProvider: globalRulesProvider.overrideWith(() => fake),
        },
      );
      expect(find.text(rule.value), findsOneWidget);
      await tester.tap(findTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(find.text(rule.value), findsNothing);
      // Hidden only: the database keeps it and its profile links.
      expect(fake.deleted, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text(rule.value), findsOneWidget);
      expect(fake.deleted, isEmpty);
    });

    testWidgets('a pending delete survives leaving and coming back', (
      tester,
    ) async {
      const rule = Rule(id: 1, value: 'DOMAIN-SUFFIX,bank.example,DIRECT');
      final deleted = <int>[];
      await pumpSettings(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const GlobalRulesView(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        overrides: {
          // The page is left, so the provider is made anew on return.
          globalRulesProvider: globalRulesProvider.overrideWith(
            () => _FakeGlobalRules([rule], deleted),
          ),
        },
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(rule.value), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text(rule.value), findsOneWidget);
      expect(deleted, isEmpty);
    });

    testWidgets('several rules are picked and deleted together', (
      tester,
    ) async {
      const a = Rule(id: 1, value: 'DOMAIN,a.example,DIRECT');
      const b = Rule(id: 2, value: 'DOMAIN,b.example,DIRECT');
      const c = Rule(id: 3, value: 'DOMAIN,c.example,DIRECT');
      final fake = _FakeGlobalRules([a, b, c]);
      await pumpSettings(
        tester,
        const GlobalRulesView(),
        overrides: {
          globalRulesProvider: globalRulesProvider.overrideWith(() => fake),
        },
      );
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(find.text('Selected: 3'), findsOneWidget);
      await tester.tap(find.text(b.value));
      await tester.pumpAndSettle();
      expect(find.text('Selected: 2'), findsOneWidget);
      await tester.tap(findTooltip('Delete selected'));
      await tester.pumpAndSettle();
      expect(find.text('Delete 2 rules?'), findsOneWidget);
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(find.text(a.value), findsNothing);
      expect(find.text(b.value), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(fake.deleted.toSet(), {1, 3});
    });

    testWidgets('a rule is deleted once undo runs out', (tester) async {
      const rule = Rule(id: 1, value: 'DOMAIN-SUFFIX,bank.example,DIRECT');
      final fake = _FakeGlobalRules([rule]);
      await pumpSettings(
        tester,
        const GlobalRulesView(),
        overrides: {
          globalRulesProvider: globalRulesProvider.overrideWith(() => fake),
        },
      );
      await tester.tap(findTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(fake.deleted, [1]);
    });
  });

  testWidgets('scripts: empty, it says where scripts are turned on', (
    tester,
  ) async {
    await pumpSettings(tester, const ScriptsSettingsView());
    expect(find.text('No scripts'), findsOneWidget);
    expect(find.text('Add a script'), findsOneWidget);
  });

  testWidgets('behaviour switches are stored', (tester) async {
    final container = await pumpSettings(tester, const BehaviorView());
    await tester.tap(find.text('Hide from recents'));
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).hidden, isTrue);
  });

  testWidgets('logging: how much is a segment; file and logcat in a sheet', (
    tester,
  ) async {
    final container = await pumpSettings(tester, const LoggingView());
    await tester.tap(find.text('Everything').first);
    await tester.pumpAndSettle();
    expect(container.read(patchClashConfigProvider).logLevel, LogLevel.debug);

    await tester.tap(find.text('File and logcat level'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Errors').last);
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).fileLogLevel, LogLevel.error);
  });

  testWidgets('the tile collapses the shade by default', (tester) async {
    final container = await pumpSettings(tester, const TileView());
    await tester.tap(find.text('Collapse Quick Settings after tap'));
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).quickTileCollapsePanel, isFalse);
  });
}
