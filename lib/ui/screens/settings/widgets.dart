import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'logic.dart';

/// A settings subpage: back, title, ⋮ «Сбросить», and a padded list.
class SettingsPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Resets the page to its defaults; null hides the ⋮ menu.
  final VoidCallback? onReset;

  /// What the reset confirmation says gets reset.
  final String? resetText;

  /// App bar buttons before the ⋮ menu, or the menu itself.
  final List<Widget> actions;
  final Widget? bottom;
  final Widget? fab;

  /// Content over the list, e.g. a large title.
  final Widget? header;

  const SettingsPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.onReset,
    this.resetText,
    this.actions = const [],
    this.bottom,
    this.fab,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    return IskraScaffold(
      appBar: IskraAppBar(
        title: header == null ? title : '',
        subtitle: subtitle,
        actions: [
          ...actions,
          if (onReset != null)
            IskraResetMenuButton(onReset: onReset!, confirmText: resetText),
        ],
      ),
      bottom: bottom,
      fab: fab,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          header == null ? IskraSpace.pageX : 0,
          IskraSpace.s1,
          header == null ? IskraSpace.pageX : 0,
          fab == null ? IskraSpace.s8 : IskraSize.fabClearance,
        ),
        children: header == null
            ? children
            : [
                header!,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IskraSpace.pageX,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ],
      ),
    );
  }
}

/// A line of secondary text under a control (`.hint`).
class SetHint extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;

  const SetHint(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(
      IskraSpace.s1,
      IskraSpace.s2,
      IskraSpace.s1,
      0,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Padding(
      padding: padding,
      child: Text(text, style: IskraType.caption.copyWith(color: t.text2)),
    );
  }
}

/// One field of [showSetFormDialog].
class SetField {
  final String label;
  final String initial;
  final String? helper;
  final String? hint;
  final bool mono;
  final bool obscure;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  /// Returns the error to show, or null when the value is fine.
  final String? Function(String value)? validator;

  /// Off for secrets: a password is taken exactly as typed.
  final bool trim;

  /// The index of a field this one must repeat, with the error when not.
  final int? sameAs;
  final String? sameAsError;

  const SetField({
    required this.label,
    this.initial = '',
    this.helper,
    this.hint,
    this.mono = false,
    this.obscure = false,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.trim = true,
    this.sameAs,
    this.sameAsError,
  });
}

/// A dialog with [fields]; returns their values (trimmed unless a field
/// says not), or null on cancel.
/// [resetTo] adds «Сбросить», which returns those values at once.
Future<List<String>?> showSetFormDialog(
  BuildContext context, {
  required String title,
  String? text,
  required List<SetField> fields,
  List<String>? resetTo,
  String? confirmLabel,
}) {
  return showDialog<List<String>>(
    context: context,
    barrierColor: context.iskra.scrim,
    builder: (_) => _SetFormDialog(
      title: title,
      text: text,
      fields: fields,
      resetTo: resetTo,
      confirmLabel: confirmLabel,
    ),
  );
}

/// [showSetFormDialog] with one field.
Future<String?> showSetInputDialog(
  BuildContext context, {
  required String title,
  required SetField field,
  String? text,
  String? resetTo,
}) async {
  final values = await showSetFormDialog(
    context,
    title: title,
    text: text,
    fields: [field],
    resetTo: resetTo == null ? null : [resetTo],
  );
  return values?.single;
}

class _SetFormDialog extends StatefulWidget {
  final String title;
  final String? text;
  final List<SetField> fields;
  final List<String>? resetTo;
  final String? confirmLabel;

  const _SetFormDialog({
    required this.title,
    required this.text,
    required this.fields,
    required this.resetTo,
    required this.confirmLabel,
  });

  @override
  State<_SetFormDialog> createState() => _SetFormDialogState();
}

