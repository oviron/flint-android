import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/b/list_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Finder _field(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byType(IskraTextField),
  ),
  matching: find.byType(TextField),
);

void main() {
  testWidgets('shows the list, what is inside and where it is used', (
    tester,
  ) async {
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
      repo: FakeProfileEditRepo(),
    );
    expect(find.text('Список'), findsOneWidget);
    expect(find.text('Mobile.yaml · Правила'), findsOneWidget);
    expect(find.text('ru-blocked'), findsOneWidget);
    expect(find.text('ОТКУДА'), findsOneWidget);
    expect(find.text('По ссылке'), findsOneWidget);
    expect(find.text('Из файла'), findsOneWidget);
    expect(
      find.text('https://lists.example.com/ru-blocked.txt'),
      findsOneWidget,
    );
    expect(find.text('ЧТО ВНУТРИ'), findsOneWidget);
    expect(find.text('Домены'), findsOneWidget);
    expect(
      find.text('Каждая строка — домен; поддомены совпадут тоже'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Используется'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Правила → Через VPN'), findsOneWidget);
  });

  testWidgets('a rename and a new type are saved with the rules', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
      repo: repo,
    );
    await tester.enterText(_field('Название'), 'blocked');
    await tester.tap(find.text('IP'));
    await tester.pumpAndSettle();
    expect(find.text('Каждая строка — IP-адрес или подсеть'), findsOneWidget);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final list = repo.model.lists.single;
    expect(list.id, 'blocked');
    expect(list.behavior, 'ipcidr');
    expect(list.format, 'text');
    expect(repo.yaml, contains('RULE-SET,blocked,VPN'));
  });

  testWidgets('a new list of its own entries is added', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    expect(find.text('Новый список'), findsOneWidget);
    await tester.enterText(_field('Название'), 'Мои сайты');
    await tester.tap(find.text('Из файла'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Загрузить из файла'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final list = repo.model.lists.last;
    expect(list.id, 'мои-сайты');
    expect(list.kind, ListKind.paste);
    expect(list.payload, ['one.example', 'two.example']);
  });

  testWidgets('a link list needs a link', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.enterText(_field('Название'), 'x');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите ссылку'), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a list kept in a file changes its type and stays a file', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        'rule-providers:\n',
        'rule-providers:\n'
            '  mine:\n'
            '    type: file\n'
            '    behavior: domain\n'
            '    path: ./ruleset/mine.txt\n',
      ),
    );
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'mine'),
      repo: repo,
    );
    expect(find.text('Файл рядом с профилем'), findsOneWidget);
    expect(find.text('Ссылка'), findsNothing);
    await tester.tap(find.text('IP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(repo.writes, 1);
    final mine = RegExp(r'  mine:\n((?:    .*\n)+)').firstMatch(repo.yaml)!;
    expect(mine.group(1), contains('type: file'));
    expect(mine.group(1), contains('behavior: ipcidr'));
    expect(mine.group(1), contains('path: ./ruleset/mine.txt'));
    expect(mine.group(1), isNot(contains('url')));
  });

  for (final rule in const [
    'RULE-SET, ads, REJECT',
    'AND,((RULE-SET,ads),(NETWORK,TCP)),REJECT',
  ]) {
    testWidgets('a list named by «$rule» is not deleted', (tester) async {
      final repo = FakeProfileEditRepo(
        sampleProfile
            .replaceFirst(
              'rule-providers:\n',
              'rule-providers:\n  ads: {type: http, behavior: domain, '
                  'url: https://lists.example.com/ads.txt}\n',
            )
            .replaceFirst('  - MATCH,VPN', '  - $rule\n  - MATCH,VPN'),
      );
      final before = repo.yaml;
      await pumpEditorScreen(
        tester,
        const ListFormScreen(profileId: sampleProfileId, listId: 'ads'),
        repo: repo,
      );
      await tester.tap(find.byTooltip('Ещё'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(
        find.text('Нельзя удалить: список используется в правиле 3'),
        findsOneWidget,
      );
      expect(repo.yaml, before);
    });
  }

  testWidgets('a list only DNS names is not deleted', (tester) async {
    final repo = FakeProfileEditRepo(
      'dns:\n  nameserver-policy:\n    "rule-set:ads": 192.168.1.1\n'
      '${sampleProfile.replaceFirst('rule-providers:\n', 'rule-providers:\n  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt}\n')}',
    );
    final before = repo.yaml;
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ads'),
      repo: repo,
    );
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text('Нельзя удалить: на него ссылаются настройки DNS профиля'),
      findsOneWidget,
    );
    expect(repo.yaml, before);
  });

  for (final (name, dns) in [
    (
      'nameserver-policy',
      '{nameserver-policy: {"rule-set:ru-blocked": 1.1.1.1}}',
    ),
    ('fake-ip-filter', '{fake-ip-filter: ["rule-set:ru-blocked"]}'),
    (
      'fake-ip-filter rules',
      '{fake-ip-filter-mode: rule, fake-ip-filter: ["RULE-SET,ru-blocked,real-ip"]}',
    ),
  ]) {
    testWidgets('a list in DNS $name does not become an IP list', (
      tester,
    ) async {
      final repo = FakeProfileEditRepo('dns: $dns\n$sampleProfile');
      final before = repo.yaml;
      await pumpEditorScreen(
        tester,
        const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
        repo: repo,
      );
      const reason =
          'Этот тип не подходит: список используется в настройках DNS профиля';
      await tester.tap(find.text('IP'));
      await tester.pumpAndSettle();
      expect(find.text(reason), findsOneWidget);
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(repo.yaml, before);
      expect(repo.writes, 0);

      await tester.tap(find.text('Домены'));
      await tester.pumpAndSettle();
      expect(find.text(reason), findsNothing);
    });
  }

  testWidgets('a DNS setting added while the form is open counts too', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
      repo: repo,
    );
    await tester.tap(find.text('IP'));
    await tester.pumpAndSettle();
    final before = repo.yaml =
        'dns: {fake-ip-filter: ["rule-set:ru-blocked"]}\n$sampleProfile';
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Этот тип не подходит'), findsOneWidget);
    expect(repo.yaml, before);
    expect(repo.writes, 0);
  });

  for (final (from, to, url, saved) in [
    ('yaml', 'text', 'https://lists.example.com/new.txt?token=t', 'text'),
    ('text', 'yaml', 'https://lists.example.com/new.yaml?token=t', 'yaml'),
    (
      'text',
      'text',
      'https://lists.example.com/ru-blocked.txt?token=t',
      'text',
    ),
    ('mrs', 'the same', 'https://lists.example.com/latest', 'mrs'),
  ]) {
    testWidgets('a list moved from $from to $to reads as that at $url', (
      tester,
    ) async {
      final repo = FakeProfileEditRepo(
        sampleProfile
            .replaceFirst('format: text', 'format: $from')
            .replaceFirst(
              'ru-blocked.txt\n',
              'ru-blocked.${from == 'text' ? 'txt' : from}\n',
            ),
      );
      await pumpEditorScreen(
        tester,
        const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
        repo: repo,
      );
      await tester.enterText(_field('Ссылка'), url);
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      final list = repo.model.lists.single;
      expect(list.url, url);
      expect(list.format, saved);
      expect(repo.yaml, contains('RULE-SET,ru-blocked,VPN'));
    });
  }
}
