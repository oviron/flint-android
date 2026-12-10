import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/group_form_screen.dart';
import 'package:flint/ui/screens/editor/profile/groups_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../../finders.dart';

Finder _field(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byType(IskraTextField),
  ),
  matching: find.byType(TextField),
);

void main() {
  testWidgets('lists groups with how they pick and where nodes come from', (
    tester,
  ) async {
    await pumpEditorScreen(
      tester,
      const GroupsScreen(profileId: sampleProfileId),
      repo: FakeProfileEditRepo(),
    );
    expect(find.text('Группы'), findsOneWidget);
    expect(find.text('Mobile.yaml · 4 группы'), findsOneWidget);
    expect(find.text('VPN'), findsOneWidget);
    expect(find.text('Вручную'), findsOneWidget);
    expect(find.text('Авто'), findsNWidgets(2));
    expect(find.text('Резерв'), findsOneWidget);
    expect(find.text('из подписки blanc'), findsOneWidget);
    // Groups are not counted as nodes.
    expect(find.text('1 узел · 1 группа'), findsOneWidget);
    expect(find.text('1 узел'), findsOneWidget);
    expect(find.text('2 узла'), findsOneWidget);
    expect(findTooltip('Создать группу'), findsOneWidget);
  });

  testWidgets('a profile in use counts the nodes of its subscriptions', (
    tester,
  ) async {
    Group group(String name, List<String> members) => Group(
      type: GroupType.Selector,
      name: name,
      all: [for (final m in members) Proxy(name: m, type: 'Vless')],
    );
    await pumpEditorScreen(
      tester,
      const GroupsScreen(profileId: sampleProfileId),
      repo: FakeProfileEditRepo(
        sampleProfile.replaceFirst(
          'proxies: [qde, ru-up]',
          'proxies: [DIRECT, qde, ru-up, REJECT]',
        ),
      ),
      overrides: [
        currentProfileIdProvider.overrideWithBuild((_, _) => sampleProfileId),
        groupsProvider.overrideWithBuild(
          (_, _) => [
            group('VPN', ['DIRECT', 'qde', 'ru-up', 'REJECT']),
            group('Blanc', ['b-1', 'b-2', 'b-3']),
          ],
        ),
      ],
    );
    expect(find.text('3 узла · из подписки blanc'), findsOneWidget);
    expect(find.text('1 узел · 1 группа'), findsOneWidget);
  });

  testWidgets('the form shows the mode with a line on what it does', (
    tester,
  ) async {
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: FakeProfileEditRepo(),
    );
    expect(find.text('Группа · Mobile.yaml'), findsOneWidget);
    expect(find.text('КАК ВЫБИРАТЬ УЗЕЛ'), findsOneWidget);
    expect(find.text('Сам берёт узел с наименьшей задержкой'), findsOneWidget);
    expect(find.text('Выбрать узлы'), findsOneWidget);
    expect(find.text('Из подписки'), findsOneWidget);
    expect(find.text('qde-xhttp'), findsOneWidget);
    expect(find.text('Точнее'), findsOneWidget);
    expect(find.text('Проверка раз в 90 с'), findsOneWidget);

    await tester.tap(find.text('Резерв'));
    await tester.pumpAndSettle();
    expect(find.text('Берёт первый рабочий узел по порядку'), findsOneWidget);
  });

  testWidgets('a member is named for what it is', (tester) async {
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'VPN'),
      repo: FakeProfileEditRepo(
        sampleProfile.replaceFirst(
          'proxies: [qde, ru-up]',
          'proxies: [qde, DIRECT, REJECT]',
        ),
      ),
    );
    String? hint(String name) =>
        tester.widget<IskraRow>(find.widgetWithText(IskraRow, name)).subtitle;
    expect(hint('qde'), 'группа');
    expect(hint('DIRECT'), 'Мимо VPN');
    expect(hint('REJECT'), 'Блок');
  });

  testWidgets('saving writes the mode and members and keeps the test URL', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    await tester.tap(find.text('Резерв'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ru-up').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final qde = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'qde',
    );
    expect(qde.behavior, GroupBehavior.failover);
    expect(qde.members, ['qde-xhttp', 'ru-up']);
    expect(qde.url, 'http://example.com/204');
    expect(qde.interval, 90);
  });

  testWidgets('a group a rule points to is not deleted, with the reason', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'video'),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: дублировать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text('Нельзя удалить: на группу ссылается правило 2'),
      findsOneWidget,
    );
    expect(find.text('Показать'), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a group inside another is deleted only when confirmed', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    Future<void> delete() async {
      await tester.tap(findTooltip('Ещё: дублировать, удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
    }

    await delete();
    expect(
      find.text('«qde» входит в группы: VPN. Удалить её и убрать из них?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(repo.writes, 0);
    expect(repo.model.groups.map((g) => g.name), contains('qde'));
  });

  testWidgets('a deletion something else blocks is refused before asking', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo('''
proxies:
  - {name: n1, type: trojan, server: n1.example, port: 443, password: fake}
proxy-groups:
  - {name: Outer, type: select, proxies: [Inner]}
  - {name: Inner, type: select, proxies: [n1]}
  - {name: Other, type: select, proxies: [n1]}
rules:
  - DOMAIN,a.example,Outer
  - MATCH,Other
''');
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'Inner'),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: дублировать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('входит в группы'), findsNothing);
    expect(find.textContaining('Outer'), findsWidgets);
    expect(repo.writes, 0);
  });

  testWidgets('Дублировать adds a copy of the group', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: дублировать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дублировать'));
    await tester.pumpAndSettle();
    expect(repo.model.groups.map((g) => g.name), contains('qde-2'));
    expect(find.text('Добавлена копия: qde-2'), findsOneWidget);
  });

  testWidgets('a new group needs a free name', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    expect(find.text('Новая группа'), findsOneWidget);
    await tester.enterText(_field('Название'), 'VPN');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Такое имя уже есть'), findsOneWidget);

    await tester.enterText(_field('Название'), 'games');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final games = repo.model.groups.last as SmartGroup;
    expect(games.name, 'games');
    expect(games.members, ['qde-xhttp', 'ru-up']);
  });

  testWidgets('a group is not offered the groups it is in', (tester) async {
    // VPN holds qde, and «outer», which the form does not model, holds VPN.
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        '  - {name: Blanc',
        '  - {name: outer, type: load-balance, proxies: [VPN]}\n'
            '  - {name: Blanc',
      ),
    );
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    expect(find.text('video · группа'), findsOneWidget);
    expect(find.text('VPN · группа'), findsNothing);
    expect(find.text('outer · группа'), findsNothing);
  });

  testWidgets('a circle closed elsewhere meanwhile is not saved', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('video · группа'));
    await tester.pumpAndSettle();
    final before = repo.yaml = sampleProfile.replaceFirst(
      'type: fallback, proxies: [qde-xhttp, ru-up]',
      'type: fallback, proxies: [qde]',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ядро не приняло: ссылаются друг на друга по кругу: qde → video → … → qde',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, before);
    expect(repo.writes, 0);
  });

  testWidgets('a filter the core does not compile is not saved', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'Blanc'),
      repo: repo,
    );
    Future<void> type(String text) async {
      await tester.enterText(_field('Фильтр (regex)'), text);
      await tester.pump();
    }

    await type('(HK');
    // The core is asked once typing pauses.
    expect(find.text('Ошибка в регулярном выражении'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ошибка в регулярном выражении'), findsOneWidget);
    expect(repo.checkedFilters.last, '(HK');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    // Nor on the way out.
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(repo.yaml, sampleProfile);
    expect(repo.writes, 0);

    await type('(?i)^(?!.*test).*hk');
    expect(find.text('Ошибка в регулярном выражении'), findsNothing);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final group = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'Blanc',
    );
    expect(group.filter, '(?i)^(?!.*test).*hk');
  });

  testWidgets('a filter the core did not answer about is not saved', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo()..filterVerdict = (_) => null;
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'Blanc'),
      repo: repo,
    );
    await tester.enterText(_field('Фильтр (regex)'), '^hk');
    await tester.pump(const Duration(milliseconds: 500));
    const unchecked =
        'Ядро не ответило, регулярное выражение не проверено. Попробуйте ещё раз';
    expect(find.text(unchecked), findsOneWidget);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(repo.writes, 0);

    // Once the core answers, the same filter is asked again and saved.
    repo.filterVerdict = fakeCoreFilter;
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text(unchecked), findsNothing);
    final group = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'Blanc',
    );
    expect(group.filter, '^hk');
  });

  testWidgets('a group form does not write over a group updated since', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'qde'),
      repo: repo,
    );
    repo.yaml = repo.yaml.replaceFirst(
      'proxies: [qde-xhttp], url',
      'proxies: [qde-xhttp, ru-up], url',
    );
    await tester.tap(find.text('Резерв'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Группа изменилась, пока была открыта (обновилась подписка?). '
        'Откройте её заново',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, contains('proxies: [qde-xhttp, ru-up], url'));
  });

  testWidgets(
    'the exit group cannot be deleted while «Всё остальное» uses it',
    (tester) async {
      final repo = FakeProfileEditRepo();
      await pumpEditorScreen(
        tester,
        const GroupFormScreen(profileId: sampleProfileId, groupName: 'VPN'),
        repo: repo,
      );
      await tester.tap(findTooltip('Ещё: дублировать, удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(
        find.text('Нельзя удалить: на группу ссылается правило 1'),
        findsOneWidget,
      );
      expect(repo.writes, 0);
    },
  );

  testWidgets('a group with nodes and a subscription keeps both', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        '{name: Blanc, type: url-test, use: [blanc]}',
        '{name: Blanc, type: url-test, proxies: [ru-up], use: [blanc]}',
      ),
    );
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'Blanc'),
      repo: repo,
    );
    expect(find.text('ТАКЖЕ УЗЛЫ'), findsOneWidget);
    await tester.tap(find.text('Резерв'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final blanc = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'Blanc',
    );
    expect(blanc.members, ['ru-up']);
    expect(blanc.use, ['blanc']);
  });

  testWidgets('switching a mixed group to picked nodes drops the provider', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        '{name: Blanc, type: url-test, use: [blanc]}',
        '{name: Blanc, type: url-test, proxies: [ru-up], use: [blanc]}',
      ),
    );
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'Blanc'),
      repo: repo,
    );
    await tester.tap(find.text('Выбрать узлы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final blanc = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'Blanc',
    );
    expect(blanc.members, ['ru-up']);
    expect(blanc.use, isEmpty);
  });

  testWidgets('a group that takes all proxies saves without listed nodes', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        '{name: video, type: fallback, proxies: [qde-xhttp, ru-up]}',
        '{name: video, type: url-test, include-all-proxies: true, '
            "filter: '^ru'}",
      ),
    );
    await pumpEditorScreen(
      tester,
      const GroupFormScreen(profileId: sampleProfileId, groupName: 'video'),
      repo: repo,
    );
    await tester.tap(find.text('Резерв'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Добавьте хотя бы один узел'), findsNothing);
    final video = repo.model.groups.whereType<SmartGroup>().singleWhere(
      (g) => g.name == 'video',
    );
    expect(video.behavior, GroupBehavior.failover);
    expect(video.members, isEmpty);
    expect(video.extra['include-all-proxies'], isTrue);
    expect(video.filter, '^ru');
    expect(repo.yaml, isNot(contains('proxies: []')));
  });

  group('«Через VPN» override rules', () {
    const yaml = '''
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1, cipher: aes-128-gcm, password: p}
  - {name: B, type: ss, server: b.example.com, port: 1, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [A]}
  - {name: Other, type: select, proxies: [B]}
rules:
  - MATCH,DIRECT
''';
    const blocked =
        'Нельзя удалить: правила «Через VPN» в Переопределении идут через '
        'группу VPN';

    FakeProfileEditRepo repoWithRule() =>
        FakeProfileEditRepo(yaml)
          ..overrideRules = [const Rule(id: 1, value: 'DOMAIN,x.example,@VPN')];

    testWidgets('keep the exit group from being deleted', (tester) async {
      final repo = repoWithRule();
      await pumpEditorScreen(
        tester,
        const GroupFormScreen(profileId: sampleProfileId, groupName: 'VPN'),
        repo: repo,
      );
      await tester.tap(findTooltip('Ещё: дублировать, удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text(blocked), findsOneWidget);
      expect(repo.yaml, yaml);
    });
  });
}
