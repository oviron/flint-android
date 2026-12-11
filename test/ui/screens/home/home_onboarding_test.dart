import 'package:flint/providers/core_failure.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/home/onboarding_controller.dart';
import 'package:flint/ui/screens/home/onboarding_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';
import '../../finders.dart';
import 'home_fakes.dart';

void main() {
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
            () => FixedOnboarding(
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
            () => FixedOnboarding(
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
            () => FixedOnboarding(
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
              () => FixedOnboarding(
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
              () => FixedOnboarding(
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
              () => FixedOnboarding(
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
            () => FixedOnboarding(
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
            () => FixedOnboarding(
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
            () => FixedOnboarding(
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
              () => FixedOnboarding(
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
