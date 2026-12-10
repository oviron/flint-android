import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'controls.dart';
import 'surfaces.dart';

/// What sits at the end of an [IskraRow].
sealed class IskraTrailing {
  const IskraTrailing();

  /// A short value in secondary text, e.g. «VPN» or «36».
  const factory IskraTrailing.value(String text, {bool chevron}) =
      _ValueTrailing;

  /// A chevron: the row opens a page.
  const factory IskraTrailing.chevron() = _ChevronTrailing;

  /// A switch; tapping the row toggles it.
  const factory IskraTrailing.switcher({
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) = _SwitchTrailing;

  /// A radio mark; the row's onTap selects.
  const factory IskraTrailing.radio(bool selected) = _RadioTrailing;

  /// A checkbox mark; null is "mixed". The row's onTap toggles.
  const factory IskraTrailing.checkbox(bool? value) = _CheckboxTrailing;

  /// Any widget: a route pill, a badge, an icon button.
  const factory IskraTrailing.widget(Widget child) = _WidgetTrailing;
}

class _ValueTrailing extends IskraTrailing {
  final String text;
  final bool chevron;

  const _ValueTrailing(this.text, {this.chevron = true});
}

class _ChevronTrailing extends IskraTrailing {
  const _ChevronTrailing();
}

class _SwitchTrailing extends IskraTrailing {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SwitchTrailing({required this.value, required this.onChanged});
}

class _RadioTrailing extends IskraTrailing {
  final bool selected;

  const _RadioTrailing(this.selected);
}

class _CheckboxTrailing extends IskraTrailing {
  final bool? value;

  const _CheckboxTrailing(this.value);
}

class _WidgetTrailing extends IskraTrailing {
  final Widget child;

  const _WidgetTrailing(this.child);
}

/// How the leading icon of an [IskraRow] is drawn.
enum IskraRowIcon {
  /// A raised 40 px plate.
  plate,

  /// An accent-filled plate (the active profile).
  accent,

  /// The bare icon in secondary colour.
  plain,
}

/// The list row (`.row`): leading icon, title, subtitle and a trailing part.
/// Min height 56; two-line rows grow.
class IskraRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IskraIcons? icon;
  final IskraRowIcon iconStyle;

  /// Replaces [icon] when the start needs something else (a radio, a flag).
  final Widget? leading;
  final IskraTrailing? trailing;
  final VoidCallback? onTap;

  /// Accent title: the current choice.
  final bool selected;

  /// Danger title and icon: a destructive row.
  final bool danger;
  final bool enabled;

  /// Shows a drag handle at the start.
  final bool dragHandle;

  /// Lets long titles wrap instead of ending in an ellipsis.
  final bool wrapTitle;

  /// Puts [trailing] under a title too long to share the line with it, so
  /// neither is cut.
  final bool trailingBelow;

  const IskraRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconStyle = IskraRowIcon.plate,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.danger = false,
    this.enabled = true,
    this.dragHandle = false,
    this.wrapTitle = true,
    this.trailingBelow = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final titleColor = !enabled
        ? t.text3
        : danger
        ? t.danger
        : selected
        ? t.accentText
        : t.text;
    final titleStyle = IskraType.bodyL
        .weight(selected ? FontWeight.w600 : FontWeight.w500)
        .copyWith(color: titleColor);
    final subStyle = IskraType.caption.copyWith(
      color: enabled ? t.text2 : t.text3,
    );
    final trailing = this.trailing;
    final tap = !enabled
        ? null
        : trailing is _SwitchTrailing && onTap == null
        ? (trailing.onChanged == null
              ? null
              : () => trailing.onChanged!(!trailing.value))
        : onTap;

