import 'dart:typed_data';

import 'package:flint/common/picker.dart';
import 'package:flint/ui/code_editor/code_editor.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/script_editor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import '../../iskra/iskra_host.dart';
import '../../finders.dart';

void main() {
  late List<(String, String)> saved;
  late List<(String, String)> left;
  late bool mayLeave;

  setUp(() {
    saved = [];
    left = [];
    mayLeave = true;
  });

  Future<void> pump(
    WidgetTester tester, {
    Future<PickedFile?> Function()? pickFile,
  }) async {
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
                  pickFile: pickFile,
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
    await tester.tap(findTooltip('Back'));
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
    await tester.tap(findTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Step back'));
    await tester.pumpAndSettle();
    expect(code(tester).text, 'const main = (config) => config;');
  });

  testWidgets('the title follows the name as it is typed', (tester) async {
    await pump(tester);
    final field = find.descendant(
      of: find.byType(IskraTextField),
      matching: find.byType(TextField),
    );
    for (final name in ['M', 'My', 'MyScript']) {
      await tester.enterText(field, name);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(IskraAppBar),
          matching: find.text(name),
        ),
        findsOneWidget,
        reason: name,
      );
    }
  });

  for (final (bytes, shown) in [
    (Uint8List.fromList('// from a file'.codeUnits), '// from a file'),
    (Uint8List.fromList([0xff, 0xfe, 0x00]), null),
  ]) {
    testWidgets(
      'a file ${shown == null ? 'not in UTF-8 is refused' : 'loads'}',
      (tester) async {
        await pump(
          tester,
          pickFile: () async => PickedFile(name: 'x.js', bytes: bytes),
        );
        await tester.tap(findTooltip('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import from file'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(code(tester).text, shown ?? 'const main = (config) => config;');
        if (shown == null) {
          expect(find.byType(SnackBar), findsOneWidget);
        }
      },
    );
  }

  testWidgets('a file that cannot be picked is said, the script kept', (
    tester,
  ) async {
    await pump(tester, pickFile: () async => throw 'too large');
    await tester.tap(findTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(code(tester).text, 'const main = (config) => config;');
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
