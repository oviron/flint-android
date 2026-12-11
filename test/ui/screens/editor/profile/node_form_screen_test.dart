import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/node_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../../finders.dart';

Map<String, dynamic> _node(FakeProfileEditRepo repo, String name) => repo
    .model
    .servers
    .whereType<NodeSource>()
    .singleWhere((s) => s.name == name)
    .proxy;

Finder _field(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(IskraTextField));

void main() {
  testWidgets('shows a VLESS Reality node with its secrets hidden', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'qde-xhttp'),
      repo: repo,
    );
    expect(find.text('Узел · Mobile.yaml'), findsOneWidget);
    expect(find.text('YAML'), findsOneWidget);
    expect(find.text('Название'), findsOneWidget);
    expect(find.text('Адрес'), findsOneWidget);
    expect(find.text('VLESS'), findsOneWidget);
    expect(find.text('ШИФРОВАНИЕ'), findsOneWidget);
    expect(find.text('Имя сервера (SNI)'), findsOneWidget);
    expect(find.text('cdn.example.com'), findsOneWidget);
    expect(find.text('Ключ и short-id: ••••••••'), findsOneWidget);
    expect(find.text('Транспорт'), findsOneWidget);
    expect(find.text('xhttp · путь /qde · режим auto'), findsOneWidget);

    final uuid = tester.widget<TextField>(
      find.descendant(of: _field('UUID'), matching: find.byType(TextField)),
    );
    expect(uuid.obscureText, isTrue);
    await tester.tap(findTooltip('Показать UUID'));
    await tester.pump();
    final shown = tester.widget<TextField>(
      find.descendant(of: _field('UUID'), matching: find.byType(TextField)),
    );
    expect(shown.obscureText, isFalse);
  });

  testWidgets('saving an edit keeps the fields the form does not show', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'qde-xhttp'),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(of: _field('Порт'), matching: find.byType(TextField)),
      '8443',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final node = _node(repo, 'qde-xhttp');
    expect(node['port'], 8443);
    expect(node['smux'], {'enabled': true});
    expect(node['reality-opts'], {
      'public-key': 'A-made_up-Reality-key-of-43-characters-0000',
      'short-id': 'abcd',
    });
    expect(node['xhttp-opts'], {'path': '/qde', 'mode': 'auto'});
  });

  testWidgets('a rename updates the groups that use the node', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(of: _field('Название'), matching: find.byType(TextField)),
      'ru-main',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final vpn = repo.model.groups.first as SmartGroup;
    expect(vpn.members, ['qde', 'ru-main']);
  });

  testWidgets('a refusal keeps the draft and says what the core said', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo()..refusal = 'bad port';
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(of: _field('Порт'), matching: find.byType(TextField)),
      '444',
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло: bad port'), findsOneWidget);
    expect(find.text('444'), findsOneWidget);
    expect(_node(repo, 'ru-up')['port'], 443);
  });

  testWidgets('a taken name and an empty address are caught before saving', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    expect(find.text('Новый узел'), findsOneWidget);
    await tester.enterText(
      find.descendant(of: _field('Название'), matching: find.byType(TextField)),
      'qde',
    );
    await tester.enterText(
      find.descendant(of: _field('UUID'), matching: find.byType(TextField)),
      '00000000-0000-4000-8000-00000000000a',
    );
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Такое имя уже есть'), findsOneWidget);
    expect(find.text('Введите адрес'), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a manual node is added to the profile', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(of: _field('Название'), matching: find.byType(TextField)),
      'hand-made',
    );
    await tester.enterText(
      find.descendant(of: _field('Адрес'), matching: find.byType(TextField)),
      '192.0.2.1',
    );
    await tester.enterText(
      find.descendant(of: _field('UUID'), matching: find.byType(TextField)),
      '00000000-0000-4000-8000-00000000000a',
    );
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_node(repo, 'hand-made'), {
      'name': 'hand-made',
      'type': 'vless',
      'server': '192.0.2.1',
      'port': 443,
      'uuid': '00000000-0000-4000-8000-00000000000a',
    });
  });

  testWidgets('leaving with changes asks to save', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: repo,
    );
    await tester.enterText(
      find.descendant(of: _field('Порт'), matching: find.byType(TextField)),
      '444',
    );
    await tester.pump();
    final state = tester.state<NavigatorState>(find.byType(Navigator).first);
    await state.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
  });

  testWidgets('a Shadowsocks node without a cipher is not saved', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    Future<void> fill(String label, String text) async {
      await tester.enterText(
        find.descendant(of: _field(label), matching: find.byType(TextField)),
        text,
      );
      await tester.pump();
    }

    bool canSave() =>
        tester
            .widget<IskraButton>(find.widgetWithText(IskraButton, 'Сохранить'))
            .onPressed !=
        null;

    await tester.tap(find.text('VLESS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shadowsocks'));
    await tester.pumpAndSettle();
    await fill('Название', 'shadow');
    await fill('Адрес', '192.0.2.1');
    await fill('Пароль', 'made-up');
    // Not a mistake until it is to be saved.
    expect(find.text('Нужно для этого протокола'), findsNothing);
    await fill('Порт', '443');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Нужно для этого протокола'), findsOneWidget);
    expect(canSave(), isFalse);
    expect(repo.writes, 0);

    // Saving on the way out does not get around it.
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(repo.yaml, sampleProfile);
    expect(repo.writes, 0);

    await tester.tap(find.text('Шифр'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2022-blake3-aes-128-gcm'));
    await tester.pumpAndSettle();
    expect(find.text('Ключ не подходит к этому шифру'), findsOneWidget);
    expect(canSave(), isFalse);

    await tester.tap(find.text('Шифр'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('aes-128-gcm'));
    await tester.pumpAndSettle();
    expect(canSave(), isTrue);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_node(repo, 'shadow')['cipher'], 'aes-128-gcm');
  });

  testWidgets('a new node is not called wrong before it is filled in', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId),
      repo: repo,
    );
    const needed = 'Нужно для этого протокола';
    final uuid = find.descendant(
      of: _field('UUID'),
      matching: find.byType(TextField),
    );
    expect(find.text(needed), findsNothing);
    await tester.enterText(uuid, 'a');
    await tester.pump();
    expect(find.text(needed), findsNothing);
    // Filled in and emptied again, it is.
    await tester.enterText(uuid, '');
    await tester.pump();
    expect(find.text(needed), findsOneWidget);
    expect(repo.writes, 0);
  });

  testWidgets('a stored node says at once what it lacks', (tester) async {
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: FakeProfileEditRepo(
        sampleProfile.replaceFirst(', password: fake}', '}'),
      ),
    );
    expect(find.text('Нужно для этого протокола'), findsOneWidget);
  });

  testWidgets('a malformed Reality key is not saved', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'qde-xhttp'),
      repo: repo,
    );
    VoidCallback? save() => tester
        .widget<IskraButton>(find.widgetWithText(IskraButton, 'Сохранить'))
        .onPressed;
    expect(save(), isNotNull);
    await tester.tap(find.text('Reality'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'made-up');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    // The short id, left as it is.
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.text('Ключ Reality — 43 символа base64url'), findsOneWidget);
    expect(save(), isNull);
    expect(repo.yaml, sampleProfile);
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

  testWidgets('a node gone since the form opened is not saved as a new one', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'ru-up'),
      repo: repo,
    );
    // A subscription update renamed the node meanwhile.
    repo.yaml = repo.yaml.replaceAll('ru-up', 'ru-up-2');
    final before = repo.yaml;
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
    await tester.pumpAndSettle();
    expect(repo.yaml, before);
    expect(find.text('Не сохранено'), findsOneWidget);
    expect(
      find.text(
        'Узел изменился, пока был открыт (обновилась подписка?). '
        'Откройте его заново',
      ),
      findsWidgets,
    );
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
    await tester.tap(findTooltip('Показать Публичный ключ'));
    await tester.pump();
    expect(field().obscureText, isFalse);
  });
}
