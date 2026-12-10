import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/screens/editor/b/nodes_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../../finders.dart';

const _link =
    'vless://00000000-0000-4000-8000-000000000009@198.51.100.7:443'
    '?security=tls&type=tcp#new-node';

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
}
