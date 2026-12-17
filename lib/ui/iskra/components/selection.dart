import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'surfaces.dart';

/// One option of an [IskraSegmented].
@immutable
class IskraSegment<T> {
  final T value;
  final String label;
  final IskraIcons? icon;

  const IskraSegment({required this.value, required this.label, this.icon});
}

/// A segmented control (`.seg`) for 2–4 options; [hint] explains the
/// selected one below it.
class IskraSegmented<T> extends StatelessWidget {
  final List<IskraSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? hint;

  const IskraSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  int _widthOf(BuildContext context, IskraSegment<T> segment) {
    final text = TextPainter(
      text: TextSpan(text: segment.label, style: _segmentStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    // With the margin each segment takes from the gap between them.
    final width = text.width + (segment.icon == null ? 0 : 24) + 16 + 4;
    text.dispose();
    return width.ceil();
  }

  @override
  Widget build(BuildContext context) {
    assert(segments.length >= 2 && segments.length <= 4);
    final t = context.iskra;
    final duration = IskraMotion.reduced(context)
        ? Duration.zero
        : IskraMotion.fast;
    final bar = Container(
      // The segments take up the rest of the 4 px around them and half the
      // gap between them, so even a short one is 48 px to the touch.
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: IskraRadius.all(IskraRadius.pill),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          // Each segment gets room in proportion to its label, as with
          // `flex: 1 1 auto` in the design: if all fit, none is cut.
          for (final s in segments)
            Flexible(
              fit: FlexFit.tight,
              flex: _widthOf(context, s),
              child: _SegmentButton(
                segment: s,
                selected: s.value == value,
                duration: duration,
                onTap: onChanged == null || s.value == value
                    ? null
                    : () => onChanged!(s.value),
              ),
            ),
        ],
      ),
    );
    if (hint == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(hint!, style: IskraType.caption.copyWith(color: t.text2)),
        ),
      ],
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  final IskraSegment<T> segment;
  final bool selected;
  final Duration duration;
  final VoidCallback? onTap;

  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final fg = selected ? t.onAccent : t.text2;
    return Semantics(
      container: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: segment.label,
      excludeSemantics: true,
      // Excluding the child's semantics drops its tap; give it back.
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: IskraMotion.ease,
          height: 44,
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? t.accent : Colors.transparent,
            borderRadius: IskraRadius.all(IskraRadius.pill),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              if (segment.icon != null)
                IskraIcon(segment.icon!, size: 18, color: fg),
              // On a narrow screen a label gets smaller, not cut.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    style: _segmentStyle.copyWith(color: fg),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _segmentStyle = IskraType.bodyS
    .weight(FontWeight.w600)
    .copyWith(height: 1.2);

/// The kind of an [IskraChip].
enum IskraChipKind {
  /// Multi-select: selected is a soft accent fill.
  filter,

  /// Single-select: selected is a solid accent fill.
  choice,

  /// A value that can be removed with its ×.
  input,

  /// A dashed "add" chip.
  add,
}

/// A 40 px chip (`.chip`) with a 48 px hit area, its × included.
class IskraChip extends StatelessWidget {
  final String label;
  final IskraIcons? icon;
  final IskraChipKind kind;
  final bool selected;
  final VoidCallback? onTap;

  /// For [IskraChipKind.input]: removes the value.
  final VoidCallback? onRemove;

  /// A trailing caret for chips that open a menu.
  final bool caret;

  /// A multi-select chip.
  const IskraChip.filter({
    super.key,
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
    this.caret = false,
  }) : kind = IskraChipKind.filter,
       onRemove = null;

  /// A chip that opens a menu: a trailing caret, never selected.
  const IskraChip.menu({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
  }) : kind = IskraChipKind.filter,
       selected = false,
       onRemove = null,
       caret = true;

  /// A single-select chip.
  const IskraChip.choice({
    super.key,
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  }) : kind = IskraChipKind.choice,
       onRemove = null,
       caret = false;

  /// A value with a remove button.
  const IskraChip.removable({
    super.key,
    required this.label,
    this.icon,
    required this.onRemove,
    this.onTap,
  }) : kind = IskraChipKind.input,
       selected = false,
       caret = false;

  /// A dashed "add" chip.
  const IskraChip.add({super.key, required this.label, required this.onTap})
    : kind = IskraChipKind.add,
      icon = IskraIcons.plus,
      selected = false,
      onRemove = null,
      caret = false;

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final solid = kind == IskraChipKind.choice && selected;
    final soft = kind == IskraChipKind.filter && selected;
    final bg = solid
        ? t.accent
        : soft
        ? t.accentSoft
        : kind == IskraChipKind.input
        ? t.raised
        : kind == IskraChipKind.add
        ? Colors.transparent
        : t.surface;
    final border = solid || soft
        ? t.accent
        : kind == IskraChipKind.input
        ? t.raised
        : kind == IskraChipKind.add
        ? Colors.transparent
        : t.line;
    final fg = solid ? t.onAccent : t.text;
    final iconColor = solid
        ? t.onAccent
        : selected || kind == IskraChipKind.add
        ? t.accentText
        : t.text2;

    final chip = Container(
      height: IskraSize.chip,
      padding: EdgeInsets.only(
        left: 14,
        right: kind == IskraChipKind.input ? 0 : 14,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: IskraRadius.all(IskraRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (icon != null) IskraIcon(icon!, size: 18, color: iconColor),
          // A long label in a narrow row (large text) shortens, not overflows.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: IskraType.bodyS
                  .weight(FontWeight.w600)
                  .copyWith(color: fg, height: 1.2),
            ),
          ),
          if (caret) IskraIcon(IskraIcons.chevronDown, size: 18, color: fg),
          // The × is drawn here; its 48 px hit area lies over the chip below.
          if (kind == IskraChipKind.input)
            SizedBox(
              width: IskraSize.touch,
              child: Center(
                child: IskraIcon(IskraIcons.close, size: 18, color: t.text2),
              ),
            ),
        ],
      ),
    );

