import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/screens/editor/profile/nodes_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../../finders.dart';

const _link =
    'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
    '?security=tls&type=tcp#new-node';

const _oneNode = '''
proxies:
  - {name: only, type: ss, server: a.example.com, port: 443, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [only]}
rules:
  - MATCH,VPN
''';

void main() {
  testWidgets('lists the nodes with protocol and address, and subscriptions', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    expect(find.text('Узлы'), findsOneWidget);
    expect(find.text('Mobile.yaml · 2 узла'), findsOneWidget);
    expect(find.text('qde-xhttp'), findsOneWidget);
    expect(find.text('VLESS · 203.0.113.10'), findsOneWidget);
    expect(find.text('Trojan · ru.example.com'), findsOneWidget);
    expect(find.text('ИЗ ПОДПИСОК'), findsOneWidget);
    expect(find.text('blanc'), findsOneWidget);
    expect(find.text('Добавить узел'), findsOneWidget);
  });

  testWidgets('Дублировать adds a copy at once and offers undo', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Дублировать ru-up'));
    await tester.pumpAndSettle();
    expect(find.text('ru-up-2'), findsOneWidget);
    expect(repo.model.servers.map((s) => s.name), contains('ru-up-2'));
    expect(find.text('Добавлена копия: ru-up-2'), findsOneWidget);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(find.text('ru-up-2'), findsNothing);
    expect(repo.model.servers.map((s) => s.name), isNot(contains('ru-up-2')));
  });

  testWidgets('a node a rule points to is not deleted and says why', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        '  - MATCH,VPN',
        '  - DOMAIN,direct.example.com,ru-up\n  - MATCH,VPN',
      ),
    );
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: ru-up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text('Нельзя удалить: ru-up используется в правиле 3'),
      findsOneWidget,
    );
    expect(find.text('Показать'), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a node nothing points to is deleted with undo', (tester) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst('proxies: [qde, ru-up]', 'proxies: [qde]'),
    );
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: ru-up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(find.text('Удалено: ru-up'), findsOneWidget);
    expect(repo.model.servers.map((s) => s.name), isNot(contains('ru-up')));
  });

  testWidgets('the add sheet offers a link, QR and the manual form', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    expect(find.text('в Mobile.yaml'), findsOneWidget);
    expect(find.text('Вставить ссылку или URL подписки'), findsOneWidget);
    expect(find.text('QR-код'), findsOneWidget);
    expect(find.text('Вручную'), findsOneWidget);

    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _link);
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    final added = repo.model.servers.whereType<NodeSource>().last;
    expect(added.name, 'new-node');
    expect(added.proxy['server'], '198.51.100.7');
    expect(find.text('new-node'), findsOneWidget);
  });

  testWidgets('a link the pipeline cannot read stays in the sheet', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'not a link');
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось прочитать ссылку'), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a refused link stays in the sheet and says why', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
      '?security=tls&type=xhttp&x_padding_bytes=1-2&x_padding_bytes=3-4#x',
    );
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ссылка не импортирована: x: x_padding_bytes: "3-4" contradicts "1-2"',
      ),
      findsOneWidget,
    );
    expect(repo.writes, 0);
  });

  testWidgets('a subscription with refused lines is added and says why', (
    tester,
  ) async {
    const url = 'https://sub.example/s';
    final repo = FakeProfileEditRepo()
      ..served[url] =
          'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
          '?security=tls&type=tcp#ok\n'
          'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
          '?security=tls&type=xhttp&x_padding_bytes=8-1#bad';
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), url);
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Некоторые серверы пропущены:\n'
        'bad: extra.xPaddingBytes: expected a number or a range like 100-1000',
      ),
      findsOneWidget,
    );
    expect(find.text('Подписка добавлена'), findsNothing);
    expect(repo.writes, 1);
  });

  testWidgets('a subscription that does not download is added and says so', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://down.example/s');
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Подписка сохранена, но не скачалась'),
      findsOneWidget,
    );
    expect(find.text('Подписка добавлена'), findsNothing);
    expect(
      repo.model.servers.whereType<SubscriptionSource>().map((s) => s.url),
      contains('https://down.example/s'),
    );
  });

  testWidgets('search narrows the list', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Поиск'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'trojan');
    await tester.pumpAndSettle();
    expect(find.text('ru-up'), findsOneWidget);
    expect(find.text('qde-xhttp'), findsNothing);
  });

  testWidgets('undo does not overwrite a change made since', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Дублировать ru-up'));
    await tester.pumpAndSettle();
    // A subscription update lands meanwhile.
    repo.yaml = repo.yaml.replaceFirst('mode: rule', 'mode: rule\nipv6: true');
    final changed = repo.yaml;
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(repo.yaml, changed);
    expect(find.text('Отменить нельзя: профиль уже изменился'), findsOneWidget);
  });

  testWidgets('undo works after the screen is gone', (tester) async {
    final repo = FakeProfileEditRepo();
    final before = repo.yaml;
    await openFromHost(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo,
    );
    await tester.tap(findTooltip('Дублировать ru-up'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('host'), findsOneWidget);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(repo.yaml, before);
  });

  testWidgets('the last node is not deleted: the file would keep it', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(_oneNode);
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: only'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text('Нельзя удалить: профиль останется без узлов или групп'),
      findsOneWidget,
    );
    expect(repo.writes, 0);
  });

  testWidgets('a core refusal keeps the add sheet open with the link', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo()..refusal = 'duplicate proxy';
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.text('Добавить узел'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку или URL подписки'));
    await tester.pumpAndSettle();
    const link =
        'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
        '?security=tls&type=tcp#new-node';
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло: duplicate proxy'), findsOneWidget);
    expect(find.text(link), findsOneWidget);
  });

  testWidgets('Дублировать works on the profile as it is now', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    // A subscription update adds a node while the screen shows the old list.
    repo.yaml = repo.yaml.replaceFirst(
      'proxy-providers:',
      '  - {name: fresh, type: ss, server: f.example.com, port: 1, '
          'cipher: aes-128-gcm, password: p}\nproxy-providers:',
    );
    await tester.tap(findTooltip('Дублировать ru-up'));
    await tester.pumpAndSettle();
    expect(
      repo.model.servers.map((s) => s.name),
      containsAll(['fresh', 'ru-up-2']),
    );
  });

  testWidgets('a node is not deleted when that empties a group rules use', (
    tester,
  ) async {
    const yaml = '''
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1, cipher: aes-128-gcm, password: p}
  - {name: B, type: ss, server: b.example.com, port: 1, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [A]}
  - {name: other, type: select, proxies: [B]}
rules:
  - MATCH,VPN
''';
    final repo = FakeProfileEditRepo(yaml);
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Нельзя удалить: группа VPN останется пустой, а на неё ссылаются правила',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, yaml);
  });

  testWidgets('Дублировать keeps an app routed to another group', (
    tester,
  ) async {
    const yaml = '''
tun:
  include-package:
    - com.android.chrome
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [A]}
  - {name: Work, type: select, proxies: [A]}
rules:
  - PROCESS-NAME,com.android.chrome,Work
  - MATCH,VPN
''';
    final repo = FakeProfileEditRepo(yaml);
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Дублировать A'));
    await tester.pumpAndSettle();
    expect(repo.model.servers.map((s) => s.name), contains('A-2'));
    expect(repo.yaml, contains('PROCESS-NAME,com.android.chrome,Work'));
    expect(repo.yaml, isNot(contains('PROCESS-NAME,com.android.chrome,VPN')));
    expect(repo.yaml, contains('com.android.chrome'));
  });

  testWidgets('Дублировать changes only the node list of the file', (
    tester,
  ) async {
    const yaml = '''
tun:
  include-package:
    - com.android.chrome
proxies:
  - name: A
    type: ss
    server: a.example.com
    port: 1
    cipher: aes-128-gcm
    password: p
  # a comment the editor leaves alone
  - name: B
    type: ss
    server: b.example.com
    port: 1
    cipher: aes-128-gcm
    password: p
proxy-groups:
  - {name: VPN, type: select, proxies: [A, B]}
rules:
  - MATCH,VPN
''';
    final repo = FakeProfileEditRepo(yaml);
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Дублировать A'));
    await tester.pumpAndSettle();
    final names = [
      for (final s in repo.model.servers.whereType<NodeSource>()) s.name,
    ];
    expect(names, ['A', 'A-2', 'B']);
    // Take the new entry out and the file is what it was, byte for byte.
    final lines = repo.yaml.split('\n');
    final start = lines.indexWhere((l) => l.contains('name: A-2'));
    var end = start + 1;
    while (end < lines.length && lines[end].startsWith('    ')) {
      end++;
    }
    expect([...lines.take(start), ...lines.skip(end)].join('\n'), yaml);
    expect(repo.yaml, isNot(contains('PROCESS-NAME')));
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

    testWidgets('keep its last node from being deleted', (tester) async {
      final repo = repoWithRule();
      await pumpEditorScreen(
        tester,
        const NodesScreen(profileId: sampleProfileId),
        repo: repo,
      );
      await tester.tap(findTooltip('Ещё: A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text(blocked), findsOneWidget);
      expect(repo.yaml, yaml);
    });
  });
}
