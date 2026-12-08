import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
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
          4,
          header == null ? IskraSpace.pageX : 0,
          fab == null ? 32 : 96,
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
    this.padding = const EdgeInsets.fromLTRB(4, 8, 4, 0),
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
  });
}

/// A dialog with [fields]; returns their trimmed values, or null on cancel.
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

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final values = [for (final c in _controllers) c.text.trim()];
    var ok = true;
    for (var i = 0; i < values.length; i++) {
      final error = widget.fields[i].validator?.call(values[i]);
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
        spacing: 12,
        children: [
          for (var i = 0; i < widget.fields.length; i++)
            IskraTextField(
              label: widget.fields[i].label,
              controller: _controllers[i],
              helper: widget.fields[i].helper,
              hint: widget.fields[i].hint,
              error: _errors[i],
              mono: widget.fields[i].mono,
              obscure: widget.fields[i].obscure,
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

/// A page editing a list of strings; every change is written at once.
class SetListEditorPage extends StatefulWidget {
  final String title;
  final String? hint;
  final List<String> items;
  final ValueChanged<List<String>> onChanged;
  final String addLabel;
  final String fieldLabel;

  /// A short type under a value, e.g. «DoH».
  final String? Function(String value)? tagOf;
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

  Future<void> _edit([int? index]) async {
    final value = await showSetInputDialog(
      context,
      title: index == null ? widget.addLabel : widget.fieldLabel,
      field: SetField(
        label: widget.fieldLabel,
        initial: index == null ? '' : _items[index],
        mono: true,
        validator: (v) => v.isEmpty
            ? AppLocalizations.of(context).setErrorEmpty
            : widget.validator?.call(v),
      ),
    );
    if (value == null) return;
    final next = [..._items];
    if (index == null) {
      if (next.contains(value)) return;
      next.add(value);
    } else {
      next[index] = value;
    }
    _set(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsPage(
      title: widget.title,
      children: [
        if (widget.hint != null)
          SetHint(
            widget.hint!,
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          ),
        IskraCardList(
          children: [
            for (var i = 0; i < _items.length; i++)
              IskraRow(
                title: _items[i],
                subtitle: widget.tagOf?.call(_items[i]),
                onTap: () => _edit(i),
                trailing: IskraTrailing.widget(
                  IskraIconButton(
                    icon: IskraIcons.close,
                    tooltip: l10n.setRemove,
                    variant: IskraIconButtonVariant.muted,
                    onPressed: () => _set([..._items]..removeAt(i)),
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

  const SetMapEditorPage({
    super.key,
    required this.title,
    this.hint,
    required this.map,
    required this.onChanged,
    required this.addLabel,
    required this.keyLabel,
    required this.valueLabel,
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
          validator: notEmpty,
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
    return SettingsPage(
      title: widget.title,
      children: [
        if (widget.hint != null)
          SetHint(
            widget.hint!,
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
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