class _SetFormDialogState extends State<_SetFormDialog> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];
  late final _errors = List<String?>.filled(widget.fields.length, null);
  late final _hidden = [for (final f in widget.fields) f.obscure];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final values = [
      for (var i = 0; i < _controllers.length; i++)
        widget.fields[i].trim
            ? _controllers[i].text.trim()
            : _controllers[i].text,
    ];
    var ok = true;
    for (var i = 0; i < values.length; i++) {
      final field = widget.fields[i];
      final sameAs = field.sameAs;
      final error =
          field.validator?.call(values[i]) ??
          (sameAs != null && values[i] != values[sameAs]
              ? field.sameAsError
              : null);
      _errors[i] = error;
      if (error != null) ok = false;
    }
    if (!ok) {
      setState(() {});
      return;
    }
    Navigator.of(context).pop(values);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resetTo = widget.resetTo;
    return IskraDialog(
      title: widget.title,
      text: widget.text,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: IskraSpace.s3,
        children: [
          for (var i = 0; i < widget.fields.length; i++)
            IskraTextField(
              label: widget.fields[i].label,
              controller: _controllers[i],
              helper: widget.fields[i].helper,
              hint: widget.fields[i].hint,
              error: _errors[i],
              mono: widget.fields[i].mono,
              obscure: _hidden[i],
              trailing: widget.fields[i].obscure
                  ? IskraIconButton(
                      icon: _hidden[i] ? IskraIcons.eye : IskraIcons.eyeOff,
                      tooltip: _hidden[i] ? l10n.setShow : l10n.setHide,
                      variant: IskraIconButtonVariant.muted,
                      onPressed: () => setState(() => _hidden[i] = !_hidden[i]),
                    )
                  : null,
              keyboardType: widget.fields[i].keyboardType,
              inputFormatters: widget.fields[i].inputFormatters,
              autofocus: i == 0,
              textInputAction: i == widget.fields.length - 1
                  ? TextInputAction.done
                  : TextInputAction.next,
              onSubmitted: i == widget.fields.length - 1
                  ? (_) => _submit()
                  : null,
            ),
        ],
      ),
      actions: [
        if (resetTo != null)
          IskraButton.text(
            label: l10n.actionReset,
            onPressed: () => Navigator.of(context).pop(resetTo),
          ),
        IskraButton.text(
          label: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        IskraButton.primary(
          label: widget.confirmLabel ?? l10n.actionSave,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Strings in a card: tap to edit, × to remove, drag to reorder, and a row
/// to add one. Every change goes to [onChanged] at once.
class SetStringList extends StatelessWidget {
  final List<String> items;
  final ValueChanged<List<String>> onChanged;
  final String addLabel;
  final String fieldLabel;
  final String? fieldHint;
  final TextInputType? keyboardType;

  /// A short type under a value, e.g. «DoH».
  final String? Function(String value)? tagOf;
  final String? Function(String value)? validator;

  /// Said under an empty list that must not stay empty.
  final String? emptyHint;

  const SetStringList({
    super.key,
    required this.items,
    required this.onChanged,
    required this.addLabel,
    required this.fieldLabel,
    this.fieldHint,
    this.keyboardType,
    this.tagOf,
    this.validator,
    this.emptyHint,
  });

  Future<void> _edit(BuildContext context, [int? index]) async {
    final l10n = AppLocalizations.of(context);
    final value = await showSetInputDialog(
      context,
      title: index == null ? addLabel : fieldLabel,
      field: SetField(
        label: fieldLabel,
        hint: fieldHint,
        initial: index == null ? '' : items[index],
        mono: true,
        keyboardType: keyboardType,
        validator: (v) {
          if (v.isEmpty) return l10n.setErrorEmpty;
          final taken = items.indexOf(v);
          if (taken != -1 && taken != index) return l10n.setErrorDuplicate;
          return validator?.call(v);
        },
      ),
    );
    if (value == null) return;
    final next = [...items];
    if (index == null) {
      next.add(value);
    } else {
      next[index] = value;
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    return IskraCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: (from, to) {
              final next = [...items];
              final item = next.removeAt(from);
              next.insert(to, item);
              onChanged(next);
            },
            itemBuilder: (_, i) => Column(
              key: ValueKey(items[i]),
              mainAxisSize: MainAxisSize.min,
              children: [
                IskraRow(
                  leading: items.length < 2
                      ? null
                      : ReorderableDragStartListener(
                          index: i,
                          // For a screen reader the list gives the row itself
                          // the actions to move it.
                          child: ExcludeSemantics(
                            child: SizedBox.square(
                              dimension: IskraSize.touch,
                              child: Center(
                                child: IskraIcon(
                                  IskraIcons.drag,
                                  color: t.text3,
                                ),
                              ),
                            ),
                          ),
                        ),
                  title: items[i],
                  subtitle: tagOf?.call(items[i]),
                  onTap: () => _edit(context, i),
                  trailing: IskraTrailing.widget(
                    IskraIconButton(
                      icon: IskraIcons.close,
                      tooltip: l10n.setRemove,
                      variant: IskraIconButtonVariant.muted,
                      onPressed: () => onChanged([...items]..removeAt(i)),
                    ),
                  ),
                ),
                Divider(height: 1, thickness: 1, color: t.line),
              ],
            ),
          ),
          // Its own node: otherwise it would be read as the whole list.
          Semantics(
            container: true,
            child: IskraRow(
              title: addLabel,
              icon: IskraIcons.plus,
              iconStyle: IskraRowIcon.plain,
              selected: true,
              onTap: () => _edit(context),
            ),
          ),
          if (items.isEmpty && emptyHint != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.s4,
                0,
                IskraSpace.s4,
                IskraSpace.s3,
              ),
              child: Text(
                emptyHint!,
                style: IskraType.caption.copyWith(color: t.warn),
              ),
            ),
        ],
      ),
    );
  }
}

