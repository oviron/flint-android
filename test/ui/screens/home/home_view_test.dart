import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/update/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import 'home_host.dart';
import '../../finders.dart';
import 'home_fakes.dart';

void main() {
  testWidgets('off: the button, the server card and the profile row', (
    tester,
  ) async {
    await pumpHome(tester, const HomeView(), overrides: homeOverrides());
    expect(find.text('Flint'), findsOneWidget);
    expect(findTooltip('Диагностика'), findsOneWidget);
    expect(powerOf(tester).state, PowerState.off);
    expect(find.text('Отключено'), findsOneWidget);
    expect(find.text('Нажмите, чтобы подключиться'), findsOneWidget);
    expect(find.text('qde-xhttp-2053'), findsOneWidget);
    expect(text('VPN'), findsWidgets);
    expect(text('Mobile.yaml'), findsOneWidget);
    expect(text('обновлён 10 дней назад'), findsOneWidget);
    // Gone from Home: the speed tiles, the mode segment, «Ещё».
    expect(find.text('Ещё'), findsNothing);
    expect(text('↓'), findsNothing);
  });

  testWidgets('on: connected, the timer, the check and the IP line', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(runTime: 14000, detection: verifiedCheck),
    );
    expect(powerOf(tester).state, PowerState.on);
    expect(find.text('Подключено'), findsOneWidget);
    expect(find.text('00:00:14'), findsOneWidget);
    expect(text('Проверено через VPN'), findsOneWidget);
    expect(text('45.142.164.71'), findsOneWidget);
    expect(text('↓\u00a00\u00a0Б/с'), findsOneWidget);
    // «По правилам» is the usual mode and gets no chip.
    expect(find.text('По правилам'), findsNothing);
  });

  for (final (route, word, hint) in [
    (CheckRoute.around, 'Подключено', 'Ответ пришёл мимо VPN'),
    (CheckRoute.tunnelBroken, 'Туннель не пропускает трафик', null),
  ]) {
    testWidgets('on: an answer that did not pass the core (${route.name})', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(
          runTime: 14000,
          detection: NetworkDetectionState(
            isLoading: false,
            ipInfo: const IpInfo(ip: '203.0.113.9', countryCode: 'RU'),
            route: route,
          ),
        ),
      );
      expect(find.text(word), findsOneWidget);
      expect(text('Проверено через VPN'), findsNothing);
      if (hint != null) expect(text(hint), findsOneWidget);
    });
  }

  testWidgets('an update shows as a card that can wait', (tester) async {
    final update = FakeUpdate(
      const UpdateState(enabled: true, latest: testRelease),
    );
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(update: update),
    );
    expect(text('0.2.0'), findsWidgets);
    expect(text('50 МБ'), findsOneWidget);
    await tester.tap(find.text('Позже'));
    await tester.pump();
    expect(update.dismissed, isTrue);
    expect(text('50 МБ'), findsNothing);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('Home fits 360 dp, text x$scale', (tester) async {
      await pumpHome(
        tester,
        const HomeView(),
        size: const Size(360, 640),
        textScale: scale,
        overrides: homeOverrides(
          runTime: 14000,
          detection: verifiedCheck,
          now: const NetworkRulesNow(
            enabled: true,
            snapshot: NetworkSnapshot.wifi(ssid: 'AZATOTH HOME'),
            decision: NetworkDecision.stop,
            manualOverride: NetworkManualOverride.vpnOn,
          ),
        ),
      );
      // The profile row can be brought above the bottom edge.
      await tester.ensureVisible(find.byType(ProfileRow));
      await tester.pump();
      expect(tester.getBottomLeft(find.byType(ProfileRow)).dy, lessThan(641));
    });
  }

  testWidgets('a screen reader gets the controls one by one', (tester) async {
    await pumpHome(
      tester,
      asTab(const HomeView()),
      overrides: homeOverrides(runTime: 14000, detection: verifiedCheck),
    );
    expect(
      pressables().keys,
      containsAll([
        'Диагностика',
        'Отключить',
        startsWith('Открыть диагностику'),
        contains('qde-xhttp-2053'),
        startsWith('Mobile.yaml'),
      ]),
    );
  });

  testWidgets('so it does during onboarding', (tester) async {
    await pumpHome(
      tester,
      asTab(const HomeView()),
      overrides: homeOverrides(profiles: const []),
    );
    expect(pressables()['Диагностика'], const Size(48, 48));
  });

  testWidgets('the age of the profile goes on while Home is open', (
    tester,
  ) async {
    final clock = SetClock(mobile.lastUpdateDate!);
    final container = await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(clock: () => clock),
    );
    expect(text('обновлён только что'), findsOneWidget);
    clock.time = clock.time.add(const Duration(minutes: 3, seconds: 5));
    await tester.pump(Clock.step);
    expect(text('обновлён 3 минуты назад'), findsOneWidget);

    // The profiles sheet goes by the same clock.
    await tester.tap(find.byType(ProfileRow));
    await tester.pump(const Duration(seconds: 1));
    expect(text('Обновлён 3 минуты назад'), findsNWidgets(2));
    clock.time = clock.time.add(const Duration(minutes: 1));
    await tester.pump(Clock.step);
    expect(text('бновлён 4 минуты назад'), findsNWidgets(3));

    // In the background it stands; back on screen it is right at once.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    clock.time = clock.time.add(const Duration(hours: 2));
    await tester.pump(Clock.step * 3);
    expect(text('бновлён 4 минуты назад'), findsNWidgets(3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(text('бновлён 2 часа назад'), findsNWidgets(3));

    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });

  testWidgets('no update card while updates are off', (tester) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        update: FakeUpdate(
          const UpdateState(enabled: false, latest: testRelease),
        ),
      ),
    );
    expect(text('50 МБ'), findsNothing);
    expect(find.text('Позже'), findsNothing);
  });

  testWidgets('a rule on mobile data shows the mobile icon', (tester) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        now: const NetworkRulesNow(
          enabled: true,
          snapshot: NetworkSnapshot.cellular(),
          decision: NetworkDecision.stop,
        ),
      ),
    );
    final line = tester.widget<ReasonLine>(find.byType(ReasonLine));
    expect(line.icon, IskraIcons.cellular);
    expect(line.strong, 'мобильная сеть');
  });

  testWidgets('an update in progress shows its percent and cannot wait', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        update: FakeUpdate(
          const UpdateState(
            enabled: true,
            stage: UpdateStage.downloading,
            latest: testRelease,
            downloadReceived: 26214400,
            downloadTotal: 52428800,
          ),
        ),
      ),
    );
    expect(text('50%'), findsOneWidget);
    final later = tester.widget<IskraButton>(
      find.widgetWithText(IskraButton, 'Позже'),
    );
    expect(later.onPressed, isNull);
  });

  testWidgets('the IP line opens Diagnostics, which checks the IP', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(runTime: 14000, detection: verifiedCheck),
    );
    expect(
      find.bySemanticsLabel(RegExp('Открыть диагностику')),
      findsOneWidget,
    );
    // The node's last latency is not the check's: no number by the check.
    expect(text('Проверено через VPN ·'), findsNothing);
  });

  // Every control on Home can be hit with a finger and is named for a
  // screen reader, off and connected.
  for (final runTime in const [null, 125]) {
    testWidgets('Home meets the tap target guidelines, runTime $runTime', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(
          runTime: runTime,
          detection: runTime == null ? null : verifiedCheck,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
