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

  /// Icon buttons in the header before the close button, e.g. "Update
  /// all".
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

  /// A "Done" text button, for sheets that apply as you go.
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
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    enableDrag: !guarded,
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
                      borderRadius: IskraRadius.all(IskraRadius.handle),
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
                    constraints: const BoxConstraints(
                      minHeight: IskraSize.touch,
                    ),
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
