import 'dart:math' as math;

import 'package:flint/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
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
      // The scaffold lets a FAB be as wide as the screen and keeps only its
      // right margin: a long label in a large font would push it past the
      // left edge instead of ending in an ellipsis.
      floatingActionButton: fab == null
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(
                  0,
                  MediaQuery.sizeOf(context).width -
                      MediaQuery.paddingOf(context).horizontal -
                      2 * kFloatingActionButtonMargin,
                ),
              ),
              child: fab,
            ),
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
/// bar's size steps down to a smaller one and wraps to a second line where
/// the bar has room for it; what still does not fit is drawn, subtitle
/// too, at a smaller text scale, down to the unscaled size, so a long title
/// in a large font is read whole. Only what even that cannot hold ends in an ellipsis. The
/// subtitle is always one line, cut with an ellipsis.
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
        TextPainter paint(
          String text,
          TextStyle style,
          int lines,
          TextScaler scaler, {
          String? ellipsis,
        }) => TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: lines,
          ellipsis: ellipsis,
        )..layout(maxWidth: constraints.maxWidth);

        double heightOf(
          String text,
          TextStyle style,
          int lines,
          TextScaler scaler,
        ) {
          final painter = paint(text, style, lines, scaler);
          final height = painter.didExceedMaxLines
              ? double.infinity
              : painter.height;
          painter.dispose();
          return height;
        }

        // The subtitle as drawn: one line, the rest cut.
        double under(TextScaler scaler) {
          if (subtitle == null) return 0;
          final painter = paint(
            subtitle!,
            subtitleStyle,
            1,
            scaler,
            ellipsis: '\u2026',
          );
          final height = painter.height;
          painter.dispose();
          return height;
        }

        final scale = scaler.scale(1);
        final steps = [
          (root ? IskraType.titleL : IskraType.title, 1, scaler),
          if (root) (IskraType.title, 1, scaler),
          (IskraType.titleS, 2, scaler),
          for (final max in const [1.2, 1.1, 1.0])
            if (max < scale)
              (IskraType.titleS, 2, scaler.clamp(maxScaleFactor: max)),
        ];
        final (style, lines, stepScaler) = steps.firstWhere(
          (s) =>
              heightOf(title, s.$1, s.$2, s.$3) + under(s.$3) <=
              constraints.maxHeight,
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
              textScaler: stepScaler,
              style: style.copyWith(color: color),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: stepScaler,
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

/// Lays out [main] and [end] on one line, or [end] under [main] when the line
/// is too short for both, so neither has to break a word or be cut.
///
/// Beside, both are centred on the line: [end] sits at the far edge, or right
/// after [main] (and [separator]) when [endAtEdge] is off. Under, both start at
/// the leading edge [below] apart, and [separator] is not drawn.
class IskraBesideOrBelow extends MultiChildRenderObjectWidget {
  /// Space between [main] and [end] on one line.
  final double gap;

  /// Space between [main] and [end] one under the other.
  final double below;

  /// What has to fit beside [end]: all of [main] on one line, or only its
  /// longest word, so [main] may wrap.
  final bool wholeMain;
  final bool endAtEdge;

  /// Overrides `_main.getMinIntrinsicWidth` when `wholeMain` is false (e.g.
  /// when `main` wraps at hyphens or zero-width spaces that SkParagraph's
  /// `minIntrinsicWidth` ignores).
  final double? minMainWidth;
  final bool _separated;

  IskraBesideOrBelow({
    super.key,
    required Widget main,
    Widget? separator,
    required Widget end,
    this.gap = 0,
    this.below = 0,
    this.wholeMain = false,
    this.endAtEdge = true,
    this.minMainWidth,
  }) : _separated = separator != null,
       super(children: [main, ?separator, end]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBesideOrBelow(
    gap: gap,
    below: below,
    wholeMain: wholeMain,
    endAtEdge: endAtEdge,
    minMainWidth: minMainWidth,
    separated: _separated,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBesideOrBelow)
      ..gap = gap
      ..below = below
      ..wholeMain = wholeMain
      ..endAtEdge = endAtEdge
      ..minMainWidth = minMainWidth
      ..separated = _separated;
  }
}

class _BesideOrBelowData extends ContainerBoxParentData<RenderBox> {
  bool shown = true;
}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideOrBelowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideOrBelowData> {
  _RenderBesideOrBelow({
    required double gap,
    required double below,
    required bool wholeMain,
    required bool endAtEdge,
    required double? minMainWidth,
    required bool separated,
  }) : _gap = gap,
       _below = below,
       _wholeMain = wholeMain,
       _endAtEdge = endAtEdge,
       _minMainWidth = minMainWidth,
       _separated = separated;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _below;
  set below(double value) {
    if (value == _below) return;
    _below = value;
    markNeedsLayout();
  }

  bool _wholeMain;
  set wholeMain(bool value) {
    if (value == _wholeMain) return;
    _wholeMain = value;
    markNeedsLayout();
  }

  bool _endAtEdge;
  set endAtEdge(bool value) {
    if (value == _endAtEdge) return;
    _endAtEdge = value;
    markNeedsLayout();
  }

  double? _minMainWidth;
  set minMainWidth(double? value) {
    if (value == _minMainWidth) return;
    _minMainWidth = value;
    markNeedsLayout();
  }

  bool _separated;
  set separated(bool value) {
    if (value == _separated) return;
    _separated = value;
    markNeedsLayout();
  }

  RenderBox get _main => firstChild!;
  RenderBox? get _separator => _separated ? childAfter(_main) : null;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideOrBelowData) {
      child.parentData = _BesideOrBelowData();
    }
  }

  // The size, and where the main part, the separator and the end widget go;
  // the separator's place is null when it is not drawn.
  (Size, Offset, Offset?, Offset) _arrange(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: width);
    final end = layoutChild(_end, loose);
    final separator = _separator;
    final dot = separator == null ? Size.zero : layoutChild(separator, loose);
    final beside = width - end.width - dot.width - _gap;
    final needed = _wholeMain
        ? _main.getMaxIntrinsicWidth(double.infinity)
        : _minMainWidth ?? _main.getMinIntrinsicWidth(double.infinity);
    if (!width.isFinite || beside >= needed) {
      final main = layoutChild(
        _main,
        BoxConstraints(maxWidth: math.max(0, beside)),
      );
      final height = math.max(main.height, math.max(dot.height, end.height));
      final line = main.width + dot.width + _gap + end.width;
      // With no width to fill (a Row's child that is not Flexible), there
      // is no far edge: the end follows the main part.
      final edge = _endAtEdge && width.isFinite;
      return (
        constraints.constrain(Size(edge ? width : line, height)),
        Offset(0, (height - main.height) / 2),
        separator == null
            ? null
            : Offset(main.width, (height - dot.height) / 2),
        Offset(
          edge ? width - end.width : line - end.width,
          (height - end.height) / 2,
        ),
      );
    }
    final main = layoutChild(_main, loose);
    return (
      constraints.constrain(
        Size(
          _endAtEdge ? width : math.max(main.width, end.width),
          main.height + _below + end.height,
        ),
      ),
      Offset.zero,
      null,
      Offset(0, main.height + _below),
    );
  }

  @override
  void performLayout() {
    final (arranged, main, separator, end) = _arrange(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = arranged;
    (_main.parentData! as _BesideOrBelowData).offset = main;
    (_end.parentData! as _BesideOrBelowData).offset = end;
    if (_separator case final dot?) {
      (dot.parentData! as _BesideOrBelowData)
        ..shown = separator != null
        ..offset = separator ?? Offset.zero;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).$1;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _main.getMinIntrinsicWidth(height),
    _end.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _main.getMaxIntrinsicWidth(height) +
      (_separator?.getMaxIntrinsicWidth(height) ?? 0) +
      _gap +
      _end.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in getChildrenAsList()) {
      final data = child.parentData! as _BesideOrBelowData;
      if (data.shown) context.paintChild(child, offset + data.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final data = child.parentData! as _BesideOrBelowData;
      if (!data.shown) continue;
      final hit = result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, transformed) =>
            child!.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
