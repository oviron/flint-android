import 'package:collection/collection.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor/context_menu_controller.dart';
import 'package:flint/pages/editor/find_panel.dart';
import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/b/common.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_editor/re_editor.dart';
import 'package:re_highlight/languages/yaml.dart';
import 'package:yaml/yaml.dart';

enum _YamlMenu { undo, redo, copy, export, delete }

/// What a YAML save ended with: an error to show over the code, or saved,
/// and then whether the screen closes (with [result]).
class YamlSave {
  final String? error;
  final bool close;
  final Object? result;

  const YamlSave.failed(String this.error) : close = false, result = null;

  const YamlSave.saved({this.close = false, this.result}) : error = null;
}

enum _Outcome { failed, saved, closed }

/// A YAML text to view and, when [save] is given, edit with its own
/// «Сохранить». A refusal is shown over the code and the draft stays.
class YamlEditorScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final Future<String> Function() load;

  /// Saves the text. Null makes the screen read-only. The screen closes
  /// itself when the result asks to, so it is popped exactly once.
  /// [base] is the text as last loaded or saved here.
  final Future<YamlSave> Function(String text, String base)? save;

  /// The profile the text is a part of, to open its whole YAML from here.
  final int? profileId;

  /// The top-level key to open the text at.
  final String? section;

  /// Shown over the code, e.g. the update warning.
  final Widget? banner;

  /// Adds «Экспорт» to ⋮.
  final Future<void> Function()? onExport;

  /// Adds «Удалить» to ⋮; the callback closes the screen when it deletes.
  final Future<void> Function()? onDelete;

  const YamlEditorScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.load,
    this.save,
    this.profileId,
    this.section,
    this.banner,
    this.onExport,
    this.onDelete,
  });

  @override
  State<YamlEditorScreen> createState() => _YamlEditorScreenState();
}

class _YamlEditorScreenState extends State<YamlEditorScreen> {
  CodeLineEditingController? _controller;
  CodeFindController? _find;
  MatchKeeper? _matches;
  late final _toolbar = ContextMenuControllerImpl(widget.save == null);
  String _saved = '';
  String? _error;
  bool _busy = false;

  bool get _readOnly => widget.save == null;

