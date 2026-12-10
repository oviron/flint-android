import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';

/// A page: Iskra background, an app bar, the body with side padding off by
/// default, and optional FAB, dock or apply bar at the bottom.
class IskraScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;

  /// Pinned under the body: an [IskraDock] or an apply bar.
  final Widget? bottom;
  final Widget? fab;

  /// Pads the body by the screen side padding (20).
  final bool padded;
  final bool resizeToAvoidBottomInset;

  const IskraScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottom,
    this.fab,
    this.padded = false,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Scaffold(
      backgroundColor: t.bg,
      appBar: appBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      floatingActionButton: fab,
      bottomNavigationBar: bottom,
      body: padded
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
              child: body,
            )
          : body,
    );
  }
}

/// The top app bar (`.appbar`): back, title with an optional subtitle, and
/// up to three actions. [root] makes the 26 px title of a tab root.
class IskraAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// The title of a tab root: bigger, no back button.
  final bool root;

  /// Shows back; by default when the route can pop and not [root].
  final bool? showBack;

  /// Replaces the default pop on back.
  final VoidCallback? onBack;

  /// A line under the bar for pages that scroll under it.
  final bool divided;

  const IskraAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.root = false,
    this.showBack,
    this.onBack,
    this.divided = false,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(root ? IskraSize.appBarRoot : IskraSize.appBar);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final back =
        showBack ?? (!root && (ModalRoute.of(context)?.canPop ?? false));
    final bar = SizedBox(
      height: preferredSize.height,
      child: Padding(
        padding: EdgeInsets.only(left: back ? 4 : 0, right: root ? 8 : 4),
        child: Row(
          children: [
            if (back)
              IskraIconButton(
                icon: IskraIcons.back,
                tooltip: AppLocalizations.of(context).actionBack,
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: back
                      ? 4
                      : root
                      ? IskraSpace.pageX
                      : 16,
                ),
                child: Semantics(
                  container: true,
                  header: true,
                  child: _BarTitle(
                    title: title,
                    subtitle: subtitle,
                    root: root,
                    color: t.text,
                    subtitleColor: t.text2,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
    return Material(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: divided
                ? Border(bottom: BorderSide(color: t.line))
                : const Border(),
          ),
          // The bar keeps its height, so its text grows only to fill it.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: bar,
          ),
        ),
      ),
    );
  }
}

/// The bar's title and subtitle. A title too long for one line at the
/// bar's size steps down to a smaller one and, without a subtitle, wraps to
/// a second line, so a long title in a large font is read whole; only what
/// even that cannot hold ends in an ellipsis.
class _BarTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool root;
  final Color color;
  final Color subtitleColor;

  const _BarTitle({
    required this.title,
    required this.subtitle,
    required this.root,
    required this.color,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final subtitleStyle = IskraType.caption
        .weight(FontWeight.w500)
        .copyWith(color: subtitleColor);
    return LayoutBuilder(
      builder: (context, constraints) {
        double heightOf(String text, TextStyle style, int lines) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: lines,
          )..layout(maxWidth: constraints.maxWidth);
          final height = painter.didExceedMaxLines
              ? double.infinity
              : painter.height;
          painter.dispose();
          return height;
        }

        final under = subtitle == null
            ? 0.0
            : heightOf(subtitle!, subtitleStyle, 1);
        final steps = [
          (root ? IskraType.titleL : IskraType.title, 1),
          if (root) (IskraType.title, 1),
          (IskraType.titleS, subtitle == null ? 2 : 1),
        ];
        final (style, lines) = steps.firstWhere(
          (s) => heightOf(title, s.$1, s.$2) + under <= constraints.maxHeight,
          orElse: () => steps.last,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: lines,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: color),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: subtitleStyle,
              ),
          ],
        );
      },
    );
  }
}

/// A large title at the top of scrolling content (`.large-title`).
class IskraLargeTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const IskraLargeTitle(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        4,
        IskraSpace.pageX,
        IskraSpace.s4,
      ),
      child: Semantics(
        container: true,
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: IskraType.titleL.copyWith(color: t.text)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: IskraType.caption.copyWith(color: t.text2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One tab of [IskraNavBar].
@immutable
class IskraNavItem {
  final IskraIcons icon;
  final String label;

  const IskraNavItem({required this.icon, required this.label});
}

/// The bottom navigation (`.nav`): 3 tabs, a raised indicator behind the
/// accent icon of the current one.
class IskraNavBar extends StatelessWidget {
  final List<IskraNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const IskraNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg,
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: NavigationBar(
        backgroundColor: t.bg,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: IskraIcon(item.icon, color: t.text2),
              selectedIcon: IskraIcon(item.icon, color: t.accentText),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