    Widget body = kind == IskraChipKind.add
        ? CustomPaint(
            foregroundPainter: IskraDashedBorderPainter(
              color: t.lineStrong,
              radius: IskraSize.chip / 2,
            ),
            child: chip,
          )
        : chip;
    body = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: body,
      ),
    );
    // A choice that cannot be made now is dimmed like a switch that cannot
    // be turned, not drawn as if a tap would make it.
    final disabled =
        onTap == null &&
        !selected &&
        (kind == IskraChipKind.choice || kind == IskraChipKind.filter);
    if (disabled) body = Opacity(opacity: 0.45, child: body);
    // The 4 px above and below are transparent but take the touch too, so
    // the chip and its × are 48 px tall to the finger.
    return Semantics(
      container: true,
      button: onTap != null,
      enabled: disabled ? false : null,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // The pill takes the same tap, so it would be read twice.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: body,
              ),
            ),
            if (kind == IskraChipKind.input)
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: IskraSize.touch,
                child: Semantics(
                  container: true,
                  button: true,
                  label: '${AppLocalizations.of(context).delete} $label',
                  excludeSemantics: true,
                  // Excluding the child's semantics drops its tap; give it
                  // back.
                  onTap: onRemove,
                  child: InkResponse(
                    onTap: onRemove,
                    radius: IskraSize.touch / 2,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Where traffic goes, as drawn by [RoutePill].
enum RouteKind {
  /// "Via VPN": accent.
  vpn,

  /// "Bypass VPN": outlined.
  direct,

  /// "Block": danger.
  block,

  /// A scenario group by name: info.
  scenario,
}

/// The route pill (`.route-pill`): where a rule, app or connection goes.
/// [onTap] adds a caret and makes it a button.
class RoutePill extends StatelessWidget {
  final RouteKind kind;

  /// Overrides the default label; required for [RouteKind.scenario].
  final String? label;
  final VoidCallback? onTap;

  const RoutePill({super.key, required this.kind, this.label, this.onTap})
    : assert(kind != RouteKind.scenario || label != null);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final (bg, fg, icon, text) = switch (kind) {
      RouteKind.vpn => (
        t.accentSoft,
        t.accentText,
        IskraIcons.shield,
        l10n.routeViaVpn,
      ),
      RouteKind.direct => (
        Colors.transparent,
        t.text,
        IskraIcons.direct,
        l10n.routeDirect,
      ),
      RouteKind.block => (
        t.dangerSoft,
        t.danger,
        IskraIcons.block,
        l10n.routeBlock,
      ),
      RouteKind.scenario => (t.infoSoft, t.info, IskraIcons.route, ''),
    };
    final pill = Container(
      height: 32,
      padding: EdgeInsets.fromLTRB(10, 0, onTap != null ? 8 : 10, 0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: IskraRadius.all(IskraRadius.pill),
        border: kind == RouteKind.direct
            ? Border.all(color: t.lineStrong)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          IskraIcon(icon, size: 16, color: fg),
          Flexible(
            child: Text(
              label ?? text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: IskraType.caption
                  .weight(FontWeight.w600)
                  .copyWith(color: fg, height: 1.2),
            ),
          ),
          if (onTap != null)
            Opacity(
              opacity: 0.8,
              child: IskraIcon(IskraIcons.chevronDown, size: 16, color: fg),
            ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: pill,
          ),
        ),
      ),
    );
  }
}
