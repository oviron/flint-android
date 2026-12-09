import 'package:flint/common/common.dart';
import 'package:flint/common/theme.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flint/ui/screens/editor/a/scenario_page.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import '../b/fakes.dart';
import 'harness.dart';

const _message =
    'Сценарии этого профиля используют якоря YAML — '
    'измените их в редакторе YAML';

// The scenarios stand far below the first screen of the file.
final _lines = [
  'proxy-groups:',
  '  - {name: Proxy, type: select, proxies: [DIRECT]}',
  for (var i = 0; i < 300; i++) '# filler $i',
  'sub-rules:',
  '  home: &shared',
  '    - DOMAIN,example.com,REJECT',
  '    - DOMAIN-SUFFIX,example.org,DIRECT',
  '  work: *shared',
  'rules:',
  '  - DOMAIN,example.net,REJECT',
  '  - MATCH,Proxy',
  '',
];
final _file = _lines.join('\n');

void main() {
  Future<FakeEditorIo> pump(WidgetTester tester, Widget page) => pumpEditor(
    tester,
    page,
    io: FakeEditorIo(RoutingModel.fromYaml(_file))..yaml = _file,
    overrides: [
      profileEditRepoProvider.overrideWithValue(FakeProfileEditRepo(_file)),
    ],
  );

  // What the app works out at its start.
  void measure(WidgetTester tester) {
    final context = tester.element(find.byType(Scaffold).first);
    globalState
      ..measure = Measure.of(context, 1)
      ..theme = CommonTheme.of(context, 1);
  }

  // The YAML is open with «sub-rules» on screen.
  Future<void> expectYamlAtScenarios(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(ProfileYamlScreen), findsOneWidget);
    final line = _lines.indexOf('sub-rules:');
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor));
    expect(code.controller!.selection.start.index, line);
    final position = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(CodeEditor),
            matching: find.byType(Scrollable),
          ),
        )
        .map((s) => s.position)
        .firstWhere((p) => p.axis == Axis.vertical && p.maxScrollExtent > 999);
    final top = 8 + line * 18.0 - position.pixels;
    expect(top, inInclusiveRange(0, position.viewportDimension - 18));
  }

  testWidgets('a scenario says where to change it, and opens it there', (
    tester,
  ) async {
    final io = await pump(
      tester,
      const ScenarioPage(profileId: profileId, name: 'work'),
    );
    measure(tester);
    await tester.drag(find.text('Домен и поддомены'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    expect(io.yaml, _file);
    // The rule is back on the screen.
    expect(find.text('Домен и поддомены'), findsOneWidget);

    await tester.tap(find.text('Открыть YAML'));
    await expectYamlAtScenarios(tester);
  });

  testWidgets('so does the sheet of a new rule', (tester) async {
    final io = await pump(
      tester,
      const ScenarioPage(profileId: profileId, name: 'work'),
    );
    measure(tester);
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'a.example');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Сохранить'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    expect(io.yaml, _file);
    await tester.ensureVisible(find.text('Открыть YAML'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть YAML'));
    await expectYamlAtScenarios(tester);
  });

  testWidgets('the profile\'s own rules are edited as usual', (tester) async {
    final io = await pump(tester, const RulesPage(profileId: profileId));
    await tester.drag(find.text('Домен'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Правило удалено'), findsOneWidget);
    expect(io.yaml, _file.replaceFirst('  - DOMAIN,example.net,REJECT\n', ''));
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.yaml, _file);
  });
}
