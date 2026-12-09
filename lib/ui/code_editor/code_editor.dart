import 'package:flint/enum/enum.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:re_editor/re_editor.dart';
import 'package:re_highlight/languages/javascript.dart';
import 'package:re_highlight/languages/json.dart';
import 'package:re_highlight/languages/yaml.dart';

import 'find_controller.dart';
import 'find_panel.dart';
import 'selection_menu.dart';

export 'find_controller.dart' show IskraFindController;

/// The code editor of the app: YAML, JavaScript or JSON in the Iskra colours,
/// with line numbers, folds, the search panel and the selection menu. The
/// screen owns [controller] and [find]; its search button opens the panel
/// with `find.findMode()`.
class IskraCodeEditor extends StatefulWidget {
  final CodeLineEditingController controller;
  final IskraFindController find;
  final bool readOnly;
  final Language language;

  const IskraCodeEditor({
    super.key,
    required this.controller,
    required this.find,
    required this.language,
    this.readOnly = false,
  });

  @override
  State<IskraCodeEditor> createState() => _IskraCodeEditorState();
}

class _IskraCodeEditorState extends State<IskraCodeEditor> {
  late final _menu = CodeSelectionMenu(readOnly: widget.readOnly);
  late final MatchKeeper _matches;
  final _focus = FocusNode(debugLabel: 'IskraCodeEditor');

  @override
  void initState() {
    super.initState();
    _matches = MatchKeeper(widget.find, widget.controller);
    _focus.onKeyEvent = _keys;
  }

  // A hardware keyboard moves the cursor and selects: on Android the editor
  // itself takes only Backspace and Enter. The arrows, Home and End (with
  // Ctrl, the start and end of the text) and Ctrl+A.
  KeyEventResult _keys(FocusNode _, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.logicalKeysPressed.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    final c = widget.controller;
    final ctrl = keyboard.isControlPressed || keyboard.isMetaPressed;
    final VoidCallback? run = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => () => c.moveCursor(AxisDirection.up),
      LogicalKeyboardKey.arrowDown => () => c.moveCursor(AxisDirection.down),
      LogicalKeyboardKey.arrowLeft => () => c.moveCursor(AxisDirection.left),
      LogicalKeyboardKey.arrowRight => () => c.moveCursor(AxisDirection.right),
      LogicalKeyboardKey.home =>
        ctrl ? c.moveCursorToPageStart : c.moveCursorToLineStart,
      LogicalKeyboardKey.end =>
        ctrl ? c.moveCursorToPageEnd : c.moveCursorToLineEnd,
      LogicalKeyboardKey.keyA when ctrl => c.selectAll,
      _ => null,
    };
    if (run == null) return KeyEventResult.ignored;
    run();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _menu.hide(context);
    // Before the screen disposes of the find controller.
    _matches.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: IskraRadius.all(IskraRadius.m),
        border: Border.all(color: t.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: CodeEditor(
        controller: widget.controller,
        findController: widget.find,
        focusNode: _focus,
        readOnly: widget.readOnly,
        autofocus: false,
        autocompleteSymbols: !widget.readOnly,
        toolbarController: _menu,
        findBuilder: (_, _, _) => CodeFindPanel(controller: widget.find),
        padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
        indicatorBuilder: (_, editing, chunk, notifier) => Row(
          children: [
            DefaultCodeLineNumber(
              controller: editing,
              notifier: notifier,
              textStyle: IskraType.monoS.copyWith(color: t.text3),
            ),
            DefaultCodeChunkIndicator(
              width: 16,
              controller: chunk,
              notifier: notifier,
            ),
          ],
        ),
        style: CodeEditorStyle(
          fontSize: IskraType.monoS.fontSize,
          fontFamily: IskraFonts.mono,
          textColor: t.text,
          backgroundColor: t.surface,
          cursorColor: t.accent,
          selectionColor: t.accentSoft,
          codeTheme: CodeHighlightTheme(
            languages: {
              switch (widget.language) {
                Language.yaml => 'yaml',
                Language.javaScript => 'javascript',
                Language.json => 'json',
              }: CodeHighlightThemeMode(
                mode: switch (widget.language) {
                  Language.yaml => langYaml,
                  Language.javaScript => langJavascript,
                  Language.json => langJson,
                },
              ),
            },
            theme: codeTheme(t),
          ),
        ),
      ),
    );
  }
}

/// The colours of code in the Iskra tokens, for the scopes `re_highlight`
/// gives YAML, JavaScript and JSON.
Map<String, TextStyle> codeTheme(IskraTokens t) {
  TextStyle c(Color color) => TextStyle(color: color);
  return {
    'root': c(t.text),
    'attr': c(t.tokKey),
    'attribute': c(t.tokKey),
    'property': c(t.tokKey),
    'keyword': c(t.tokKey),
    'title': c(t.tokKey),
    'title.function': c(t.tokKey),
    'title.class': c(t.tokKey),
    'string': c(t.tokStr),
    'regexp': c(t.tokStr),
    'subst': c(t.text),
    'number': c(t.tokNum),
    'literal': c(t.tokBool),
    'built_in': c(t.tokBool),
    'variable.language': c(t.tokBool),
    'bullet': c(t.tokPunct),
    'meta': c(t.tokPunct),
    'punctuation': c(t.tokPunct),
    'operator': c(t.tokPunct),
    'type': c(t.tokPunct),
    'params': c(t.text),
    'comment': c(t.text3),
  };
}
