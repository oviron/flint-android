import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'dialogs.dart';

/// One entry of an Iskra menu; [IskraMenuItem.separator] draws a line.
@immutable
class IskraMenuItem<T> {
  final T? value;
  final String label;
  final String? subtitle;
  final IskraIcons? icon;

  /// The current choice: a lit background and a check.
  final bool selected;
  final bool danger;
  final bool enabled;
  final bool isSeparator;

  const IskraMenuItem({
    required T this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.danger = false,
    this.enabled = true,
  }) : isSeparator = false;

  const IskraMenuItem.separator()
    : value = null,
      label = '',
      subtitle = null,
      icon = null,
      selected = false,
      danger = false,
      enabled = false,
      isSeparator = true;
}

/// An icon button (⋮ by default) that opens an Iskra menu (`.menu`) and
/// reports the chosen value.
class IskraMenuButton<T> extends StatelessWidget {
  final List<IskraMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final IskraIcons icon;
  final String? tooltip;

  const IskraMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.icon = IskraIcons.more,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IskraIconButton(
      icon: icon,
      tooltip: tooltip ?? AppLocalizations.of(context).actionMore,
      onPressed: () async {
        final box = context.findRenderObject()! as RenderBox;
        final overlay =
            Navigator.of(context).overlay!.context.findRenderObject()!
                as RenderBox;
        final rect = RelativeRect.fromRect(
          Rect.fromPoints(
            box.localToGlobal(Offset(0, box.size.height), ancestor: overlay),
            box.localToGlobal(
              box.size.bottomRight(Offset.zero),
              ancestor: overlay,
            ),
          ),
          Offset.zero & overlay.size,
        );
        final value = await showIskraMenu<T>(
          context: context,
          position: rect,
          items: items,
        );
        if (value != null) onSelected(value);
      },
    );
  }
}

/// Opens an Iskra menu at [position] and returns the chosen value.
Future<T?> showIskraMenu<T>({
  required BuildContext context,
  required RelativeRect position,
  required List<IskraMenuItem<T>> items,
}) {
  final t = context.iskra;
  return showMenu<T>(
    context: context,
    position: position,
    color: t.raised,
    elevation: 8,
    menuPadding: const EdgeInsets.all(6),
    constraints: const BoxConstraints(minWidth: 240, maxWidth: 320),
    shape: RoundedRectangleBorder(
      side: BorderSide(color: t.lineStrong),
      borderRadius: IskraRadius.all(IskraRadius.l),
    ),
    items: [
      for (final item in items)
        if (item.isSeparator)
          const _MenuSeparator()
        else
          _MenuEntry<T>(item: item),
    ],
  );
}

class _MenuSeparator extends PopupMenuEntry<Never> {
  const _MenuSeparator();

  @override
  double get height => 13;

  @override
  bool represents(Object? value) => false;

  @override
  State<_MenuSeparator> createState() => _MenuSeparatorState();
}

class _MenuSeparatorState extends State<_MenuSeparator> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Divider(height: 1, color: context.iskra.lineStrong),
    );
  }
}

class _MenuEntry<T> extends PopupMenuEntry<T> {
  final IskraMenuItem<T> item;

  const _MenuEntry({required this.item});

  @override
  double get height => IskraSize.touch;

  @override
  bool represents(T? value) => value == item.value;

  @override
  State<_MenuEntry<T>> createState() => _MenuEntryState<T>();
}

class _MenuEntryState<T> extends State<_MenuEntry<T>> {
  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final item = widget.item;
    final fg = !item.enabled
        ? t.text3
        : item.danger
        ? t.danger
        : t.text;
    final iconColor = item.danger ? t.danger : t.text2;
    return Semantics(
      button: true,
      selected: item.selected,
      enabled: item.enabled,
      child: Material(
        color: item.selected ? t.overlay : Colors.transparent,
        borderRadius: IskraRadius.all(IskraRadius.m),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: item.enabled
              ? () => Navigator.of(context).pop<T>(item.value)
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: IskraSize.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                spacing: 14,
                children: [
                  if (item.icon != null)
                    IskraIcon(item.icon!, size: 24, color: iconColor),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.label,
                          style: IskraType.bodyL.copyWith(color: fg),
                        ),
                        if (item.subtitle != null)
                          Text(
                            item.subtitle!,
                            style: IskraType.caption.copyWith(color: t.text2),
                          ),
                      ],
                    ),
                  ),
                  if (item.selected)
                    IskraIcon(IskraIcons.check, size: 20, color: t.accentText),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ⋮ of a settings page app bar holding "Reset"; asks first, then
/// calls [onReset].
class IskraResetMenuButton extends StatelessWidget {
  final VoidCallback onReset;

  /// The line under the confirm title: what gets reset.
  final String? confirmText;

  const IskraResetMenuButton({
    super.key,
    required this.onReset,
    this.confirmText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IskraMenuButton<bool>(
      items: [
        IskraMenuItem(
          value: true,
          label: l10n.actionReset,
          icon: IskraIcons.reset,
        ),
      ],
      onSelected: (_) async {
        final ok = await showIskraDialog(
          context: context,
          icon: IskraIcons.reset,
          title: l10n.resetConfirmTitle,
          text: confirmText,
          confirmLabel: l10n.actionReset,
          danger: true,
        );
        if (ok) onReset();
      },
    );
  }
}