    final main = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: titleStyle,
          maxLines: wrapTitle ? null : 1,
          overflow: wrapTitle ? null : TextOverflow.ellipsis,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: subStyle),
        ],
      ],
    );
    Widget layout(bool below) {
      final children = <Widget>[
        ..._start(t),
        Expanded(
          child: below
              ? Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [main, _trailing(context, t, trailing!)],
                )
              : main,
        ),
        if (trailing != null && !below) _trailing(context, t, trailing),
      ];
      return Row(spacing: 14, children: children);
    }

    final Widget row;
    if (trailing is _WidgetTrailing && !trailingBelow && wrapTitle) {
      // A pill or a button beside a title or subtitle whose longest word no
      // longer fits next to it would break that word: it goes under instead.
      // A one-line title is cut with an ellipsis and keeps it beside.
      row = Row(
        spacing: 14,
        children: [
          ..._start(t),
          Expanded(
            child: _BesideOrBelow(gap: 14, children: [main, trailing.child]),
          ),
        ],
      );
    } else if (trailing is _ValueTrailing && !trailingBelow) {
      // A value beside a title whose longest word no longer fits (large text
      // on a narrow screen) would break that word: it goes under instead.
      final scaler = MediaQuery.textScalerOf(context);
      row = LayoutBuilder(
        builder: (context, constraints) => layout(
          _valueCrowdsTitle(
            maxWidth: constraints.maxWidth,
            titleStyle: titleStyle,
            trailing: trailing,
            scaler: scaler,
          ),
        ),
      );
    } else {
      row = layout(trailingBelow && trailing != null);
    }

    return Semantics(
      button: tap != null && trailing is! _SwitchTrailing,
      selected: selected,
      enabled: enabled,
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: IskraSize.row),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: row,
          ),
        ),
      ),
    );
  }

  /// The drag handle and the leading icon, whichever the row has.
  List<Widget> _start(IskraTokens t) => [
    if (dragHandle)
      Padding(
        padding: const EdgeInsets.only(right: 2),
        child: IskraIcon(IskraIcons.drag, size: 24, color: t.text3),
      ),
    if (leading != null) leading! else if (icon != null) _leadingIcon(t),
  ];

  /// Whether [trailing] beside the title leaves less room than the title's
  /// longest word needs.
  bool _valueCrowdsTitle({
    required double maxWidth,
    required TextStyle titleStyle,
    required _ValueTrailing trailing,
    required TextScaler scaler,
  }) {
    if (!maxWidth.isFinite) return false;
    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final word = title.split(RegExp(r'\s+')).fold<double>(0, (widest, w) {
      final ww = width(w, titleStyle);
      return ww > widest ? ww : widest;
    });
    final value = width(trailing.text, _valueStyle).clamp(0, _valueMaxWidth);
    const gap = 14.0;
    final start =
        (dragHandle ? 24 + 2 + gap : 0) +
        (leading != null || icon != null ? 40 + gap : 0);
    final end = gap + value + (trailing.chevron ? 8 + 20 : 0);
    return word > maxWidth - start - end;
  }

  static const _valueMaxWidth = 150.0;

  static final _valueStyle = IskraType.bodyS.weight(FontWeight.w500);

  Widget _leadingIcon(IskraTokens t) {
    return switch (iconStyle) {
      IskraRowIcon.plain => IskraIcon(
        icon!,
        size: 24,
        color: danger ? t.danger : t.text2,
      ),
      IskraRowIcon.accent => IskraIconPlate(icon: icon, accent: true),
      IskraRowIcon.plate => IskraIconPlate(
        icon: icon,
        tone: danger ? IskraTone.danger : IskraTone.neutral,
      ),
    };
  }

  Widget _trailing(BuildContext context, IskraTokens t, IskraTrailing tr) {
    final chevron = IskraIcon(
      IskraIcons.chevronRight,
      size: 20,
      color: t.text3,
    );
    return switch (tr) {
      _ValueTrailing(:final text, chevron: final withChevron) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _valueMaxWidth),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: _valueStyle.copyWith(color: t.text2),
            ),
          ),
          if (withChevron) chevron,
        ],
      ),
      _ChevronTrailing() => chevron,
      _SwitchTrailing(:final value, :final onChanged) => IskraSwitch(
        value: value,
        onChanged: enabled ? onChanged : null,
      ),
      _RadioTrailing(:final selected) => IskraRadio(
        selected: selected,
        enabled: enabled,
      ),
      _CheckboxTrailing(:final value) => IskraCheckbox(
        value: value,
        enabled: enabled,
      ),
      _WidgetTrailing(:final child) => child,
    };
  }
}

