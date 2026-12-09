import 'package:flint/common/error_text.dart';
import 'package:flint/common/measure.dart';
import 'package:flint/common/theme.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/screens/editor/b/node_form_screen.dart';
import 'package:flint/ui/screens/editor/b/nodes_screen.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';
import 'package:yaml/yaml.dart';

import 'fakes.dart';
import '../../../finders.dart';

const _secret = 's3cr3t-k3y';

const _message =
    'Раздел «proxies» этого профиля использует якоря YAML — '
    'измените его в редакторе YAML';

// The second node is the first one's copy through an anchor.
final _lines = [
  for (var i = 0; i < 200; i++) '# filler $i',
  'proxies:',
  '  - &main',
  '    {name: main, type: trojan, server: main.example, port: 443, password: $_secret}',
  '  - {name: spare, type: trojan, server: spare.example, port: 443, password: $_secret}',
  'backup: *main',
  'proxy-groups:',
  '  - {name: Proxy, type: select, proxies: [spare]}',
  'rules:',
  '  - MATCH,Proxy',
  '',
];
final _file = _lines.join('\n');

void main() {
  // Everything printed to the log while a test runs.
  final logged = <String>[];

  void capture() {
    final print = debugPrint;
    logged.clear();
    debugPrint = (text, {wrapWidth}) => logged.add(text ?? '');
    addTearDown(() => debugPrint = print);
  }

  // What is on screen and in the log names no key; fields that hold one are
  // not messages.
  void expectNoSecret(WidgetTester tester) {
    final shown = [
      for (final t in tester.widgetList<Text>(find.byType(Text)))
        t.data ?? t.textSpan?.toPlainText() ?? '',
    ];
    expect([...shown, ...logged].where((t) => t.contains(_secret)), isEmpty);
  }

  Future<void> openYaml(WidgetTester tester) async {
    // What the app works out at its start.
    final context = tester.element(find.byType(Scaffold).first);
    globalState
      ..measure = Measure.of(context, 1)
      ..theme = CommonTheme.of(context, 1);
    await tester.tap(find.text('Открыть YAML'));
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(ProfileYamlScreen), findsOneWidget);
    expect(
      tester
          .widget<CodeEditor>(find.byType(CodeEditor))
          .controller!
          .selection
          .start
          .index,
      _lines.indexOf('proxies:'),
    );
  }

  testWidgets('a node that cannot be deleted says where to do it', (
    tester,
  ) async {
    capture();
    final repo = FakeProfileEditRepo(_file);
    await pumpEditorScreen(
      tester,
      const NodesScreen(profileId: sampleProfileId),
      repo: repo,
    );
    await tester.tap(findTooltip('Ещё: main'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    expect(repo.yaml, _file);
    expectNoSecret(tester);
    expect(tester.takeException(), isNull);
    await openYaml(tester);
    debugPrint = debugPrintSynchronously;
  });

  testWidgets('so does the form of a node', (tester) async {
    capture();
    final repo = FakeProfileEditRepo(_file);
    await pumpEditorScreen(
      tester,
      const NodeFormScreen(profileId: sampleProfileId, nodeName: 'main'),
      repo: repo,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'main.example'),
      'new.example',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsOneWidget);
    expect(find.text(_message), findsOneWidget);
    expect(repo.yaml, _file);
    expectNoSecret(tester);
    expect(tester.takeException(), isNull);
    await openYaml(tester);
    debugPrint = debugPrintSynchronously;
  });

  testWidgets('a value taken for a YAML tag is not shown', (tester) async {
    capture();
    await pumpEditorScreen(
      tester,
      const NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'main',
        proxy: {'name': 'main', 'type': 'trojan'},
      ),
      repo: FakeProfileEditRepo(_file),
    );
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: main\npassword: !!$_secret\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Значение в строке 2 начинается с «!» — возьмите его в кавычки',
      ),
      findsOneWidget,
    );
    expectNoSecret(tester);
    // Nor does a break of the YAML around a value.
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: main\npassword: {$_secret: [\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ошибка YAML: строка '), findsOneWidget);
    expectNoSecret(tester);
    debugPrint = debugPrintSynchronously;
  });

  for (final (name, screen) in [
    (
      'a node',
      const NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'main',
        proxy: {'name': 'main', 'type': 'trojan'},
      ),
    ),
    ('the profile', const ProfileYamlScreen(profileId: sampleProfileId)),
  ]) {
    testWidgets('$name with a value read as a tag is not saved', (
      tester,
    ) async {
      capture();
      final repo = FakeProfileEditRepo(_file);
      await pumpEditorScreen(tester, screen, repo: repo);
      const typed = 'name: main\ntype: trojan\npassword: !$_secret\n';
      final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
      code.controller!.text = typed;
      await tester.pump();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Значение в строке 3 начинается с «!» — возьмите его в кавычки',
        ),
        findsOneWidget,
      );
      expect(code.controller!.text, typed);
      expect(repo.yaml, _file);
      expectNoSecret(tester);
      debugPrint = debugPrintSynchronously;
    });
  }

  test('a value that begins with «!» is quoted when the form writes it', () {
    for (final value in ['!$_secret', '!!x', '! x', '&x', '*x', '#x']) {
      final m = RoutingModel.fromYaml(sampleProfile);
      final node = m.servers.whereType<NodeSource>().last;
      final next = m.updateNode(node.name, {...node.proxy, 'password': value});
      final written = patchProfile(
        sampleProfile,
        before: m.sectionsToYaml(sampleProfile),
        after: next.sectionsToYaml(sampleProfile),
      );
      expect(yamlTagProblem(written), isNull);
      final back = RoutingModel.fromYaml(written);
      expect(
        back.servers.whereType<NodeSource>().last.proxy['password'],
        value,
      );
      // And as the YAML of the node shows it.
      expect(
        (loadYaml(yaml.encode({'password': value})) as Map)['password'],
        value,
      );
    }
  });

  test('a value in quotes is read as written, a tag anywhere is refused', () {
    expect(yamlTagProblem('a: "!x"\nb: \'!y\'\nd: x !y\ne: |\n  !x\n'), isNull);
    // The tags of the core schema, which the core reads too.
    expect(
      yamlTagProblem(
        'a: !!str 5\nb: !!str ""\nc: !!int 7\nd: !!float 1.5\ne: !!bool true\n'
        'f: !!null\ng: !!seq [1]\nh: !!map {i: 1}\n'
        'j: !<tag:yaml.org,2002:str> 8\nk: !!str 001234\n',
      ),
      isNull,
    );
    for (final (text, line) in [
      ('a: 1\nb: [1, !x 2]\n', 2),
      ('a: 1\nb: !!abc\n', 2),
      ('a: 1\nb: !!$_secret x\n', 2),
      ('a: 1\n\nb: !!binary abc\n', 3),
      ('a: !!int x\n', 1),
      ('a: !<tag:x> y\n', 1),
      ('a: !<tag:yaml.org,2002:binary> y\n', 1),
      ('a: !abc\n', 1),
      ('a: !! x\n', 1),
      ('a: ! x\n', 1),
      ('a: !e!x y\n', 1),
    ]) {
      expect(yamlTagProblem(text), (line: line, empty: false), reason: text);
    }
  });

  test('a core tag with no value after it is refused too', () {
    for (final (text, line) in [
      ('a: 1\npassword: !!str\n', 2),
      ('a: !!str   # empty\n', 1),
      ('a: [1, !!str ]\n', 1),
      ('a: !<tag:yaml.org,2002:str>\n', 1),
    ]) {
      expect(yamlTagProblem(text), (line: line, empty: true), reason: text);
    }
    expect(yamlTagProblem('a: !!str 001234\nb: !!str ""\nc: !!null\n'), isNull);
  });

  test('an anchor next to a tag changes none of it', () {
    for (final (text, line, empty) in [
      ('a: 1\npassword: !!str &auth\nb: *auth\n', 2, true),
      ('a: 1\npassword: &auth !!str\nb: *auth\n', 2, true),
      ('password: !!str\n  # mine\n  &auth\n', 1, true),
      ('password: &auth !abc\n', 1, false),
      ('password: &auth !!abc x\n', 1, false),
      ('{a: &x !!str , b: 1}\n', 1, true),
    ]) {
      expect(yamlTagProblem(text), (line: line, empty: empty), reason: text);
    }
    for (final text in [
      'password: !!str &auth ""\nb: *auth\n',
      'password: &auth !!str ""\n',
      "password: !!str &auth ''\n",
      'password: &auth !!str x\nb: *auth\n',
      'password: !!str &auth |\n  x\n',
      'password: &auth\nb: *auth\n',
      'password: &auth "!x"\n',
    ]) {
      expect(yamlTagProblem(text), isNull, reason: text);
    }
  });

  testWidgets('a password left with only its tag is not saved', (tester) async {
    final repo = FakeProfileEditRepo(sampleProfile);
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    const typed = 'x-hy: {password: !!str}\n$sampleProfile';
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    code.controller!.text = typed;
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text('В строке 1 после тега нет значения — допишите его в кавычках'),
      findsOneWidget,
    );
    expect(code.controller!.text, typed);
    expect(repo.yaml, sampleProfile);
  });

  test('a value the parser breaks on is refused, not thrown', () {
    for (final (text, line) in [
      ('a: !!int\n', 1),
      ('a: 1\nb: !!float # empty\n', 2),
      ('a: 1\nb: [1, !!int ]\n', 2),
    ]) {
      expect(yamlTagProblem(text), (line: line, empty: true), reason: text);
    }
  });

  test('an alias is read once however often it is used', () {
    expect(yamlTagProblem('a: &x [1]\nb: [*x, *x]\n'), isNull);
    expect(yamlTagProblem('a: &x [!abc]\nb: [*x, *x]\n'), (
      line: 1,
      empty: false,
    ));
  });

  test('a collection inside itself is left to the parser to refuse', () {
    expect(yamlTagProblem('a: &x [*x, !abc]\n'), isNull);
  });

  test('a long core tag reads as the short one in a node too', () async {
    const node =
        'name: main\ntype: trojan\nport: !<tag:yaml.org,2002:int> 443\n'
        'password: !<tag:yaml.org,2002:str> 001234\n';
    expect(yamlTagProblem(node), isNull);
    final parsed = parseYamlMap(
      node,
      await AppLocalizations.load(const Locale('ru')),
    );
    expect(parsed.error, isNull);
    expect(parsed.map, {
      'name': 'main',
      'type': 'trojan',
      'port': 443,
      'password': '001234',
    });
  });

  testWidgets('a save that throws leaves the draft and the button', (
    tester,
  ) async {
    var saves = 0;
    await pumpEditorScreen(
      tester,
      YamlEditorScreen(
        title: 't',
        subtitle: 's',
        load: () async => 'a: 1\n',
        save: (text, _) async {
          saves++;
          throw RangeError('password: $_secret');
        },
      ),
      repo: FakeProfileEditRepo(),
    );
    await tester.pumpAndSettle();
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    code.controller!.text = 'a: !!int\n';
    await tester.pump();
    for (var i = 1; i <= 2; i++) {
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(saves, i);
      expect(find.text('Не сохранено'), findsOneWidget);
      expect(code.controller!.text, 'a: !!int\n');
    }
    expectNoSecret(tester);
  });

  testWidgets('a refusal goes once the draft is the saved text again', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(sampleProfile);
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    code.controller!.text = 'a: !abc\n$sampleProfile';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsOneWidget);
    // Still a draft of its own: the reason stays.
    code.controller!.text = 'b: !abc\n$sampleProfile';
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsOneWidget);
    code.controller!.text = sampleProfile;
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsNothing);
  });

  testWidgets('a node whose value the parser breaks on is not saved', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(_file);
    await pumpEditorScreen(
      tester,
      const NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'main',
        proxy: {'name': 'main', 'type': 'trojan'},
      ),
      repo: repo,
    );
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    code.controller!.text = 'name: main\ntype: trojan\nport: !!int\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text('В строке 3 после тега нет значения — допишите его в кавычках'),
      findsOneWidget,
    );
    expect(repo.yaml, _file);
    // The button works again.
    code.controller!.text = 'name: main\ntype: trojan\nport: "!!int"\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('после тега'), findsNothing);
  });

  testWidgets('a profile with tags of the core schema saves unchanged', (
    tester,
  ) async {
    final tagged = sampleProfile.replaceFirst(
      'proxies:',
      'x-imported: {name: !!str 7, port: !!int 443, on: !!bool true}\nproxies:',
    );
    expect(tagged, isNot(sampleProfile));
    final repo = FakeProfileEditRepo(tagged);
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    final edited = tagged.replaceFirst('x-imported:', '# mine\nx-imported:');
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        edited;
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Не сохранено'), findsNothing);
    expect(repo.yaml, edited);
  });

  testWidgets('a profile whose password would come out empty is not saved', (
    tester,
  ) async {
    capture();
    final repo = FakeProfileEditRepo(sampleProfile);
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    final typed = [
      'proxies:',
      '  - name: hy',
      '    type: hysteria2',
      '    server: hy.example',
      '    port: 443',
      '    password: !!$_secret',
      sampleProfile,
    ].join('\n');
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    code.controller!.text = typed;
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Значение в строке 6 начинается с «!» — возьмите его в кавычки',
      ),
      findsOneWidget,
    );
    expect(code.controller!.text, typed);
    expect(repo.yaml, sampleProfile);
    expect(repo.writes, 0);
    expectNoSecret(tester);
    debugPrint = debugPrintSynchronously;
  });

  test('an edit that fails in any way names no key', () async {
    final repo = FakeProfileEditRepo(_file);
    final result = await repo.edit(
      sampleProfileId,
      (yaml) => throw ArgumentError.value(yaml, 'yaml'),
    );
    expect(result.error, isNotNull);
    expect(result.error, isNot(contains(_secret)));
    expect(result.error, errorText(ArgumentError('')));
  });
}
