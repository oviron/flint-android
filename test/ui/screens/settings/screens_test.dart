import 'package:flint/enum/enum.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/about.dart';
import 'package:flint/ui/screens/settings/advanced.dart';
import 'package:flint/ui/screens/settings/appearance.dart';
import 'package:flint/ui/screens/settings/backup.dart';
import 'package:flint/ui/screens/settings/behavior.dart';
import 'package:flint/ui/screens/settings/core.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/developer.dart';
import 'package:flint/ui/screens/settings/dns.dart';
import 'package:flint/ui/screens/settings/geodata.dart';
import 'package:flint/ui/screens/settings/global_rules.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/net_rules.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/sniffer.dart';
import 'package:flint/ui/screens/settings/tile.dart';
import 'package:flint/ui/screens/settings/tunnel.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';

// Every settings screen with its Russian title, as in the design.
final _screens = <String, (Widget, String)>{
  'settings': (const SettingsView(), 'Настройки'),
  'work-mode': (const WorkModeView(), 'Режим работы'),
  'net-rules': (const NetRulesView(), 'Правила по сети'),
  'appearance': (const AppearanceView(), 'Оформление'),
  'backup': (const BackupView(), 'Резервные копии'),
  'advanced': (const AdvancedView(), 'Расширенные'),
  'tunnel': (const TunnelView(), 'Туннель'),
  'dns': (const DnsView(), 'DNS'),
  'dns-keys': (const DnsKeysView(), 'Что перекрывать'),
  'dns-more': (const DnsMoreView(), 'Дополнительно'),
  'sniffer': (const SnifferView(), 'Распознавание сайтов'),
  'sniffer-more': (const SnifferMoreView(), 'Точнее'),
  'core': (const CoreView(), 'Ядро'),
  'core-version': (const CoreVersionView(), 'Версия ядра'),
  'geodata': (const GeodataView(), 'Гео-базы'),
  'global-rules': (const GlobalRulesView(), 'Правила для всех профилей'),
  'scripts': (const ScriptsSettingsView(), 'Скрипты'),
  'behavior': (const BehaviorView(), 'Поведение'),
  'logging': (const LoggingView(), 'Логирование'),
  'about': (const AboutView(), 'О программе'),
  'developer': (const DeveloperView(), 'Разработчик'),
  'tile': (const TileView(), 'Плитка в шторке'),
};

void main() {
  for (final MapEntry(key: id, value: (screen, title)) in _screens.entries) {
    testWidgets('$id builds in Russian with its title', (tester) async {
      await pumpSettings(
        tester,
        screen,
        profile: testProfile,
        locale: const Locale('ru'),
      );
      expect(find.text(title), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$id builds in English without a profile', (tester) async {
      await pumpSettings(tester, screen);
      expect(tester.takeException(), isNull);
    });
  }

  for (final id in const [
    'geodata',
    'net-rules',
    'global-rules',
    'work-mode',
  ]) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('$id fits 360 dp, text x$scale', (tester) async {
        await pumpSettings(
          tester,
          _screens[id]!.$1,
          profile: testProfile,
          locale: const Locale('ru'),
          size: const Size(360, 1600),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('no interval of the geo update is cut', (tester) async {
    await pumpSettings(
      tester,
      const GeodataView(),
      locale: const Locale('ru'),
      size: const Size(360, 1600),
    );
    final bar = tester.getRect(find.byType(IskraSegmented<GeoUpdateInterval>));
    for (final label in ['Выкл', 'Каждый день', 'Раз в 3 дня', 'Неделя']) {
      final text = tester.renderObject<RenderParagraph>(find.text(label));
      expect(text.didExceedMaxLines, isFalse, reason: label);
      expect(bar.contains(tester.getCenter(find.text(label))), isTrue);
    }
  });
}
