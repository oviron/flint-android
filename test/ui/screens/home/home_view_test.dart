import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/home/server_sheet.dart';
import 'package:flint/ui/screens/home/onboarding_controller.dart';
import 'package:flint/ui/screens/home/onboarding_view.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:flint/update/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import 'home_host.dart';
import '../../finders.dart';

const _verified = NetworkDetectionState(
  isLoading: false,
  ipInfo: IpInfo(ip: '45.142.164.71', countryCode: 'NL'),
  route: CheckRoute.viaCore,
);

class _SetClock extends Clock {
  DateTime time;

  _SetClock(this.time);

  @override
  DateTime now() => time;
}

const _failed = NetworkDetectionState(isLoading: false, ipInfo: null);

const _release = AppRelease(
  version: '0.2.0',
  tagName: 'v0.2.0',
  htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
  notes: '',
  assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
  downloadUrl: 'https://example.invalid/Flint-0.2.0-android-arm64-v8a.apk',
  size: 52428800,
  sha256: '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
);

class _FixedOnboarding extends Onboarding {
  final OnboardingState fixed;

  _FixedOnboarding(this.fixed);

  @override
  OnboardingState build() => fixed;
}

/// Each start waits for its [answer].
class _HeldControl implements TunnelControl {
  int starts = 0;
  var answer = Completer<bool>();

  @override
  bool get isStart => false;

  @override
  bool get vpnEnabled => true;

  @override
  Future<bool> start() {
    starts++;
    answer = Completer();
    return answer.future;
  }

  @override
  Future<void> stop() async {}
}

PowerButton _power(WidgetTester tester) =>
    tester.widget<PowerButton>(find.byType(PowerButton));

