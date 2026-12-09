import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';

/// One page of an [IskraSheet]: a title, an optional crumb above it and
/// the content.
@immutable
class IskraSheetPage {
  final String title;

  /// A small line over the title: where this page came from.
  final String? crumb;
  final WidgetBuilder builder;

  /// Icon buttons in the header before the close button, e.g. «Обновить
  /// все».
  final List<Widget> actions;

  /// Sits before the title, e.g. the plate of the app the sheet is about.
  final Widget? leading;

  const IskraSheetPage({
    required this.title,
    this.crumb,
    required this.builder,
    this.actions = const [],
    this.leading,
  });
}

/// What closes an [IskraSheet] from its header.
enum IskraSheetDismiss {
  /// A × button.
  close,

  /// A «Готово» text button, for sheets that apply as you go.
  done,

  /// Nothing; the content closes the sheet itself.
  none,
}

/// Opens a bottom sheet (`.sheet`) with a handle, a title, a close button
/// and [builder] as content. Inside it, `IskraSheet.of(context).push`
/// opens a nested page with a back button; system back goes back a page
/// before it closes the sheet.
///
/// [guarded] is for a form: a swipe down asks the form's [PopScope] too,
/// which a plain sheet's swipe does not.
Future<T?> showIskraSheet<T>({
  required BuildContext context,
  required String title,
  String? crumb,
  required WidgetBuilder builder,
  IskraSheetDismiss dismiss = IskraSheetDismiss.close,
  bool isScrollControlled = true,
  List<Widget> actions = const [],
  Widget? leading,
  bool guarded = false,
}) {
  final t = context.iskra;
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    showDragHandle: false,
    enableDrag: !guarded,
    backgroundColor: Colors.transparent,
    barrierColor: t.scrim,
    elevation: 0,
    builder: (_) => IskraSheet(
      root: IskraSheetPage(
        title: title,
        crumb: crumb,
        builder: builder,
        actions: actions,
        leading: leading,
      ),
      dismiss: dismiss,
      guarded: guarded,
    ),
  );
}

/// The sheet frame with its own page stack; see [showIskraSheet].
class IskraSheet extends StatefulWidget {
  final IskraSheetPage root;
  final IskraSheetDismiss dismiss;

  /// Handles the swipe down itself; see [showIskraSheet].
  final bool guarded;

  const IskraSheet({
    super.key,
    required this.root,
    this.dismiss = IskraSheetDismiss.close,
    this.guarded = false,
  });

  /// The nearest sheet, to push or pop pages inside it.
  static IskraSheetState of(BuildContext context) =>
      context.findAncestorStateOfType<IskraSheetState>()!;

  @override
  State<IskraSheet> createState() => IskraSheetState();
}

/// Controls the page stack of an [IskraSheet].
class IskraSheetState extends State<IskraSheet> {
  late final List<IskraSheetPage> _pages = [widget.root];

  // How far a guarded sheet is pulled down; null when it is not.
  double? _pulled;

  void _pull(DragUpdateDetails d) => setState(
    () => _pulled = ((_pulled ?? 0) + d.delta.dy).clamp(0, double.infinity),
  );

  void _release(DragEndDetails d) {
    final far = (_pulled ?? 0) > 96 || (d.primaryVelocity ?? 0) > 700;
    setState(() => _pulled = null);
    if (far) Navigator.of(context).maybePop();
  }

  /// Opens [page] inside the sheet.
  void push(IskraSheetPage page) => setState(() => _pages.add(page));