/// A page with a [SetStringList]; every change is written at once.
class SetListEditorPage extends StatefulWidget {
  final String title;
  final String? hint;
  final List<String> items;
  final ValueChanged<List<String>> onChanged;
  final String addLabel;
  final String fieldLabel;

  /// A short type under a value, e.g. «DoH».
  final String? Function(String value)? tagOf;

  /// The default list; set, ⋮ «Сбросить» brings it back.
  final List<String>? resetTo;

  /// Said under the list while it is empty and must not be.
  final String? emptyHint;

  /// Refuses a value inline: returns the error to show, or null.
  final String? Function(String value)? validator;

  const SetListEditorPage({
    super.key,
    required this.title,
    this.hint,
    required this.items,
    required this.onChanged,
    required this.addLabel,
    required this.fieldLabel,
    this.tagOf,
    this.resetTo,
    this.emptyHint,
    this.validator,
  });

  @override
  State<SetListEditorPage> createState() => _SetListEditorPageState();
}

class _SetListEditorPageState extends State<SetListEditorPage> {
  late List<String> _items = [...widget.items];

  void _set(List<String> next) {
    setState(() => _items = next);
    widget.onChanged(List.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    final resetTo = widget.resetTo;
    return SettingsPage(
      title: widget.title,
      onReset: resetTo == null ? null : () => _set([...resetTo]),
      children: [
        if (widget.hint != null)
          SetHint(
            widget.hint!,
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.s1,
              0,
              IskraSpace.s1,
              IskraSpace.s3,
            ),
          ),
        SetStringList(
          items: _items,
          onChanged: _set,
          addLabel: widget.addLabel,
          fieldLabel: widget.fieldLabel,
          tagOf: widget.tagOf,
          emptyHint: widget.emptyHint,
          validator: widget.validator,
        ),
      ],
    );
  }
}

/// A page editing a map of strings («ключ → значение»); every change is
/// written at once.
class SetMapEditorPage extends StatefulWidget {
  final String title;
  final String? hint;
  final Map<String, String> map;
  final ValueChanged<Map<String, String>> onChanged;
  final String addLabel;
  final String keyLabel;
  final String valueLabel;

  /// The default map; set, ⋮ «Сбросить» brings it back.
  final Map<String, String>? resetTo;

  const SetMapEditorPage({
    super.key,
    required this.title,
    this.hint,
    required this.map,
    required this.onChanged,
    required this.addLabel,
    required this.keyLabel,
    required this.valueLabel,
    this.resetTo,
  });

  @override
  State<SetMapEditorPage> createState() => _SetMapEditorPageState();
}

class _SetMapEditorPageState extends State<SetMapEditorPage> {
  late Map<String, String> _map = {...widget.map};

  void _set(Map<String, String> next) {
    setState(() => _map = next);
    widget.onChanged(Map.unmodifiable(next));
  }

  Future<void> _edit([String? key]) async {
    final l10n = AppLocalizations.of(context);
    String? notEmpty(String v) => v.isEmpty ? l10n.setErrorEmpty : null;
    final values = await showSetFormDialog(
      context,
      title: key ?? widget.addLabel,
      fields: [
        SetField(
          label: widget.keyLabel,
          initial: key ?? '',
          mono: true,
          validator: (v) =>
              notEmpty(v) ??
              (v != key && _map.containsKey(v) ? l10n.setErrorDuplicate : null),
        ),
        SetField(
          label: widget.valueLabel,
          initial: key == null ? '' : _map[key]!,
          mono: true,
          validator: (v) => notEmpty(normalizeMapValue(v)),
        ),
      ],
    );
    if (values == null) return;
    final next = {..._map};
    if (key != null) next.remove(key);
    next[values[0]] = normalizeMapValue(values[1]);
    _set(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resetTo = widget.resetTo;
    return SettingsPage(
      title: widget.title,
      onReset: resetTo == null ? null : () => _set({...resetTo}),
      children: [
        if (widget.hint != null)
          SetHint(
            widget.hint!,
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.s1,
              0,
              IskraSpace.s1,
              IskraSpace.s3,
            ),
          ),
        IskraCardList(
          children: [
            for (final e in _map.entries)
              IskraRow(
                title: e.key,
                subtitle: e.value,
                onTap: () => _edit(e.key),
                trailing: IskraTrailing.widget(
                  IskraIconButton(
                    icon: IskraIcons.close,
                    tooltip: l10n.setRemove,
                    variant: IskraIconButtonVariant.muted,
                    onPressed: () => _set({..._map}..remove(e.key)),
                  ),
                ),
              ),
            IskraRow(
              title: widget.addLabel,
              icon: IskraIcons.plus,
              iconStyle: IskraRowIcon.plain,
              selected: true,
              onTap: _edit,
            ),
          ],
        ),
      ],
    );
  }
}

/// Pushes a settings page.
Future<T?> pushSettingsPage<T>(BuildContext context, Widget page) {
  return BaseNavigator.push<T>(context, page);
}
