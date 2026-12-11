import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/list_form_screen.dart';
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
      await tester.tap(findTooltip('Ещё'));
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
    await tester.tap(findTooltip('Ещё'));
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

  testWidgets('a new link changes the link and the format, nothing else', (
    tester,
  ) async {
    const entry = """
  ads:
    type: http
    behavior: classical # domains and addresses
    format: yaml
    url: "https://lists.example.com/ads.yaml"
    path: ./ruleset/ads.yaml
    interval: 86400
    proxy: VPN
    size-limit: 1024
    header: {X-Made-Up: ['1']}
    # used until the first download
    payload:
      - 'DOMAIN-SUFFIX,ads.example'
      - IP-CIDR,192.0.2.0/24
""";
    for (final (name, url, format) in [
      (
        'ads.yaml?token=t',
        'https://lists.example.com/ads.yaml?token=t',
        'yaml',
      ),
      ('ads.txt', 'https://lists.example.com/ads.txt', 'text'),
    ]) {
      final repo = FakeProfileEditRepo(
        sampleProfile.replaceFirst(
          'rule-providers:\n',
          'rule-providers:\n$entry',
        ),
      );
      final before = repo.yaml;
      await pumpEditorScreen(
        tester,
        ListFormScreen(
          key: ValueKey(name),
          profileId: sampleProfileId,
          listId: 'ads',
        ),
        repo: repo,
      );
      await tester.enterText(_field('Ссылка'), url);
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(repo.writes, 1);
      // Only the link and the format differ, byte for byte.
      final was = before.split('\n');
      final now = repo.yaml.split('\n');
      expect(now, hasLength(was.length));
      expect(
        [
          for (var i = 0; i < was.length; i++)
            if (now[i] != was[i]) now[i].trim().replaceAll('"', ''),
        ],
        [if (format != 'yaml') 'format: $format', 'url: $url'],
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a list of its own entries becomes a link without them', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        'rule-providers:\n',
        'rule-providers:\n  own: {type: inline, behavior: domain, payload: [a.example]}\n',
      ),
    );
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'own'),
      repo: repo,
    );
    await tester.tap(find.text('По ссылке'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Ссылка'), 'https://lists.example.com/o.txt');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final list = repo.model.lists.firstWhere((l) => l.id == 'own');
    expect(list.kind, ListKind.url);
    expect(list.payload, isEmpty);
  });

  testWidgets('a mixed list does not become an MRS one', (tester) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst('behavior: domain', 'behavior: classical'),
    );
    final before = repo.yaml;
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
      repo: repo,
    );
    const reason =
        'В файле .mrs только домены или только IP. Выберите, что внутри';
    await tester.enterText(_field('Ссылка'), 'https://lists.example.com/r.mrs');
    await tester.pump();
    expect(find.text(reason), findsOneWidget);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    // Nor on the way out.
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(repo.yaml, before);
    expect(repo.writes, 0);

    await tester.tap(find.text('Домены'));
    await tester.pumpAndSettle();
    expect(find.text(reason), findsNothing);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final list = repo.model.lists.single;
    expect((list.format, list.behavior), ('mrs', 'domain'));
  });

  testWidgets('a new list does not take a name added meanwhile', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    repo.yaml = repo.yaml.replaceFirst(
      'rule-providers:\n',
      'rule-providers:\n  mine: {type: http, behavior: domain, '
          'url: https://lists.example.com/mine.txt}\n',
    );
    final field = find.descendant(
      of: find.ancestor(
        of: find.text('Название'),
        matching: find.byType(IskraTextField),
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'mine');
    final link = find.descendant(
      of: find.ancestor(
        of: find.text('Ссылка'),
        matching: find.byType(IskraTextField),
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(link, 'https://other.example.com/x.txt');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Такое имя уже есть'), findsOneWidget);
    expect(repo.yaml, contains('lists.example.com/mine.txt'));
  });

  testWidgets('a list form does not write over a list updated since', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ListFormScreen(profileId: sampleProfileId, listId: 'ru-blocked'),
      repo: repo,
    );
    repo.yaml = repo.yaml.replaceFirst(
      'ru-blocked.txt\n',
      'ru-blocked-v2.txt\n',
    );
    await tester.tap(find.text('IP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Список изменился, пока был открыт (обновилась подписка?). '
        'Откройте его заново',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, contains('ru-blocked-v2.txt'));
  });
}