  /// Goes back a page; closes the sheet from the first page.
  void pop<T>([T? result]) {
    if (_pages.length > 1) {
      setState(_pages.removeLast);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  /// How many pages are open.
  int get depth => _pages.length;

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final page = _pages.last;
    final nested = _pages.length > 1;
    final reduced = IskraMotion.reduced(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final safe = MediaQuery.paddingOf(context).bottom;
    final sheet = PopScope(
      canPop: !nested,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && nested) pop<void>();
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(IskraRadius.xl),
            ),
            border: Border(top: BorderSide(color: t.line)),
            boxShadow: t.e3,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: 8, bottom: IskraSpace.s6 + safe),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: t.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Icon buttons sit 12 px into the side padding, as in
                // `.sheet__head`, so their icons line up with the content.
                Padding(
                  padding: EdgeInsets.only(
                    left: nested ? IskraSpace.pageX - 12 : IskraSpace.pageX,
                    right:
                        widget.dismiss == IskraSheetDismiss.none &&
                            page.actions.isEmpty
                        ? IskraSpace.pageX
                        : IskraSpace.pageX - 12,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      spacing: 4,
                      children: [
                        if (nested)
                          IskraIconButton(
                            icon: IskraIcons.back,
                            tooltip: l10n.actionBack,
                            onPressed: pop<void>,
                          ),
                        if (page.leading != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: page.leading,
                          ),
                        Expanded(
                          child: Semantics(
                            container: true,
                            header: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (page.crumb != null)
                                  Text(
                                    page.crumb!,
                                    style: IskraType.caption
                                        .weight(FontWeight.w500)
                                        .copyWith(color: t.text2),
                                  ),
                                Text(
                                  page.title,
                                  style: IskraType.title.copyWith(
                                    color: t.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ...page.actions,
                        if (widget.dismiss == IskraSheetDismiss.close)
                          IskraIconButton(
                            icon: IskraIcons.close,
                            tooltip: l10n.actionClose,
                            // On the first page × goes through PopScope, so
                            // a form inside can ask about unsaved changes.
                            onPressed: () => nested
                                ? Navigator.of(context).pop()
                                : Navigator.of(context).maybePop(),
                          ),
                        if (widget.dismiss == IskraSheetDismiss.done)
                          IskraButton.text(
                            label: l10n.actionDone,
                            accent: true,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: IskraSpace.s3),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: reduced ? Duration.zero : IskraMotion.std,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_pages.length),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: IskraSpace.pageX,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Builder(builder: page.builder),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!widget.guarded) return sheet;
    return GestureDetector(
      // A screen reader closes the sheet with ×; the drag would make one
      // node of the whole sheet.
      excludeFromSemantics: true,
      onVerticalDragUpdate: _pull,
      onVerticalDragEnd: _release,
      onVerticalDragCancel: () => setState(() => _pulled = null),
      child: AnimatedContainer(
        duration: _pulled != null || reduced ? Duration.zero : IskraMotion.std,
        curve: IskraMotion.ease,
        transform: Matrix4.translationValues(0, _pulled ?? 0, 0),
        child: sheet,
      ),
    );
  }
}

/// Shows a confirm dialog (`.dialog`) and returns true on confirm.
/// [danger] colours the icon and the confirm button red.
Future<bool> showIskraDialog({
  required BuildContext context,
  required String title,
  String? text,
  IskraIcons? icon,
  required String confirmLabel,
  String? cancelLabel,
  bool danger = false,
  Widget? content,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: context.iskra.scrim,
    builder: (_) => IskraDialog(
      title: title,
      text: text,
      icon: icon,
      danger: danger,
      content: content,
      actions: [
        Builder(
          builder: (ctx) => IskraButton.text(
            label: cancelLabel ?? AppLocalizations.of(ctx).actionCancel,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ),
        Builder(
          builder: (ctx) => danger
              ? IskraButton.danger(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(ctx).pop(true),
                )
              : IskraButton.primary(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// What to do with an unsaved form, from [showSaveChangesDialog].
enum SaveChoice { save, discard }

/// Asks «Сохранить изменения?» when someone leaves a form with edits.
/// Returns null when they stay on the form.
Future<SaveChoice?> showSaveChangesDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<SaveChoice>(
    context: context,
    barrierColor: context.iskra.scrim,
    builder: (ctx) => IskraDialog(
      title: l10n.saveChangesTitle,
      actions: [
        IskraButton.text(
          label: l10n.actionDiscard,
          onPressed: () => Navigator.of(ctx).pop(SaveChoice.discard),
        ),
        IskraButton.primary(
          label: l10n.actionSave,
          onPressed: () => Navigator.of(ctx).pop(SaveChoice.save),
        ),
      ],
    ),
  );
}

/// The ⋮ of a settings page app bar holding «Сбросить»; asks first, then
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

/// The dialog frame: icon plate, title, text or content, actions at the end.
class IskraDialog extends StatelessWidget {
  final String title;
  final String? text;
  final IskraIcons? icon;
  final bool danger;
  final Widget? content;
  final List<Widget> actions;

  const IskraDialog({
    super.key,
    required this.title,
    this.text,
    this.icon,
    this.danger = false,
    this.content,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Dialog(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.line),
        borderRadius: IskraRadius.all(IskraRadius.xl),
      ),
      // As wide as the screen lets it, up to 560 (Material's widest
      // dialog), so the actions can sit at the end of a full row. On a short
      // screen (a phone on its side) what is above them scrolls, and they
      // stay in sight.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: danger ? t.dangerSoft : t.accentSoft,
                            borderRadius: IskraRadius.all(IskraRadius.m),
                          ),
                          child: IskraIcon(
                            icon!,
                            color: danger ? t.danger : t.accentText,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: IskraType.title.copyWith(color: t.text),
                        ),
                      ),
                      if (text != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          text!,
                          style: IskraType.bodyS.copyWith(color: t.text2),
                        ),
                      ],
                      if (content != null) ...[
                        const SizedBox(height: 12),
                        content!,
                      ],
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Transform.translate(
                  offset: const Offset(8, 0),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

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
  double get height => 48;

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
            constraints: const BoxConstraints(minHeight: 48),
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
