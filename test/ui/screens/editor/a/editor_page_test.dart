import 'package:flint/ui/screens/editor/a/apps_page.dart';
import 'package:flint/ui/screens/editor/a/editor_page.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('the editor shows the subscription and the five parts', (
    tester,
  ) async {
    await pumpEditor(tester, const ProfileEditorPage(profileId: profileId));

    expect(find.text('Mobile.yaml'), findsOneWidget);
    expect(find.text('Профиль · подписка по ссылке'), findsOneWidget);
    expect(find.text('Подписка'), findsOneWidget);
    expect(find.text('Обновлена 10 дней назад'), findsOneWidget);
    expect(find.text('Обновлять сама'), findsOneWidget);
    expect(find.text('Раз в сутки'), findsOneWidget);
    expect(find.text('Приложения'), findsOneWidget);
    expect(find.text('Выбранные · изменено 2'), findsOneWidget);
    expect(find.text('3 правила · 1 сценарий · 1 список'), findsOneWidget);
    expect(find.text('Узлы'), findsOneWidget);
    expect(find.text('Группы'), findsOneWidget);
    expect(find.text('Дополнительно'), findsOneWidget);
    expect(find.text('Переопределение, YAML, экспорт'), findsOneWidget);
    // Seen before: no warning.
    expect(find.text('Подписка заменит часть правок'), findsNothing);
  });

  testWidgets('the URL warning shows once and «Понятно» hides it', (
    tester,
  ) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
      warningSeen: false,
    );
    expect(find.text('Подписка заменит часть правок'), findsOneWidget);
    expect(
      find.textContaining('маршруты приложений останутся'),
      findsOneWidget,
    );

    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();
    expect(find.text('Подписка заменит часть правок'), findsNothing);
    expect(io.warningSeen, isTrue);
  });

  testWidgets('the interval sheet sets auto update at once', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    await tester.tap(find.text('Обновлять сама'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Раз в неделю'));
    await tester.pumpAndSettle();

    final put = io.putProfiles.single;
    expect(put.autoUpdate, isTrue);
    expect(put.autoUpdateDuration, const Duration(days: 7));
  });

  testWidgets('a refused link keeps the typed draft', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    io.updateError = 'HTTP 403';
    await tester.tap(find.text('Подписка'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      'https://other.example.test/sub',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Не обновилась: HTTP 403'), findsOneWidget);
    expect(find.text('https://other.example.test/sub'), findsOneWidget);
    expect(io.updated, isEmpty);
  });

  testWidgets('rows open apps and rules', (tester) async {
    await pumpEditor(tester, const ProfileEditorPage(profileId: profileId));
    await tester.tap(find.text('Приложения'));
    await tester.pumpAndSettle();
    expect(find.byType(AppsRoutingPage), findsOneWidget);

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Правила'));
    await tester.pumpAndSettle();
    expect(find.byType(RulesPage), findsOneWidget);
  });

  testWidgets('rename saves the new name', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    await tester.tap(find.byTooltip('Переименовать'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Home');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.putProfiles.single.label, 'Home');
  });
}