  bool get _dirty => _controller != null && _controller!.text != _saved;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final text = await widget.load();
    if (!mounted) return;
    final controller = CodeLineEditingController.fromText(text)
      ..addListener(_changed);
    setState(() {
      _saved = text;
      _controller = controller;
      _find = CodeFindController(controller);
    });
    _matches = MatchKeeper(_find!, controller);
    if (widget.section case final section?) _openAt(section, text);
  }

  void _openAt(String section, String text) {
    final key = RegExp('^["\']?${RegExp.escape(section)}["\']?\\s*:');
    final line = text.split('\n').indexWhere(key.hasMatch);
    if (line == -1) return;
    final at = CodeLineSelection.collapsed(index: line, offset: 0);
    _controller!.selection = at;
    // Once the code is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller?.makePositionCenterIfInvisible(at.start);
    });
  }

  (bool, bool, bool) _shown = (false, false, false);

  (bool, bool, bool) get _now =>
      (_dirty, _controller?.canUndo ?? false, _controller?.canRedo ?? false);

  // The editor also notifies selection moves, some while it builds; only a
  // change of «edited or not» or of the undo history redraws the page.
  void _changed() {
    // The draft is the saved text again: what was refused is gone.
    final refused = !_dirty && _error != null;
    if (_now == _shown && !refused) return;
    setState(() {
      _shown = _now;
      if (refused) _error = null;
    });
  }

  @override
  void dispose() {
    _toolbar.hide(context);
    _matches?.dispose();
    _find?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<_Outcome> _save() async {
    final save = widget.save;
    final controller = _controller;
    if (save == null || controller == null) return _Outcome.failed;
    setState(() {
      _busy = true;
      _error = null;
    });
    final text = controller.text;
    YamlSave outcome;
    try {
      outcome = await save(text, _saved);
    } on Object catch (e) {
      // The draft stays, with what went wrong.
      outcome = YamlSave.failed(errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return _Outcome.failed;
    final error = outcome.error;
    setState(() {
      _error = error;
      if (error == null) _saved = text;
      _shown = _now;
    });
    if (error != null) return _Outcome.failed;
    showIskraToast(context, AppLocalizations.of(context).edBSaved);
    if (!outcome.close) return _Outcome.saved;
    Navigator.of(context).pop(outcome.result);
    return _Outcome.closed;
  }

  void _revert() {
    _controller?.text = _saved;
    setState(() => _error = null);
  }

  Future<void> _onMenu(_YamlMenu item) async {
    switch (item) {
      case _YamlMenu.undo:
        _controller?.undo();
      case _YamlMenu.redo:
        _controller?.redo();
      case _YamlMenu.copy:
        await Clipboard.setData(ClipboardData(text: _controller?.text ?? ''));
        if (mounted) {
          showIskraToast(context, AppLocalizations.of(context).edBCopied);
        }
      case _YamlMenu.export:
        await widget.onExport?.call();
      case _YamlMenu.delete:
        await widget.onDelete?.call();
    }
  }

  Future<void> _leave() async {
    final choice = await showSaveChangesDialog(context);
    if (!mounted || choice == null) return;
    if (choice == SaveChoice.save) {
      final outcome = await _save();
      if (outcome != _Outcome.saved) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    final find = _find;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: widget.title,
          subtitle: widget.subtitle,
          actions: [
            IskraIconButton(
              icon: IskraIcons.search,
              tooltip: l10n.edBFind,
              onPressed: find?.findMode,
            ),
            IskraMenuButton<_YamlMenu>(
              tooltip: widget.onExport != null
                  ? l10n.edBYamlMenu
                  : _readOnly && widget.onDelete == null
                  ? l10n.edBCopy
                  : l10n.actionMore,
              items: [
                if (!_readOnly) ...[
                  IskraMenuItem(
                    value: _YamlMenu.undo,
                    label: l10n.edBUndoStep,
                    icon: IskraIcons.undo,
                    enabled: controller?.canUndo ?? false,
                  ),
                  IskraMenuItem(
                    value: _YamlMenu.redo,
                    label: l10n.edBRedoStep,
                    icon: IskraIcons.refresh,
                    enabled: controller?.canRedo ?? false,
                  ),
                ],
                IskraMenuItem(
                  value: _YamlMenu.copy,
                  label: l10n.edBCopy,
                  icon: IskraIcons.copy,
                ),
                if (widget.onExport != null)
                  IskraMenuItem(
                    value: _YamlMenu.export,
                    label: l10n.edBExport,
                    icon: IskraIcons.upload,
                  ),
                if (widget.onDelete != null)
                  IskraMenuItem(
                    value: _YamlMenu.delete,
                    label: l10n.edBDelete,
                    icon: IskraIcons.trash,
                    danger: true,
                  ),
              ],
              onSelected: _onMenu,
            ),
          ],
        ),
        bottom: _readOnly
            ? null
            : IskraDock(
                children: [
                  IskraButton.secondary(
                    label: l10n.actionUndo,
                    large: true,
                    onPressed: _dirty && !_busy ? _revert : null,
                  ),
                  IskraButton.primary(
                    label: l10n.actionSave,
                    large: true,
                    busy: _busy,
                    onPressed: _dirty && !_busy ? () => _save() : null,
                  ),
                ],
              ),
        body: controller == null || find == null
            ? const EditorLoading()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.banner != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        IskraSpace.pageX,
                        IskraSpace.s1,
                        IskraSpace.pageX,
                        IskraSpace.s3,
                      ),
                      child: widget.banner,
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: IskraSpace.pageX,
                      ),
                      child: SaveErrorCard(_error, profileId: widget.profileId),
                    ),
                  Expanded(
                    child: _Code(
                      controller: controller,
                      find: find,
                      toolbar: _toolbar,
                      readOnly: _readOnly,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Code extends StatelessWidget {
  final CodeLineEditingController controller;
  final CodeFindController find;
  final SelectionToolbarController toolbar;
  final bool readOnly;

  const _Code({
    required this.controller,
    required this.find,
    required this.toolbar,
    required this.readOnly,
  });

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
        controller: controller,
        findController: find,
        readOnly: readOnly,
        autofocus: false,
        toolbarController: toolbar,
        findBuilder: (context, controller, readOnly) =>
            FindPanel(controller: controller, readOnly: readOnly),
        padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
        indicatorBuilder: (context, editing, chunk, notifier) => Row(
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
            languages: {'yaml': CodeHighlightThemeMode(mode: langYaml)},
            theme: {
              'root': TextStyle(color: t.text),
              'attr': TextStyle(color: t.tokKey),
              'string': TextStyle(color: t.tokStr),
              'number': TextStyle(color: t.tokNum),
              'literal': TextStyle(color: t.tokBool),
              'bullet': TextStyle(color: t.tokPunct),
              'meta': TextStyle(color: t.tokPunct),
              'punctuation': TextStyle(color: t.tokPunct),
              'comment': TextStyle(color: t.text3),
              'type': TextStyle(color: t.tokPunct),
            },
          ),
        ),
      ),
    );
  }
}

