import 'dart:io';

import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/screens/editor/routing/apps_page.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';
import '../../../finders.dart';

void main() {
  // The test font draws every glyph a full em wide; measure at 360 dp in the
  // app's own font.
  setUpAll(() async {
    final inter = FontLoader(IskraFonts.body)
      ..addFont(
        File(
          'assets/fonts/Inter-Variable.ttf',
        ).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    await inter.load();
  });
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

  for (final scale in const [1.0, 2.0]) {
    testWidgets('names are not cut at 360 dp, text x$scale', (tester) async {
      const long = 'com.example.android.very.long.package';
      const unbreakable = 'SuperLongUnbreakableAppNameWithoutSpaces';
      await pumpEditor(
        tester,
        const AppsRoutingPage(profileId: profileId),
        model: sampleModel.copyWith(tunnelMode: TunnelMode.all),
        apps: [
          app('org.example.a', 'A'),
          app(long, long),
          app('org.example.unbreakable', unbreakable),
        ],
        size: const Size(360, 844),
        textScale: scale,
      );
      final row = find.widgetWithText(IskraRow, breakAtDots(long));
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: row,
          matching: find.text(breakAtDots(long), findRichText: true),
        ),
      );
      expect(title.didExceedMaxLines, isFalse);
      final pill = find.descendant(of: row, matching: find.byType(RoutePill));
      final titleBottom = tester.getBottomLeft(find.text(breakAtDots(long))).dy;
      if (scale == 1.0) {
        // Dot-broken segments fit beside the pill on 1.0x.
        expect(tester.getTopLeft(pill).dy, lessThan(titleBottom));
      } else {
        expect(tester.getTopLeft(pill).dy, greaterThanOrEqualTo(titleBottom));
      }

      // An unbreakable word wider than the remaining line puts the pill below.
      final unbreakableRow = find.widgetWithText(IskraRow, unbreakable);
      await tester.scrollUntilVisible(
        unbreakableRow,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final unbreakablePill = find.descendant(
        of: unbreakableRow,
        matching: find.byType(RoutePill),
      );
      expect(
        tester.getTopLeft(unbreakablePill).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text(unbreakable)).dy),
      );
    });
  }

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

  testWidgets('undo leaves a route changed since and says so', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
    );
    await tester.tap(find.text('Claude'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Через VPN').last);
    await tester.pumpAndSettle();
    // The YAML sends the app elsewhere before Undo is tapped.
    io.model = io.model.withAppRoute('org.example.claude', toBlock);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.appRoute('org.example.claude'), toBlock);
    expect(find.text('Отменить нельзя: профиль уже изменился'), findsOneWidget);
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
      // Both lists of the tunnel are set.
      io: FakeEditorIo(sampleModel, apps: sampleApps, restricted: true)
        ..yaml += '  exclude-package:\n    - org.example.other\n',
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
    await tester.tap(findTooltip('Ещё: системные, сбросить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Показывать системные'));
    await tester.pumpAndSettle();
    expect(find.text('System UI'), findsOneWidget);

    await tester.tap(findTooltip('Ещё: системные, сбросить'));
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

  testWidgets('«Через VPN» sends an app there where the rest goes directly', (
    tester,
  ) async {
    const file =
        'proxy-groups:\n'
        '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
        'rules:\n'
        '  - PROCESS-NAME,org.example.chrome,DIRECT\n'
        '  - MATCH,DIRECT\n';
    List<String> rules(FakeEditorIo io) =>
        serializeRoutingRules(ProfileRulesDocument(io.yaml).rules);
    final io = FakeEditorIo.file(file, apps: sampleApps);
    await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      io: io,
    );
    expect(io.model.tunnelMode, TunnelMode.all);
    Future<void> pick(String name, String route) async {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(IskraRow, route).last);
      await tester.pumpAndSettle();
    }

    await pick('Chrome', 'Через VPN');
    expect(rules(io), [
      'PROCESS-NAME,org.example.chrome,PROXY',
      'MATCH,DIRECT',
    ]);
    expect(find.text('Chrome → Через VPN'), findsOneWidget);

    // An app with no route of its own is up to the rules, and says so.
    expect(find.text('По правилам'), findsNWidgets(2));
    await pick('Claude', 'Через VPN');
    expect(rules(io), contains('PROCESS-NAME,org.example.claude,PROXY'));
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(rules(io), isNot(contains('PROCESS-NAME,org.example.claude,PROXY')));
  });

  testWidgets('«По правилам» drops an app route', (tester) async {
    final io = await pumpEditor(
      tester,
      const AppsRoutingPage(profileId: profileId),
      model: sampleModel.copyWith(tunnelMode: TunnelMode.blacklist),
    );
    await tester.tap(find.text('ChatGPT'));
    await tester.pumpAndSettle();
    expect(find.text('Как решат правила и «Всё остальное»'), findsOneWidget);
    await tester.tap(find.text('По правилам').last);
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
    expect(io.models, isEmpty);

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
    expect(
      io.model.appRoute('org.example.chrome'),
      const ToScenario('browser-route'),
    );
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

  testWidgets(
    'multi-word and hyphenated app names keep the pill beside at 360 dp',
    (tester) async {
      await pumpEditor(
        tester,
        const AppsRoutingPage(profileId: profileId),
        model: sampleModel.copyWith(
          tunnelMode: TunnelMode.whitelist,
          apps: const [],
        ),
        apps: [
          app('ru.sberbankmobile', 'СберБанк'),
          app('ru.alfabank.mobile.android', 'Альфа-Банк'),
          app('com.yandex.bank', 'Яндекс Пэй'),
          app('com.icbc.mobile', '中国工商银行手机银行-企业版'),
        ],
        size: const Size(360, 844),
      );
      for (final name in [
        'СберБанк',
        'Альфа-Банк',
        'Яндекс Пэй',
        '中国工商银行手机银行-企业版',
      ]) {
        final row = find.widgetWithText(IskraRow, name);
        final title = tester.getRect(
          find.descendant(of: row, matching: find.text(name)),
        );
        final pill = tester.getRect(
          find.descendant(of: row, matching: find.byType(RoutePill)),
        );
        expect(pill.left, greaterThan(title.left), reason: name);
        expect(pill.top, lessThan(title.bottom), reason: name);
      }
    },
  );
}
