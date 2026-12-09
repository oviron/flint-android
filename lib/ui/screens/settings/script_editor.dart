import 'dart:async';
import 'dart:convert';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/code_editor/code_editor.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:re_editor/re_editor.dart';

import 'widgets.dart';

enum _ScriptMenu { undo, redo, importUrl, importFile }

/// A script: its name and its JavaScript. «Сохранить» hands both to
/// [onSave]; leaving asks [onLeave] whether that may happen. The code can be
/// taken from a link ([onRemoteDownload]) or a file ([onLocalImport]).
class ScriptEditorScreen extends StatefulWidget {
  final String title;
  final String content;
  final void Function(String title, String content) onSave;

  /// True when the screen may close.
  final Future<bool> Function(String title, String content) onLeave;
  final ValueChanged<String> onRemoteDownload;
  final VoidCallback onLocalImport;

  /// Picks the file «Из файла» loads; the system's picker when null.
  final Future<PickedFile?> Function()? pickFile;

  const ScriptEditorScreen({
    super.key,
    required this.title,
    required this.content,
    required this.onSave,
    required this.onLeave,
    required this.onRemoteDownload,
    required this.onLocalImport,
    this.pickFile,
  });

  @override
  State<ScriptEditorScreen> createState() => _ScriptEditorScreenState();
}

class _ScriptEditorScreenState extends State<ScriptEditorScreen> {
  late final _title = TextEditingController(text: widget.title)
    ..addListener(_changed);
  late final _code = CodeLineEditingController.fromText(widget.content)
    ..addListener(_changed);
  late final _find = IskraFindController(_code);

  // What the title, «Сохранить» and the menu show; the editor also notifies
  // moves of the cursor, which change none of them.
  late (bool, bool, bool, String) _shown = _now;

  (bool, bool, bool, String) get _now => (
    _code.text != widget.content || _title.text != widget.title,
    _code.canUndo,
    _code.canRedo,
    _title.text,
  );

  void _changed() {
    if (_now != _shown) setState(() => _shown = _now);
  }

  @override
  void dispose() {
    _title.dispose();
    _find.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _fromFile() async {
    final PickedFile? file;
    try {
      file = await (widget.pickFile ?? picker.pickFile)();
    } catch (e) {
      if (mounted) _fail(errorText(e));
      return;
    }
    if (file == null || !mounted) return;
    final String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException catch (e) {
      _fail(errorText(e));
      return;
    }
    _code.text = text;
    widget.onLocalImport();
  }

  Future<void> _fromUrl() async {
    final l10n = AppLocalizations.of(context);
    final url = await showSetInputDialog(
      context,
      title: l10n.importUrl,
      field: SetField(
        label: l10n.url,
        mono: true,
        keyboardType: TextInputType.url,
        validator: (v) => v.isEmpty
            ? l10n.setErrorEmpty
            : v.isUrl
            ? null
            : l10n.setErrorUrl,
      ),
    );
    if (url == null) return;
    try {
      final content = (await request.getTextResponseForUrl(url)).data;
      if (!mounted) return;
      if (content == null) {
        _fail(l10n.nullTip(l10n.content));
        return;
      }
      _code.text = content;
      widget.onRemoteDownload(url);
    } catch (e) {
      if (mounted) _fail(errorText(e));
    }
  }

  void _fail(String message) => showIskraToast(
    context,
    message,
    icon: IskraIcons.error,
    tone: IskraTone.danger,
  );

  Future<void> _leave() async {
    final close = await widget.onLeave(_title.text, _code.text);
    if (close && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (dirty, canUndo, canRedo, _) = _now;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: _title.text.trim().isEmpty ? l10n.unnamed : _title.text,
          subtitle: l10n.setScripts,
          onBack: () => unawaited(_leave()),
          actions: [
            IskraIconButton(
              icon: IskraIcons.search,
              tooltip: l10n.edBFind,
              onPressed: _find.findMode,
            ),
            IskraMenuButton<_ScriptMenu>(
              items: [
                IskraMenuItem(
                  value: _ScriptMenu.undo,
                  label: l10n.edBUndoStep,
                  icon: IskraIcons.undo,
                  enabled: canUndo,
                ),
                IskraMenuItem(
                  value: _ScriptMenu.redo,
                  label: l10n.edBRedoStep,
                  icon: IskraIcons.refresh,
                  enabled: canRedo,
                ),
                const IskraMenuItem.separator(),
                IskraMenuItem(
                  value: _ScriptMenu.importUrl,
                  label: l10n.importUrl,
                  icon: IskraIcons.link,
                ),
                IskraMenuItem(
                  value: _ScriptMenu.importFile,
                  label: l10n.importFile,
                  icon: IskraIcons.file,
                ),
              ],
              onSelected: (item) => switch (item) {
                _ScriptMenu.undo => _code.undo(),
                _ScriptMenu.redo => _code.redo(),
                _ScriptMenu.importUrl => unawaited(_fromUrl()),
                _ScriptMenu.importFile => unawaited(_fromFile()),
              },
            ),
          ],
        ),
        bottom: IskraDock(
          children: [
            IskraButton.primary(
              label: l10n.actionSave,
              large: true,
              onPressed: dirty
                  ? () => widget.onSave(_title.text, _code.text)
                  : null,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                IskraSpace.s1,
                IskraSpace.pageX,
                IskraSpace.s3,
              ),
              child: IskraTextField(
                label: l10n.setScriptName,
                hint: l10n.unnamed,
                controller: _title,
                inputFormatters: [LengthLimitingTextInputFormatter(20)],
              ),
            ),
            Expanded(
              child: IskraCodeEditor(
                controller: _code,
                find: _find,
                language: Language.javaScript,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