/// The profile file as YAML: «YAML · правка».
class ProfileYamlScreen extends ConsumerWidget {
  final int profileId;

  /// The top-level key to open the file at.
  final String? section;

  const ProfileYamlScreen({super.key, required this.profileId, this.section});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileEditRepoProvider);
    final profile = ref.watch(profileProvider(profileId));
    return YamlEditorScreen(
      title: l10n.edBYaml,
      subtitle: l10n.edBYamlEditing(profile?.realLabel ?? ''),
      load: () => repo.readYaml(profileId),
      section: section,
      save: (text, base) async {
        if (yamlTagText(l10n, text) case final problem?) {
          return YamlSave.failed(problem);
        }
        // Replaces the file only if it is still what the editor opened, so
        // a subscription update meanwhile is not lost.
        final result = await repo.edit(profileId, (current) {
          if (current != base) {
            throw EditRefused(l10n.edBProfileChangedMeanwhile);
          }
          return text;
        });
        final error = editRefusalText(l10n, result);
        return error == null ? const YamlSave.saved() : YamlSave.failed(error);
      },
      onExport: () async {
        if (await repo.exportProfile(profileId) && context.mounted) {
          showIskraToast(context, l10n.edBExported);
        }
      },
      banner: profile?.type == ProfileType.url
          ? ReasonLine(
              icon: IskraIcons.info,
              text: l10n.edBYamlUpdateWarning,
              strong: l10n.edBYamlUpdateWarningLink,
              onTap: () => IskraRoutes.openOverride(context, profileId),
            )
          : null,
    );
  }
}

/// The config the core runs for a profile, read-only («Итог»).
class CompiledYamlScreen extends ConsumerWidget {
  final int profileId;

  const CompiledYamlScreen({super.key, required this.profileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileEditRepoProvider);
    return YamlEditorScreen(
      title: l10n.edBResult,
      subtitle: l10n.edBCompiledSubtitle(profileLabel(ref, profileId)),
      load: () => repo.compiledYaml(profileId),
    );
  }
}

/// Why [text] would lose a value to a tag, by line; null when it would not.
String? yamlTagText(AppLocalizations l10n, String text) =>
    switch (yamlTagProblem(text)) {
      (line: null, empty: _) => l10n.edBYamlUnreadable,
      (line: final int line, empty: true) => l10n.edBYamlEmptyTag(line),
      (line: final int line, empty: false) => l10n.edBYamlLocalTag(line),
      null => null,
    };

/// Parses a YAML map typed by a person; the error is in their words.
({Map<String, dynamic>? map, String? error}) parseYamlMap(
  String text,
  AppLocalizations l10n,
) {
  if (yamlTagText(l10n, text) case final problem?) {
    return (map: null, error: problem);
  }
  try {
    final doc = loadYaml(withShortCoreTags(text));
    if (doc is! YamlMap) return (map: null, error: l10n.edBYamlNotMap);
    final map = (yamlToDart(doc) as Map).cast<String, dynamic>();
    final name = (map['name'] ?? '').toString().trim();
    if (name.isEmpty) return (map: null, error: l10n.edBErrName);
    // The name is a reference other entries use verbatim: keep it trimmed.
    map['name'] = name;
    return (map: map, error: null);
  } on YamlException catch (e) {
    // Its message may quote a value, such as a password.
    final at = e.span?.start;
    return (
      map: null,
      error: at == null
          ? l10n.edBYamlNotMap
          : l10n.edBYamlSyntax(at.line + 1, at.column + 1),
    );
  } on Object {
    return (map: null, error: l10n.edBYamlUnreadable);
  }
}

