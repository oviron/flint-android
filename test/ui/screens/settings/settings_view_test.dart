import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';

void main() {
  testWidgets('the profile card shows the profile, its apps and rules', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      const SettingsView(),
      profile: testProfile,
      overrides: {
        effectiveAccessControlProvider: effectiveAccessControlProvider
            .overrideWith(
              (_) async => AccessControlProps(
                enable: true,
                mode: AccessControlMode.acceptSelected,
                acceptList: [for (var i = 0; i < 9; i++) 'app$i'],
              ),
            ),
      },
    );
    expect(find.text('Mobile.yaml'), findsOneWidget);
    expect(find.text('Updated 10 days ago'), findsOneWidget);
    expect(find.text('Selected · 9 changed'), findsOneWidget);
    expect(find.text('36 rules'), findsOneWidget);
    expect(find.text('0.2.7'), findsOneWidget);
  });

  testWidgets('without a profile the card offers to add one', (tester) async {
    await pumpSettings(tester, const SettingsView());
    expect(find.text('No profile selected'), findsOneWidget);
    expect(find.text('Add a profile'), findsOneWidget);
  });

  testWidgets('the background card shows while the exemption is missing', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      const SettingsView(),
      overrides: {
        batteryExemptionProvider: batteryExemptionProvider.overrideWithBuild(
          (_, _) => false,
        ),
      },
    );
    expect(
      find.textContaining(
        'Allow running in the background',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('the background card hides once Flint is exempt', (tester) async {
    await pumpSettings(tester, const SettingsView());
    expect(
      find.textContaining(
        'Allow running in the background',
        findRichText: true,
      ),
      findsNothing,
    );
  });

  testWidgets('«connect at boot» hides where the phone cannot say', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      const SettingsView(),
      overrides: {
        autoStartProvider: autoStartProvider.overrideWithBuild((_, _) => null),
      },
    );
    expect(find.text('Connect when the phone starts'), findsNothing);
    expect(find.text('Connect when Flint opens'), findsOneWidget);
  });

  testWidgets('«connect when Flint opens» is a switch on the page', (
    tester,
  ) async {
    final container = await pumpSettings(tester, const SettingsView());
    await tester.tap(find.text('Connect when Flint opens'));
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).autoRun, isTrue);
  });

  testWidgets('work mode reads VPN or port only and opens its page', (
    tester,
  ) async {
    final container = await pumpSettings(tester, const SettingsView());
    expect(find.text('VPN'), findsOneWidget);
    container
        .read(vpnSettingProvider.notifier)
        .update((s) => s.copyWith(enable: false));
    await tester.pumpAndSettle();
    expect(find.text('Port only'), findsOneWidget);

    await tester.tap(find.text('Work mode'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkModeView), findsOneWidget);
  });

  testWidgets('network rules read «Off» while switched off', (tester) async {
    await pumpSettings(tester, const SettingsView());
    expect(find.text('Network rules'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('the root is in Russian as in the design', (tester) async {
    await pumpSettings(
      tester,
      const SettingsView(),
      profile: testProfile,
      locale: const Locale('ru'),
    );
    for (final text in [
      'ПОДКЛЮЧЕНИЕ',
      'Режим работы',
      'Подключаться при открытии',
      'Плитка в шторке',
      'ВИД',
      'Оформление',
      'ДАННЫЕ',
      'Резервные копии',
      'WebDAV не привязан',
      'ПОМОЩЬ',
      'Диагностика',
      'О программе',
      'Расширенные',
      'Туннель, DNS, ядро, гео-базы, логи',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });
}
