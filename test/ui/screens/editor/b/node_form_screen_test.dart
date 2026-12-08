import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/b/node_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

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
    await tester.tap(find.byTooltip('Показать UUID'));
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
    expect(node['reality-opts'], {'public-key': 'FAKEKEY', 'short-id': 'abcd'});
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
}
