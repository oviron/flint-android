import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/screens/editor/b/nodes_screen.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import 'fakes.dart';

const _oneNode = '''
proxies:
  - {name: only, type: ss, server: a.example.com, port: 443, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: VPN, type: select, proxies: [only]}
rules:
  - MATCH,VPN
''';

Future<void> _openFromHost(
  WidgetTester tester,
  Widget screen,
  FakeProfileEditRepo repo,
) async {
  await pumpEditorScreen(tester, HostPage(screen), repo: repo);
  await tester.tap(find.text('host'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('saving on the way out of a node YAML closes only that screen', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await _openFromHost(
      tester,
      const NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'ru-up',
        proxy: {'name': 'ru-up', 'type': 'trojan', 'server': 'ru.example.com'},
      ),
      repo,
    );
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: " ru-up "\ntype: trojan\nserver: ru.example.com\nport: 8443\n'
        'password: fake\n';
    await tester.pump();
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();

    expect(find.text('host'), findsOneWidget);
    final node = repo.model.servers.whereType<NodeSource>().singleWhere(
      (s) => s.name == 'ru-up',
    );
    expect(node.proxy['port'], 8443);
    expect(node.proxy['name'], 'ru-up');
  });

  testWidgets('a group the form does not model can be deleted from its YAML', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        'proxy-groups:\n',
        'proxy-groups:\n  - {name: lb, type: load-balance, proxies: [ru-up]}\n',
      ),
    );
    final lb = repo.model.groups.whereType<RawGroup>().single;
    await _openFromHost(
      tester,
      GroupYamlScreen(
        profileId: sampleProfileId,
        group: lb,
        raw: GroupSpec(lb.spec.raw).raw,
      ),
      repo,
    );
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(repo.model.groups.map((g) => g.name), isNot(contains('lb')));
    expect(find.text('host'), findsOneWidget);
    expect(find.text('Удалено: lb'), findsOneWidget);
  });

  testWidgets('undo does not overwrite a change made since', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(find.byTooltip('Дублировать ru-up'));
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
    await _openFromHost(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo,
    );
    await tester.tap(find.byTooltip('Дублировать ru-up'));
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
    await tester.tap(find.byTooltip('Ещё: only'));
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
}