/// One node as YAML: every field, including those the form does not show.
/// Saving writes the node into the profile (or adds it when [nodeName] is
/// null) and pops with the saved map.
class NodeYamlScreen extends ConsumerWidget {
  final int profileId;
  final String? nodeName;
  final Map<String, dynamic> proxy;

  /// The node as the file had it when it was opened; saving is refused if
  /// it changed since, so a subscription update is not written over.
  final Map<String, dynamic>? stored;

  const NodeYamlScreen({
    super.key,
    required this.profileId,
    required this.nodeName,
    required this.proxy,
    this.stored,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileEditRepoProvider);
    return YamlEditorScreen(
      title: nodeName ?? l10n.edBNewNode,
      subtitle: l10n.edBNodeYamlSubtitle,
      profileId: profileId,
      load: () async => yaml.encode(proxy),
      save: (text, _) async {
        final parsed = parseYamlMap(text, l10n);
        final map = parsed.map;
        if (map == null) return YamlSave.failed(parsed.error!);
        final name = map['name'] as String;
        final result = await editModel(
          repo,
          profileId,
          (model) {
            if (takenNames(model, except: nodeName).contains(name)) {
              throw EditRefused(l10n.edBErrNameTaken);
            }
            final was = stored;
            if (nodeName != null && was != null) {
              final now = model.servers.whereType<NodeSource>().where(
                (s) => s.name == nodeName,
              );
              if (now.isEmpty ||
                  !const DeepCollectionEquality().equals(
                    now.first.proxy,
                    was,
                  )) {
                throw EditRefused(l10n.edBNodeChangedMeanwhile);
              }
            }
            return nodeName == null
                ? model.copyWith(
                    servers: [
                      ...model.servers,
                      ServerSource.node(name: name, proxy: map),
                    ],
                  )
                : model.updateNode(nodeName!, map);
          },
          renamed: {if (nodeName != null && nodeName != name) nodeName!: name},
        );
        final error = editRefusalText(l10n, result);
        return error == null
            ? YamlSave.saved(close: true, result: map)
            : YamlSave.failed(error);
      },
    );
  }
}

/// One group as YAML, for groups the form does not model (load-balance,
/// relay) and anything the form leaves out.
class GroupYamlScreen extends ConsumerWidget {
  final int profileId;
  final ServerGroup group;
  final Map<String, dynamic> raw;

  const GroupYamlScreen({
    super.key,
    required this.profileId,
    required this.group,
    required this.raw,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileEditRepoProvider);
    return YamlEditorScreen(
      title: group.name,
      subtitle: l10n.edBGroupYamlSubtitle,
      profileId: profileId,
      load: () async => yaml.encode(raw),
      save: (text, _) async {
        final parsed = parseYamlMap(text, l10n);
        final map = parsed.map;
        if (map == null) return YamlSave.failed(parsed.error!);
        final name = map['name'] as String;
        final result = await editModel(repo, profileId, (model) {
          if (takenNames(model, except: group.name).contains(name)) {
            throw EditRefused(l10n.edBErrNameTaken);
          }
          final now = model.groups.whereType<RawGroup>().where(
            (g) => g.name == group.name,
          );
          if (now.isEmpty ||
              !const DeepCollectionEquality().equals(now.first.spec.raw, raw)) {
            throw EditRefused(l10n.edBGroupChangedMeanwhile);
          }
          return saveGroup(
            model,
            RawGroup(GroupSpec(map)),
            original: group.name,
          );
        }, renamed: {if (group.name != name) group.name: name});
        final error = editRefusalText(l10n, result);
        return error == null
            ? const YamlSave.saved(close: true)
            : YamlSave.failed(error);
      },
      onDelete: () async {
        final deleted = await deleteFromProfile(
          context,
          repo,
          profileId,
          name: group.name,
          group: true,
        );
        if (deleted && context.mounted) Navigator.of(context).pop();
      },
    );
  }
}
