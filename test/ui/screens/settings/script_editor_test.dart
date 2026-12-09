import 'package:flint/ui/code_editor/code_editor.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/script_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import '../../iskra/iskra_host.dart';

void main() {
  late List<(String, String)> saved;
  late List<(String, String)> left;
  late bool mayLeave;

  setUp(() {
    saved = [];
    left = [];
    mayLeave = true;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      iskraHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ScriptEditorScreen(
                  title: 'tidy',
                  content: 'const main = (config) => config;',
                  onSave: (title, content) => saved.add((title, content)),
                  onLeave: (title, content) async {
                    left.add((title, content));
                    return mayLeave;
                  },
                  onRemoteDownload: (_) {},
                  onLocalImport: () {},
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  CodeLineEditingController code(WidgetTester tester) =>
      tester.widget<IskraCodeEditor>(find.byType(IskraCodeEditor)).controller;

  bool canSave(WidgetTester tester) =>
      tester
          .widget<IskraButton>(find.widgetWithText(IskraButton, 'Save'))
          .onPressed !=
      null;

  testWidgets('a script is JavaScript, named, and saved once changed', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('tidy'), findsWidgets);
    expect(
      tester.widget<IskraCodeEditor>(find.byType(IskraCodeEditor)).language,
      Language.javaScript,
    );
    expect(canSave(tester), isFalse);

    await tester.enterText(
      find.descendant(
        of: find.byType(IskraTextField),
        matching: find.byType(TextField),
      ),
      'tidy-up',
    );
    await tester.pump();
    expect(canSave(tester), isTrue);
    code(tester).text = '// new';
    await tester.pump();
    await tester.tap(find.text('Save'));
    expect(saved, [('tidy-up', '// new')]);
  });

  testWidgets('the name is at most 20 letters', (tester) async {
    await pump(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(IskraTextField),
        matching: find.byType(TextField),
      ),
      'a' * 30,
    );
    await tester.pump();
    expect(find.text('a' * 20), findsWidgets);
  });

  testWidgets('leaving asks first and stays when told to', (tester) async {
    await pump(tester);
    mayLeave = false;
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(left, [('tidy', 'const main = (config) => config;')]);
    expect(find.byType(ScriptEditorScreen), findsOneWidget);

    mayLeave = true;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(left, hasLength(2));
    expect(find.byType(ScriptEditorScreen), findsNothing);
  });

  testWidgets('undo and redo are in the menu', (tester) async {
    await pump(tester);
    code(tester).text = 'x';
    await tester.pump();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Step back'));
    await tester.pumpAndSettle();
    expect(code(tester).text, 'const main = (config) => config;');
  });
}