/// A section header (`.section-h`): spaced capitals, with an optional
/// action at the end (e.g. «Добавить», «Закрыть все»).
class SectionHeader extends StatelessWidget {
  final String title;

  /// Sits at the end of the line; usually an [IskraButton.text].
  final Widget? aside;

  /// Drops the top margin for the first header of a page.
  final bool first;

  const SectionHeader(this.title, {super.key, this.aside, this.first = false});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 8 : 24, 4, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 24),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                header: true,
                child: Text(
                  IskraType.upper(title),
                  style: IskraType.label.copyWith(color: t.text2),
                ),
              ),
            ),
            if (aside != null)
              Transform.translate(offset: const Offset(12, 0), child: aside),
          ],
        ),
      ),
    );
  }
}

/// A big radio card (`.option`) for a choice that needs a line of
/// explanation.
class IskraOption extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IskraIcons? icon;
  final bool selected;
  final VoidCallback? onTap;

  const IskraOption({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final radius = IskraRadius.all(IskraRadius.l);
    return Semantics(
      container: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? t.surfaceSel : t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? t.accent : t.line,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: EdgeInsets.all(selected ? 15 : 16),
              child: Row(
                spacing: 14,
                children: [
                  if (icon != null) IskraIconPlate(icon: icon),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: IskraType.bodyL.copyWith(color: t.text),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: IskraType.caption.copyWith(color: t.text2),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IskraRadio(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays out a row's text and the widget at its end side by side, or the
/// widget under the text when beside it the text's longest word would not
/// fit.
class _BesideOrBelow extends MultiChildRenderObjectWidget {
  final double gap;

  const _BesideOrBelow({required this.gap, required super.children})
    : assert(children.length == 2);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBesideOrBelow(gap: gap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBesideOrBelow renderObject,
  ) {
    renderObject.gap = gap;
  }
}

class _BesideOrBelowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideOrBelowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideOrBelowParentData> {
  _RenderBesideOrBelow({required double gap}) : _gap = gap;

  /// Space between the text and the widget under it.
  static const _below = 6.0;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  RenderBox get _main => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideOrBelowParentData) {
      child.parentData = _BesideOrBelowParentData();
    }
  }

  // The size, and where the text and the end widget go.
  (Size, Offset, Offset) _arrange(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final end = layoutChild(_end, BoxConstraints(maxWidth: width));
    final beside = width - end.width - _gap;
    if (!width.isFinite ||
        beside >= _main.getMinIntrinsicWidth(double.infinity)) {
      final main = layoutChild(
        _main,
        BoxConstraints(maxWidth: math.max(0, beside)),
      );
      final height = math.max(main.height, end.height);
      return (
        constraints.constrain(Size(width, height)),
        Offset(0, (height - main.height) / 2),
        Offset(width - end.width, (height - end.height) / 2),
      );
    }
    final main = layoutChild(_main, BoxConstraints(maxWidth: width));
    return (
      constraints.constrain(Size(width, main.height + _below + end.height)),
      Offset.zero,
      Offset(0, main.height + _below),
    );
  }

  @override
  void performLayout() {
    final (arranged, main, end) = _arrange(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = arranged;
    (_main.parentData! as _BesideOrBelowParentData).offset = main;
    (_end.parentData! as _BesideOrBelowParentData).offset = end;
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
      _gap +
      _end.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
