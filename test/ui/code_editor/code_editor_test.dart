import 'package:flint/enum/enum.dart';
import 'package:flint/ui/code_editor/code_editor.dart';
import 'package:flint/ui/code_editor/find_panel.dart';
import 'package:flint/ui/code_editor/selection_menu.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import '../iskra/iskra_host.dart';

void main() {
  late CodeLineEditingController code;
  late CodeFindController find_;

  setUp(() {
    code = CodeLineEditingController.fromText(
      'const main = (config) => {\n  return config;\n}',
    );
    find_ = CodeFindController(code);
  });

  tearDown(() {
    find_.dispose();
    code.dispose();
  });

  Future<void> pump(WidgetTester tester, Language language) async {
    // Wide enough for the whole selection menu.
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      iskraHost(
        SizedBox(
          height: 500,
          child: IskraCodeEditor(
            controller: code,
            find: find_,
            language: language,
          ),
        ),
      ),
    );
  }

  for (final (language, mode) in const [
    (Language.yaml, 'yaml'),
    (Language.javaScript, 'javascript'),
    (Language.json, 'json'),
  ]) {
    testWidgets('highlights ${language.name} in the Iskra colours', (
      tester,
    ) async {
      await pump(tester, language);
      final style = tester.widget<CodeEditor>(find.byType(CodeEditor)).style!;
      final t = IskraTokens.dark();
      expect(style.codeTheme!.languages.keys, [mode]);
      expect(style.codeTheme!.theme, codeTheme(t));
      expect(style.backgroundColor, t.surface);
      expect(style.fontFamily, IskraFonts.mono);
    });
  }

  test('keywords, strings and comments each have their colour', () {
    final t = IskraTokens.dark();
    final theme = codeTheme(t);
    expect(theme['keyword']!.color, t.tokKey);
    expect(theme['string']!.color, t.tokStr);
    expect(theme['number']!.color, t.tokNum);
    expect(theme['comment']!.color, t.text3);
  });

  testWidgets(
    'a hardware keyboard moves, jumps and selects on Android',
    (tester) async {
      await pump(tester, Language.javaScript);
      await tester.tap(find.byType(CodeEditor));
      await tester.pump();
      code.selection = const CodeLineSelection.collapsed(index: 1, offset: 5);

      Future<void> press(LogicalKeyboardKey key, {bool ctrl = false}) async {
        if (ctrl) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(key);
        if (ctrl) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
      }

      await press(LogicalKeyboardKey.end);
      expect(code.selection.extentIndex, 1);
      expect(code.selection.extentOffset, '  return config;'.length);
      await press(LogicalKeyboardKey.home);
      // Home goes to the code first, past the indent.
      expect(code.selection.extentOffset, 2);
      await press(LogicalKeyboardKey.arrowUp);
      expect(code.selection.extentIndex, 0);
      await press(LogicalKeyboardKey.end, ctrl: true);
      expect(code.selection.extentIndex, 2);
      expect(code.selection.extentOffset, 1);
      await press(LogicalKeyboardKey.home, ctrl: true);
      expect(
        code.selection,
        const CodeLineSelection.collapsed(index: 0, offset: 0),
      );
      await press(LogicalKeyboardKey.keyA, ctrl: true);
      expect(code.selection.baseIndex, 0);
      expect(code.selection.baseOffset, 0);
      expect(code.selection.extentIndex, 2);
      expect(code.selection.extentOffset, 1);
      // The text is as it was.
      expect(code.text, 'const main = (config) => {\n  return config;\n}');
      // The cursor's blink on Android starts after a moment.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('the search finds, steps and takes its options', (tester) async {
    await pump(tester, Language.javaScript);
    double panel() => tester.getSize(find.byType(CodeFindPanel)).height;
    expect(panel(), 0);
    find_.findMode();
    await tester.pump();
    expect(panel(), CodeFindPanel.height);

    find_.findInputController.text = 'config';
    for (var i = 0; i < 40 && find.text('1/2').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.text('1/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Next match'));
    await tester.pump();
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous match'));
    await tester.pump();
    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.text('Aa'));
    await tester.pump();
    expect(find_.value!.option.caseSensitive, isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Match case')),
      matchesSemantics(
        label: 'Match case',
        isButton: true,
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('.*'));
    await tester.pump();
    expect(find_.value!.option.regex, isTrue);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find_.value, isNull);
    expect(panel(), 0);
    // The editor's own short timers run out while it is there.
    await tester.pump(const Duration(milliseconds: 100));
  });

  for (final readOnly in [false, true]) {
    testWidgets('the selection menu ${readOnly ? 'only copies' : 'edits'}', (
      tester,
    ) async {
      await pump(tester, Language.javaScript);
      code.selection = const CodeLineSelection(
        baseIndex: 0,
        baseOffset: 0,
        extentIndex: 0,
        extentOffset: 5,
      );
      final menu = CodeSelectionMenu(readOnly: readOnly);
      menu.show(
        context: tester.element(find.byType(CodeEditor)),
        controller: code,
        anchors: const TextSelectionToolbarAnchors(
          primaryAnchor: Offset(100, 100),
        ),
        layerLink: LayerLink(),
        visibility: ValueNotifier(true),
      );
      await tester.pump();
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Select all'), findsOneWidget);
      expect(find.text('Paste'), readOnly ? findsNothing : findsOneWidget);
      expect(find.text('Cut'), readOnly ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Select all'));
      await tester.pump();
      expect(code.isAllSelected, isTrue);
      expect(find.text('Copy'), findsNothing);
    });
  }
}
