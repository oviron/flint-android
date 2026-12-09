import 'dart:async';

import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/b/group_form_screen.dart';
import 'package:flint/ui/screens/editor/b/list_form_screen.dart';
import 'package:flint/ui/screens/editor/b/node_form_screen.dart';
import 'package:flint/ui/screens/editor/b/nodes_screen.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:material_ui/material_ui.dart';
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
    await tester.tap(find.byTooltip('Дублировать ru-up'));
    await tester.pumpAndSettle();
    expect(
      repo.model.servers.map((s) => s.name),
      containsAll(['fresh', 'ru-up-2']),
    );
  });

  test('undo waits for a write in progress and then keeps it', () async {
    final repo = FakeProfileEditRepo();
    final dup = await editModel(repo, sampleProfileId, (m) {
      final node = m.servers.whereType<NodeSource>().last;
      return m.updateNode(node.name, {...node.proxy, 'port': 444});
    });
    expect(dup.written, isTrue);
    // Another edit is being written when undo comes in.
    repo.gate = Completer<void>();
    final other = repo.edit(
      sampleProfileId,
      (yaml) => yaml.replaceFirst('mode: rule', 'mode: global'),
    );
    final undo = repo.restore(
      sampleProfileId,
      expected: dup.after,
      previous: dup.before,
    );
    repo.gate!.complete();
    await other;
    expect((await undo).changed, isTrue);
    expect(repo.yaml, contains('mode: global'));
  });

  testWidgets('the profile YAML is not saved over a file changed meanwhile', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    repo.yaml = 'mode: rule\nupdated: true\n';
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'mode: direct\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(repo.yaml, 'mode: rule\nupdated: true\n');
    expect(
      find.text(
        'Профиль изменился, пока шло сохранение. Откройте его заново и '
        'повторите правку',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a refused node save stays on the form', (tester) async {
    final repo = FakeProfileEditRepo()..refusal = 'bad port';
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(
        of: find.ancestor(
          of: find.text('Порт'),
          matching: find.byType(IskraTextField),
        ),
        matching: find.byType(TextField),
      ),
      '444',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsOneWidget);
    expect(find.text('Ядро не приняло: bad port'), findsWidgets);
  });

  testWidgets('a node form saves only its edits onto a node updated since', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'qde-xhttp'),
      repo: repo,
    );
    // The subscription rotates the node's key while the form is open.
    repo.yaml = repo.yaml.replaceFirst(
      '00000000-0000-4000-8000-000000000001',
      '00000000-0000-4000-8000-0000000000ff',
    );
    final port = find.descendant(
      of: find.ancestor(
        of: find.text('Порт'),
        matching: find.byType(IskraTextField),
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(port, '8443');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final node = repo.model.servers.whereType<NodeSource>().singleWhere(
      (s) => s.name == 'qde-xhttp',
    );
    expect(node.proxy['port'], 8443);
    expect(node.proxy['uuid'], '00000000-0000-4000-8000-0000000000ff');
  });

  testWidgets('a node YAML is not saved over a node changed since', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    final stored = repo.model.servers
        .whereType<NodeSource>()
        .singleWhere((s) => s.name == 'ru-up')
        .proxy;
    await pumpEditorScreen(
      tester,
      NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'ru-up',
        proxy: stored,
        stored: stored,
      ),
      repo: repo,
    );
    repo.yaml = repo.yaml.replaceFirst('password: fake}', 'password: new}');
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: ru-up\ntype: trojan\nserver: ru.example.com\nport: 1\n'
        'password: fake\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Узел изменился, пока был открыт (обновилась подписка?). '
        'Откройте его заново',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, contains('password: new}'));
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

  testWidgets(
    'the exit group cannot be deleted while «Всё остальное» uses it',
    (tester) async {
      final repo = FakeProfileEditRepo();
      await pumpEditorScreen(
        tester,
        const GroupFormScreen(profileId: sampleProfileId, groupName: 'VPN'),
        repo: repo,
      );
      await tester.tap(find.byTooltip('Ещё: дублировать, удалить'));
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

  testWidgets('the YAML menu steps back one edit', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!;
    code.text = 'mode: global\n';
    await tester.pump();
    await tester.tap(find.byTooltip('Ещё: копировать, экспорт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Шаг назад'));
    await tester.pumpAndSettle();
    expect(code.text, sampleProfile);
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
    await tester.tap(find.byTooltip('Ещё: A'));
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
      await tester.tap(find.byTooltip('Ещё: дублировать, удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text(blocked), findsOneWidget);
      expect(repo.yaml, yaml);
    });

    testWidgets('keep its last node from being deleted', (tester) async {
      final repo = repoWithRule();
      await pumpEditorScreen(
        tester,
        const NodesScreen(profileId: sampleProfileId),
        repo: repo,
      );
      await tester.tap(find.byTooltip('Ещё: A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text(blocked), findsOneWidget);
      expect(repo.yaml, yaml);
    });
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
    await tester.tap(find.byTooltip('Дублировать A'));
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
    await tester.tap(find.byTooltip('Дублировать A'));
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

  testWidgets('Reality keys are hidden in their sheet until asked', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'qde-xhttp'),
      repo: repo,
    );
    await tester.tap(find.text('Reality'));
    await tester.pumpAndSettle();
    TextField field() => tester.widget<TextField>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
    );
    expect(field().obscureText, isTrue);
    await tester.tap(find.byTooltip('Показать Публичный ключ'));
    await tester.pump();
    expect(field().obscureText, isFalse);
  });
}
