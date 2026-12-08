import 'package:flint/models/models.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/screens/editor/a/apps_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('apps show the mode, changed apps and the rest', (tester) async {
    await pumpEditor(tester, const AppsRoutingPage(profileId: profileId));

    expect(find.text('Приложения'), findsOneWidget);
    expect(find.text('Mobile.yaml'), findsOneWidget);
    expect(find.text('Выбранные'), findsOneWidget);
    expect(
      find.text(
        'Через VPN идут только выбранные приложения, остальные — мимо.',
      ),
      findsOneWidget,
    );
    expect(find.text('ИЗМЕНЁННЫЕ'), findsOneWidget);
    expect(find.text('ВСЕ ПРИЛОЖЕНИЯ'), findsOneWidget);
    expect(find.text('ChatGPT'), findsOneWidget);
    expect(find.text('browser-route'), findsOneWidget);
    // Untouched apps go the mode's way; system apps stay hidden.
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('System UI'), findsNothing);
  });

  testWidgets('a route applies at once and undo restores it', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
    );
    await tester.tap(find.text('Claude'));
    await tester.pumpAndSettle();
    expect(find.text('Куда идёт трафик приложения'), findsOneWidget);
    expect(find.text('Сценарий: 2 правила, им идут Chrome'), findsOneWidget);

    await tester.tap(find.text('Через VPN').last);
    await tester.pumpAndSettle();
    expect(io.model.appRoute('org.example.claude'), toVpn);
    expect(find.text('Claude → Через VPN'), findsOneWidget);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.appAssignment('org.example.claude'), isNull);
  });

  testWidgets('a mode switch asks first', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
    );
    await tester.tap(find.text('Кроме'));
    await tester.pumpAndSettle();
    expect(find.text('Сменить режим?'), findsOneWidget);
    await tester.tap(find.text('Сменить'));
    await tester.pumpAndSettle();
    expect(io.modeSwitches, [TunnelMode.blacklist]);
    expect(
      find.text('Через VPN идут все приложения, кроме выбранных.'),
      findsOneWidget,
    );
  });

  testWidgets('hidden apps and both lists are explained', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      model: sampleModel.copyWith(degenerateBoth: true),
      restricted: true,
    );
    expect(find.text('Часть приложений скрыта'), findsOneWidget);
    expect(find.text('Разрешить'), findsOneWidget);
    expect(find.text('Заданы оба списка приложений'), findsOneWidget);

    await tester.tap(find.text('Исправить'));
    await tester.pumpAndSettle();
    expect(io.model.degenerateBoth, isFalse);
    expect(find.text('Заданы оба списка приложений'), findsNothing);
  });

  testWidgets('the menu shows system apps and resets routes', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
    );
    await tester.tap(find.byTooltip('Ещё: системные, сбросить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Показывать системные'));
    await tester.pumpAndSettle();
    expect(find.text('System UI'), findsOneWidget);

    await tester.tap(find.byTooltip('Ещё: системные, сбросить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сбросить').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Сбросить').last);
    await tester.pumpAndSettle();
    expect(io.model.apps, isEmpty);
  });

  testWidgets('the search survives scrolling away from it', (tester) async {
    await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      apps: [
        for (var i = 0; i < 80; i++) app('org.example.app$i', 'App $i'),
        ...sampleApps,
      ],
    );
    await tester.enterText(find.byType(EditableText), 'app');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'app',
    );
    expect(find.text('Claude'), findsNothing);
  });

  testWidgets('a route set by hand is dropped by picking the default', (
    tester,
  ) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      model: sampleModel.copyWith(tunnelMode: TunnelMode.all),
    );
    await tester.tap(find.text('ChatGPT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Через VPN').last);
    await tester.pumpAndSettle();
    expect(io.model.appAssignment('org.example.chat'), isNull);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.appAssignment('org.example.chat')?.dest, toVpn);
  });

  testWidgets('an app in a group of the profile shows and keeps it', (
    tester,
  ) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      model: sampleModel.copyWith(
        apps: const [
          AppAssignment(packageName: 'org.example.chat', dest: ToGroup('Work')),
        ],
      ),
    );
    Future<void> open() async {
      await tester.tap(find.text('ChatGPT'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('Через эту группу профиля'), findsOneWidget);
    await tester.tap(find.text('Work').last);
    await tester.pumpAndSettle();
    expect(io.writes, isEmpty);

    await open();
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(io.model.appRoute('org.example.chat'), toBlock);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.appRoute('org.example.chat'), const ToGroup('Work'));
    expect(find.text('Work'), findsOneWidget);
  });

  testWidgets('a mode switch can be taken back with its routes', (
    tester,
  ) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
    );
    const stash = AppFilterStash(exclude: ['org.example.claude']);
    io.stash = stash;
    await tester.tap(find.text('Кроме'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сменить'));
    await tester.pumpAndSettle();
    expect(io.model.appAssignment('org.example.chrome'), isNull);
    expect(find.text('Режим: Кроме'), findsOneWidget);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.tunnelMode, TunnelMode.whitelist);
    expect(
      io.model.appRoute('org.example.chrome'),
      const ToScenario('browser-route'),
    );
    expect(io.model.appAssignment('org.example.claude'), isNull);
    expect(io.stash, stash);
  });

  testWidgets('«Мимо VPN» is called what it is where every app is in the VPN', (
    tester,
  ) async {
    Future<void> open(TunnelMode mode) async {
      await pumpEditor(
        tester,
        const AppsRoutingPage(profileId: profileId),
        model: sampleModel.copyWith(
          tunnelMode: mode,
          apps: const [
            AppAssignment(packageName: 'org.example.chat', dest: toBypass),
          ],
        ),
      );
      await tester.tap(find.text('ChatGPT'));
      await tester.pumpAndSettle();
    }

    await open(TunnelMode.blacklist);
    expect(find.text('Мимо VPN'), findsNWidgets(2));
    expect(find.text('Напрямую, без туннеля'), findsOneWidget);

    await open(TunnelMode.all);
    expect(find.text('Мимо VPN'), findsNothing);
    // The pill and the sheet.
    expect(find.text('Напрямую'), findsNWidgets(2));
    expect(
      find.text(
        'Мимо сервера, но внутри VPN-туннеля. '
        'Вывести из туннеля можно в режиме «Кроме».',
      ),
      findsOneWidget,
    );
  });
}
