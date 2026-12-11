import 'package:flint/enum/enum.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/home/server_sheet.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';
import 'home_fakes.dart';

void main() {
  testWidgets('a tunnel that passes nothing: the card, the dot by the word', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        runTime: 41000,
        detection: const NetworkDetectionState(
          isLoading: false,
          ipInfo: IpInfo(ip: '203.0.113.9', countryCode: 'RU'),
          route: CheckRoute.tunnelBroken,
        ),
      ),
    );
    // As «Нет интернета»: what failed, with «Повторить» and «Диагностика».
    expect(find.text('Интернет через VPN не работает'), findsOneWidget);
    expect(
      find.text(
        'Ядро достучалось до qde-xhttp-2053, но трафик телефона не проходит '
        'через туннель.',
      ),
      findsOneWidget,
    );
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.text('Диагностика'), findsOneWidget);
    // The word wraps; the dot stays beside its first line.
    final word = tester.getRect(find.text('Туннель не пропускает трафик'));
    final dot = tester.getRect(
      find.descendant(
        of: find.byType(StatusBlock),
        matching: find.byType(IskraDot),
      ),
    );
    expect(word.height, greaterThan(40));
    expect(dot.center.dy, closeTo(word.top + 13, 2));
    expect(word.left - dot.right, closeTo(10, 1));
  });

  testWidgets('a port another program holds is said, with a way to change it', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(vpn: const VpnProps(enable: false)),
        portTakenProvider.overrideWithBuild((_, _) => 7890),
      ],
    );
    expect(find.text('Порт 7890 занят другой программой'), findsOneWidget);
    expect(find.text('Сменить порт'), findsOneWidget);
  });

  testWidgets('Home tries a reported port again while it shows it', (
    tester,
  ) async {
    final taken = CountingPortTaken(7891);
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(vpn: const VpnProps(enable: false)),
        portTakenProvider.overrideWith(() => taken),
      ],
    );
    expect(find.text('Порт 7891 занят другой программой'), findsOneWidget);
    // Once as it shows, then every 15 s.
    expect(taken.rechecks, 1);
    await tester.pump(const Duration(seconds: 15));
    expect(taken.rechecks, 2);
    // In the background nobody reads it: no tries.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 60));
    expect(taken.rechecks, 2);
    // Back in the app.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(taken.rechecks, 3);
    // Found free: the card goes, and with it the tries.
    taken.set(null);
    await tester.pump();
    expect(find.text('Порт 7891 занят другой программой'), findsNothing);
    await tester.pump(const Duration(seconds: 30));
    expect(taken.rechecks, 3);
  });

  testWidgets('a port refused while «Только порт» runs is said on Home', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(runTime: 14000, vpn: const VpnProps(enable: false)),
        portTakenProvider.overrideWithBuild((_, _) => 7891),
      ],
    );
    expect(find.text('Порт 7891 занят другой программой'), findsOneWidget);
  });

  testWidgets('rule-off: why the VPN is off and what the button does', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        now: const NetworkRulesNow(
          enabled: true,
          snapshot: NetworkSnapshot.wifi(ssid: 'AZATOTH HOME'),
          decision: NetworkDecision.stop,
        ),
      ),
    );
    expect(text('Выключен правилом по сети: '), findsOneWidget);
    expect(text('Wi‑Fi AZATOTH HOME'), findsOneWidget);
    expect(find.text('Нажмите, чтобы включить до смены сети'), findsOneWidget);
    expect(powerOf(tester).semanticLabel, 'Включить вручную до смены сети');
  });

  testWidgets('manual override: «Вернуть автоматику» resumes the rules', (
    tester,
  ) async {
    final status = FakeRuleStatus();
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        runTime: 1000,
        detection: verifiedCheck,
        ruleStatus: status,
        now: const NetworkRulesNow(
          enabled: true,
          snapshot: NetworkSnapshot.wifi(ssid: 'AZATOTH HOME'),
          decision: NetworkDecision.stop,
          manualOverride: NetworkManualOverride.vpnOn,
        ),
      ),
    );
    expect(text('Вручную до смены сети'), findsOneWidget);
    // What is not shown takes no room between the two.
    expect(
      tester.getTopLeft(find.byType(ServerCard)).dy -
          tester
              .getBottomLeft(
                find.widgetWithText(IskraButton, 'Вернуть автоматику'),
              )
              .dy,
      IskraSpace.s3,
    );
    expect(text('VPN включён вопреки правилу для '), findsOneWidget);
    await tester.tap(find.text('Вернуть автоматику'));
    await tester.pump();
    expect(status.resumed, isTrue);
  });

  testWidgets('check failed: no «Подключено», a card with its actions', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(runTime: 41000, detection: failedCheck),
    );
    expect(find.text('Подключено'), findsNothing);
    expect(find.text('Нет интернета'), findsOneWidget);
    expect(find.text('Туннель включён · 00:00:41'), findsOneWidget);
    expect(find.text('Интернет через VPN не работает'), findsOneWidget);
    expect(find.text('Сервер qde-xhttp-2053 не ответил.'), findsOneWidget);
    // The card speaks of this check, not of an older latency.
    expect(find.text('таймаут'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.text('Диагностика'), findsOneWidget);
  });

  // Before: a profile whose default route is REJECT (a list of what may go
  // through the VPN) read as «Нет интернета» with the tunnel working.
  final rejected = NetworkDetectionState(
    isLoading: false,
    ipInfo: IpInfo.rejected(),
    route: CheckRoute.viaCore,
  );

  testWidgets('a check the rules block, with the server answering', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(runTime: 41000, detection: rejected),
        homeServerLatencyProvider.overrideWithValue(const IskraLatency.ms(142)),
      ],
    );
    expect(find.text('Подключено'), findsOneWidget);
    expect(find.text('Проверку закрывают правила профиля'), findsOneWidget);
    expect(find.text('Нет интернета'), findsNothing);
    expect(find.text('Проверено через VPN'), findsNothing);
  });

  testWidgets('a check the rules block, with the server silent', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(runTime: 41000, detection: rejected),
        homeServerLatencyProvider.overrideWithValue(
          const IskraLatency.timeout(),
        ),
      ],
    );
    expect(find.text('Подключено'), findsNothing);
    expect(find.text('Нет интернета'), findsOneWidget);
    expect(find.text('Интернет через VPN не работает'), findsOneWidget);
    expect(find.text('Сервер qde-xhttp-2053 не ответил.'), findsOneWidget);
  });

  testWidgets('core error: the reason, restart, back to built-in', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(),
        activeLibraryDirsProvider.overrideWith(
          (ref) async => {'mihomo': '/data/libs/mihomo-v0.3.14-compat.2'},
        ),
      ],
    );
    container
        .read(coreFailureProvider.notifier)
        .report('unknown key tun.stack');
    await tester.pump();
    await tester.pump();
    expect(find.text('Ядро не запустилось'), findsOneWidget);
    expect(text('unknown key tun.stack'), findsOneWidget);
    expect(text('Сейчас ядро v0.3.14-compat.2 (скачанное).'), findsOneWidget);
    expect(find.text('Перезапустить'), findsOneWidget);
    expect(find.text('Вернуть встроенное'), findsOneWidget);
    expect(powerOf(tester).state, PowerState.off);
    expect(find.text('Нажмите, чтобы подключиться'), findsOneWidget);
    // Picking a server changes nothing while the core is down.
    expect(find.byType(ServerCard), findsNothing);
    expect(text('Mobile.yaml'), findsOneWidget);
  });

  testWidgets('core error: the power button starts it all again', (
    tester,
  ) async {
    final control = HeldControl();
    final container = await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(),
        tunnelControlProvider.overrideWithValue(control),
      ],
    );
    container.read(coreFailureProvider.notifier).report('gone');
    await tester.pump();
    for (var i = 1; i <= 2; i++) {
      await tester.tap(find.byType(PowerButton));
      await tester.pump();
      expect(control.starts, i);
      expect(find.text('Подключаемся…'), findsOneWidget);
      expect(find.text('Ядро не запустилось'), findsNothing);
      // It fails again: the reason is back, and the button still works.
      control.answer.complete(false);
      await tester.pump();
      await tester.pump();
      expect(find.text('Ядро не запустилось'), findsOneWidget);
      expect(powerOf(tester).onPressed, isNotNull);
    }
  });

  testWidgets('a restore shows no core error; one that gave up does', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(),
    );
    container
        .read(coreFailureProvider.notifier)
        .report('gone', restorable: true);
    await tester.pump();
    expect(find.text('Ядро не запустилось'), findsNothing);
    final phase = container.read(tunnelPhaseProvider.notifier);
    phase.set(TunnelPhase.restoring);
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('Восстанавливаем…'), findsOneWidget);
    expect(find.text('Ядро не запустилось'), findsNothing);
    expect(find.text('Перезапустить'), findsNothing);
    phase.set(TunnelPhase.none);
    await tester.pump(CoreFailure.settleTime);
    await tester.pump();
    expect(find.text('Восстанавливаем…'), findsNothing);
    expect(find.text('Ядро не запустилось'), findsOneWidget);
    expect(find.text('Перезапустить'), findsOneWidget);
    expect(powerOf(tester).onPressed, isNotNull);
  });

  for (final (phase, word) in [
    (TunnelPhase.consent, 'Ждём разрешения Android'),
    (TunnelPhase.restoring, 'Восстанавливаем…'),
  ]) {
    testWidgets('${phase.name}: Home says what the tunnel waits for', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(),
          tunnelPhaseProvider.overrideWithBuild((_, _) => phase),
        ],
      );
      expect(find.text(word), findsOneWidget);
      expect(find.text('Отключено'), findsNothing);
      expect(powerOf(tester).state, PowerState.connecting);
      expect(powerOf(tester).semanticLabel, 'Отменить подключение');
    });
  }

  testWidgets('port only: never «Подключено», the port and the mode chip', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(
        runTime: 14000,
        vpn: const VpnProps(enable: false),
        mode: Mode.global,
      ),
    );
    expect(find.text('Подключено'), findsNothing);
    expect(find.text('Порт 7890 работает'), findsOneWidget);
    expect(find.text('Всё через прокси'), findsOneWidget);
    expect(find.text('VPN выключен · режим «Только порт»'), findsOneWidget);
    expect(powerOf(tester).semanticLabel, 'Остановить прокси-порт');
  });
}
