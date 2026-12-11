import 'package:flint/ui/screens/editor/routing/apps_page.dart';
import 'package:flint/providers/profile_update_errors.dart';
import 'package:flint/ui/screens/editor/editor_page.dart';
import 'package:flint/ui/screens/editor/routing/rules_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'routing/harness.dart';
import '../../finders.dart';

void main() {
  testWidgets('the subscription row says the last try did not work', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
      overrides: [profileUpdateErrorsProvider.overrideWith(_Failed.new)],
    );
    expect(
      find.text(
        'Не обновилась: Сервер подписки недоступен · '
        'последняя удачная 10 дней назад',
      ),
      findsOneWidget,
    );
  });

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
      find.textContaining(
        'узлы, группы, правила, сценарии и списки из подписки заменятся '
        'вместе с вашими правками, маршруты приложений останутся',
      ),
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

    await tester.tap(findTooltip('Назад'));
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
    await tester.tap(findTooltip('Переименовать'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Home');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.putProfiles.single.label, 'Home');
  });

  testWidgets('an update shows what the new file holds', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    io.model = sampleModel.copyWith(globalRules: const []);
    await tester.tap(findTooltip('Обновить сейчас'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 правил'), findsOneWidget);

    io.model = sampleModel;
    await tester.tap(find.text('Подписка'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      'https://other.example.test/sub',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 правила'), findsOneWidget);
  });

  testWidgets('a typed link is not dropped without asking', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    await tester.tap(find.text('Подписка'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      'https://other.example.test/sub',
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.text('Ссылка подписки').first,
      const Offset(0, 300),
      1200,
    );
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await tester.tap(find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(io.updated, isEmpty);
    expect(find.text('Ссылка подписки'), findsNothing);
  });

  testWidgets('any interval can be typed', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    await tester.tap(find.text('Обновлять сама'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Другой интервал…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '30');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.putProfiles.single.autoUpdateDuration,
      const Duration(minutes: 30),
    );
  });

  testWidgets('a subscription may be replaced by a file', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
    );
    io.replacement = (replaced: true, error: null);
    io.model = sampleModel.copyWith(globalRules: const []);
    await tester.tap(find.text('Подписка'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Заменить файл'));
    await tester.pumpAndSettle();
    expect(find.text('Отключить автообновление?'), findsOneWidget);
    await tester.tap(find.text('Отключить'));
    await tester.pumpAndSettle();
    expect(io.putProfiles.single.autoUpdate, isFalse);
    expect(find.textContaining('0 правил'), findsOneWidget);
  });

  testWidgets('a file the core refuses says why', (tester) async {
    final io = await pumpEditor(
      tester,
      const ProfileEditorPage(profileId: profileId),
      profile: urlProfile().copyWith(url: ''),
    );
    io.replacement = (replaced: false, error: 'bad yaml');
    await tester.tap(findTooltip('Заменить файл'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло: bad yaml'), findsOneWidget);
  });
}

class _Failed extends ProfileUpdateErrors {
  @override
  Map<int, String> build() => {profileId: 'Сервер подписки недоступен'};
}