void main() {
  testWidgets('off: the button, the server card and the profile row', (
    tester,
  ) async {
    await pumpHome(tester, const HomeView(), overrides: homeOverrides());
    expect(find.text('Flint'), findsOneWidget);
    expect(findTooltip('Диагностика'), findsOneWidget);
    expect(_power(tester).state, PowerState.off);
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
      overrides: homeOverrides(runTime: 14000, detection: _verified),
    );
    expect(_power(tester).state, PowerState.on);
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
    final taken = _CountingPortTaken(7891);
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
    expect(_power(tester).semanticLabel, 'Включить вручную до смены сети');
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
        detection: _verified,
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
      overrides: homeOverrides(runTime: 41000, detection: _failed),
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
    expect(_power(tester).state, PowerState.off);
    expect(find.text('Нажмите, чтобы подключиться'), findsOneWidget);
    // Picking a server changes nothing while the core is down.
    expect(find.byType(ServerCard), findsNothing);
    expect(text('Mobile.yaml'), findsOneWidget);
  });

  testWidgets('core error: the power button starts it all again', (
    tester,
  ) async {
    final control = _HeldControl();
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
      expect(_power(tester).onPressed, isNotNull);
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
    expect(_power(tester).onPressed, isNotNull);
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
      expect(_power(tester).state, PowerState.connecting);
      expect(_power(tester).semanticLabel, 'Отменить подключение');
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
    expect(_power(tester).semanticLabel, 'Остановить прокси-порт');
  });

  testWidgets('an update shows as a card that can wait', (tester) async {
    final update = FakeUpdate(
      const UpdateState(enabled: true, latest: _release),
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
          detection: _verified,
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
      overrides: homeOverrides(runTime: 14000, detection: _verified),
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
    final clock = _SetClock(mobile.lastUpdateDate!);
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
        update: FakeUpdate(const UpdateState(enabled: false, latest: _release)),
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
            latest: _release,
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
      overrides: homeOverrides(runTime: 14000, detection: _verified),
    );
    expect(
      find.bySemanticsLabel(RegExp('Открыть диагностику')),
      findsOneWidget,
    );
    // The node's last latency is not the check's: no number by the check.
    expect(text('Проверено через VPN ·'), findsNothing);
  });

  group('onboarding', () {
    testWidgets('a core that failed shows its card before any profile', (
      tester,
    ) async {
      final container = await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(profiles: const []),
      );
      container.read(coreFailureProvider.notifier).report('bad core');
      await tester.pump();
      expect(find.text('Ядро не запустилось'), findsOneWidget);
      expect(find.text('Перезапустить'), findsOneWidget);
      expect(find.text('Добавьте профиль'), findsOneWidget);
    });

    testWidgets('a refused link with profiles can go back to Home', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(
                active: true,
                error: OnboardingError.link,
                reason: 'No servers found',
                steps: {OnboardingStep.link: OnboardingStepState.failed},
              ),
            ),
          ),
        ],
      );
      expect(find.text('Изменить'), findsOneWidget);
      expect(find.text('Отмена'), findsOneWidget);
    });

    testWidgets('without a profile Home offers the clipboard and the input', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(profiles: const []),
        clipboard: 'vless://secret-id@host.example:443#qde-xhttp',
      );
      await tester.pump();
      expect(find.text('Добавьте профиль'), findsOneWidget);
      expect(find.text('В буфере есть ссылка'), findsOneWidget);
      expect(find.text('vless://…#qde-xhttp'), findsOneWidget);
      expect(text('secret-id'), findsNothing);
      expect(find.text('Вставить и подключить'), findsOneWidget);
      expect(find.text('ИЛИ ДРУГИМ СПОСОБОМ'), findsOneWidget);
      expect(find.text('QR-код'), findsOneWidget);
      expect(find.text('Файл'), findsOneWidget);
      expect(findTooltip('Диагностика'), findsOneWidget);
    });

    testWidgets('a link copied while away shows up on return', (tester) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(profiles: const []),
      );
      await tester.pump();
      expect(find.text('В буфере есть ссылка'), findsNothing);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? {'text': 'vless://secret-id@host.example:443#qde-xhttp'}
            : null,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(find.text('В буфере есть ссылка'), findsOneWidget);
    });

    testWidgets('with nothing in the clipboard the input is the only way', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(profiles: const []),
      );
      await tester.pump();
      expect(find.text('ИЛИ ДРУГИМ СПОСОБОМ'), findsNothing);
      final hint = tester.getRect(find.textContaining('Ссылка на подписку'));
      final field = tester.getRect(find.byType(IskraTextField));
      expect(field.top - hint.bottom, IskraSpace.s6);
    });

    testWidgets('«Изменить» with profiles reopens the input with a way out', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(text: 'vless://typo', editing: true),
            ),
          ),
        ],
      );
      expect(find.text('Добавьте профиль'), findsOneWidget);
      expect(find.text('vless://typo'), findsOneWidget);
      expect(find.text('Отмена'), findsOneWidget);
    });

    testWidgets('the check shows each step as it goes', (tester) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(profiles: const []),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(
                active: true,
                text: 'vless://x',
                linkValue: 'vless · qde-xhttp',
                serverName: 'qde-xhttp',
                steps: {
                  OnboardingStep.link: OnboardingStepState.ok,
                  OnboardingStep.permission: OnboardingStepState.ok,
                  OnboardingStep.tunnel: OnboardingStepState.ok,
                  OnboardingStep.internet: OnboardingStepState.running,
                },
              ),
            ),
          ),
        ],
      );
      expect(find.text('Проверяем…'), findsOneWidget);
      expect(find.text('Первое подключение к qde-xhttp'), findsOneWidget);
      expect(find.text('Ссылка распознана'), findsOneWidget);
      expect(find.text('vless · qde-xhttp'), findsOneWidget);
      expect(find.text('выдано'), findsOneWidget);
      expect(find.text('Интернет через VPN'), findsOneWidget);
      expect(find.text('Отменить'), findsOneWidget);
      // TalkBack hears whether a step waits, runs or is done.
      expect(
        find.bySemanticsLabel('Интернет через VPN, выполняется'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('^Туннель, готово')), findsOneWidget);
    });

    for (final scale in const [1.0, 2.0]) {
      testWidgets('the steps keep to their lines at 360 dp, text x$scale', (
        tester,
      ) async {
        await pumpHome(
          tester,
          const HomeView(),
          size: const Size(360, 800),
          textScale: scale,
          overrides: [
            ...homeOverrides(profiles: const []),
            onboardingProvider.overrideWith(
              () => _FixedOnboarding(
                const OnboardingState(
                  active: true,
                  error: OnboardingError.check,
                  linkValue: 'vless · a-server-with-a-very-long-name',
                  serverName: 'x',
                  steps: {
                    OnboardingStep.link: OnboardingStepState.ok,
                    OnboardingStep.permission: OnboardingStepState.ok,
                    OnboardingStep.tunnel: OnboardingStepState.ok,
                    OnboardingStep.internet: OnboardingStepState.failed,
                  },
                ),
              ),
            ),
          ],
        );
        await tester.scrollUntilVisible(find.text('Туннель'), 100);
        // Values end at the card's padding, whatever their length.
        final end = tester.getTopRight(find.byType(OnboardingSteps)).dx - 16;
        expect(tester.getTopRight(find.text('поднят')).dx, closeTo(end, 2));
        // The steps the scroll leaves out of the tree are checked at x1.
        if (scale == 1) {
          for (final value in ['выдано', 'нет ответа']) {
            expect(tester.getTopRight(find.text(value)).dx, closeTo(end, 2));
          }
        }
      });
    }

    for (final (error, value) in const [
      (OnboardingError.check, 'нет ответа'),
      (OnboardingError.around, 'мимо VPN'),
      (OnboardingError.tunnel, 'не пропускает трафик'),
    ]) {
      testWidgets('the internet step says what the card says: $value', (
        tester,
      ) async {
        await pumpHome(
          tester,
          const HomeView(),
          overrides: [
            ...homeOverrides(profiles: const []),
            onboardingProvider.overrideWith(
              () => _FixedOnboarding(
                OnboardingState(
                  active: true,
                  error: error,
                  steps: const {
                    OnboardingStep.link: OnboardingStepState.ok,
                    OnboardingStep.permission: OnboardingStepState.ok,
                    OnboardingStep.tunnel: OnboardingStepState.ok,
                    OnboardingStep.internet: OnboardingStepState.failed,
                  },
                ),
              ),
            ),
          ],
        );
        await tester.scrollUntilVisible(find.text(value), 100);
        expect(find.text(value), findsOneWidget);
      });
    }

    for (final (error, title, value) in const [
      (OnboardingError.link, 'Ссылка', 'не распознана'),
      (OnboardingError.network, 'Подписка', 'не загрузилась'),
      (OnboardingError.noReply, 'Профиль', 'не применён'),
    ]) {
      testWidgets('a failed first step reads «$title $value»', (tester) async {
        await pumpHome(
          tester,
          const HomeView(),
          overrides: [
            ...homeOverrides(profiles: const []),
            onboardingProvider.overrideWith(
              () => _FixedOnboarding(
                OnboardingState(
                  active: true,
                  error: error,
                  steps: const {
                    OnboardingStep.link: OnboardingStepState.failed,
                  },
                ),
              ),
            ),
          ],
        );
        expect(find.text(title), findsOneWidget);
        expect(find.text(value), findsOneWidget);
        expect(find.text('Ссылка распознана'), findsNothing);
      });
    }

    testWidgets('a port-only start claims no VPN and no permission', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(profiles: const []),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(
                active: true,
                portOnly: true,
                serverName: 'qde-xhttp',
                steps: {
                  OnboardingStep.link: OnboardingStepState.ok,
                  OnboardingStep.permission: OnboardingStepState.ok,
                  OnboardingStep.tunnel: OnboardingStepState.ok,
                  OnboardingStep.internet: OnboardingStepState.running,
                },
              ),
            ),
          ),
        ],
      );
      expect(find.text('не нужно'), findsOneWidget);
      expect(find.text('только порт'), findsOneWidget);
      expect(find.text('Интернет через прокси'), findsOneWidget);
      expect(find.text('Интернет через VPN'), findsNothing);
    });

    testWidgets('a core that did not answer keeps the profile', (tester) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(profiles: const []),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(
                active: true,
                error: OnboardingError.noReply,
                steps: {OnboardingStep.link: OnboardingStepState.failed},
              ),
            ),
          ),
        ],
      );
      expect(find.text('Ядро не ответило — профиль сохранён'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);
      expect(find.text('Позже'), findsOneWidget);
    });

    testWidgets('a failed port-only check does not speak of a tunnel', (
      tester,
    ) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: [
          ...homeOverrides(profiles: const []),
          onboardingProvider.overrideWith(
            () => _FixedOnboarding(
              const OnboardingState(
                active: true,
                portOnly: true,
                serverName: 'qde-xhttp',
                error: OnboardingError.check,
              ),
            ),
          ),
        ],
      );
      expect(text('Туннель поднялся'), findsNothing);
      expect(text('Прокси-порт работает'), findsOneWidget);
    });

    for (final (error, title, action) in [
      (OnboardingError.link, 'Ссылка не распознана', 'Изменить'),
      (OnboardingError.permission, 'Android не дал включить VPN', 'Разрешить'),
      (OnboardingError.check, 'Сервер не отвечает', 'Повторить'),
      (OnboardingError.tunnel, 'Туннель не пропускает трафик', 'Повторить'),
      (OnboardingError.around, 'Ответ пришёл мимо VPN', 'Повторить'),
    ]) {
      testWidgets('the ${error.name} failure names its step and its action', (
        tester,
      ) async {
        await pumpHome(
          tester,
          const HomeView(),
          overrides: [
            ...homeOverrides(profiles: const []),
            onboardingProvider.overrideWith(
              () => _FixedOnboarding(
                OnboardingState(
                  active: true,
                  serverName: 'qde-xhttp',
                  error: error,
                  reason: 'No servers found',
                  steps: {
                    OnboardingStep.link: error == OnboardingError.link
                        ? OnboardingStepState.failed
                        : OnboardingStepState.ok,
                  },
                ),
              ),
            ),
          ],
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(find.text(action), findsOneWidget);
        if (error == OnboardingError.check) {
          expect(find.text('Диагностика'), findsOneWidget);
          // The profile is kept: «Позже» leaves, and Home has the rest.
          expect(find.text('Позже'), findsOneWidget);
          expect(find.text('Другая ссылка'), findsNothing);
          expect(text('qde-xhttp не ответил'), findsOneWidget);
        }
      });
    }
  });
}

class _CountingPortTaken extends PortTaken {
  final int initial;
  int rechecks = 0;

  _CountingPortTaken(this.initial);

  @override
  int? build() {
    super.build();
    return initial;
  }

  @override
  Future<void> recheck({bool lan = false, String bindAddress = '*'}) async =>
      rechecks++;
}
