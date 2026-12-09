import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

/// A semantic colour role for badges, dots, reason lines and icon plates.
enum IskraTone { neutral, accent, ok, warn, danger, info }

/// Foreground and soft background of a [IskraTone].
extension IskraToneColors on IskraTone {
  /// The tone as text or icon colour.
  Color fg(IskraTokens t) => switch (this) {
    IskraTone.neutral => t.text,
    IskraTone.accent => t.accentText,
    IskraTone.ok => t.ok,
    IskraTone.warn => t.warn,
    IskraTone.danger => t.danger,
    IskraTone.info => t.info,
  };

  /// The tone as a tinted background.
  Color soft(IskraTokens t) => switch (this) {
    IskraTone.neutral => t.raised,
    IskraTone.accent => t.accentSoft,
    IskraTone.ok => t.okSoft,
    IskraTone.warn => t.warnSoft,
    IskraTone.danger => t.dangerSoft,
    IskraTone.info => t.infoSoft,
  };

  /// The tone as a border.
  Color line(IskraTokens t) => switch (this) {
    IskraTone.neutral => t.line,
    IskraTone.accent => t.accentLine,
    IskraTone.ok => t.ok.withValues(alpha: 0.45),
    IskraTone.warn => t.warnLine,
    IskraTone.danger => t.dangerLine,
    IskraTone.info => t.info.withValues(alpha: 0.45),
  };
}

/// How an [IskraCard] is filled.
enum IskraCardStyle { plain, warm, dashed }

/// A rounded surface (`.card`): radius 24, 1 px line, optional padding.
class IskraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final IskraCardStyle style;
  final VoidCallback? onTap;

  /// Overrides the border colour, e.g. `lineStrong` for a docked card.
  final Color? borderColor;

  const IskraCard({
    super.key,
    required this.child,
    this.padding,
    this.style = IskraCardStyle.plain,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final radius = IskraRadius.all(IskraRadius.l);
    final decoration = switch (style) {
      IskraCardStyle.plain => BoxDecoration(
        color: t.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? t.line),
      ),
      IskraCardStyle.warm => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.warm, t.surface],
        ),
        borderRadius: radius,
        border: Border.all(color: borderColor ?? t.warmLine),
      ),
      IskraCardStyle.dashed => BoxDecoration(borderRadius: radius),
    };
    Widget body = Padding(padding: padding ?? EdgeInsets.zero, child: child);
    if (onTap != null) {
      body = InkWell(onTap: onTap, borderRadius: radius, child: body);
    }
    final card = Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: decoration,
        child: ClipRRect(borderRadius: radius, child: body),
      ),
    );
    if (style != IskraCardStyle.dashed) return card;
    return CustomPaint(
      foregroundPainter: IskraDashedBorderPainter(
        color: borderColor ?? t.lineStrong,
        radius: IskraRadius.l,
      ),
      child: card,
    );
  }
}

/// A card holding rows separated by 1 px lines (`.card.list`).
class IskraCardList extends StatelessWidget {
  final List<Widget> children;
  final Color? borderColor;

  const IskraCardList({super.key, required this.children, this.borderColor});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return IskraCard(
      borderColor: borderColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            // A row alone in its list would be read as all around it.
            Semantics(container: true, child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// A small non-interactive label (`.badge`).
class IskraBadge extends StatelessWidget {
  final String label;
  final IskraIcons? icon;
  final IskraTone tone;

  /// Transparent with a border instead of a fill.
  final bool outlined;

  const IskraBadge(
    this.label, {
    super.key,
    this.icon,
    this.tone = IskraTone.neutral,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final fg = outlined
        ? (tone == IskraTone.neutral ? t.text2 : tone.fg(t))
        : tone == IskraTone.accent
        ? t.onAccent
        : tone.fg(t);
    final bg = outlined
        ? Colors.transparent
        : tone == IskraTone.accent
        ? t.accent
        : tone.soft(t);
    final border = outlined
        ? Border.all(color: tone == IskraTone.neutral ? t.lineStrong : fg)
        : null;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: IskraRadius.all(IskraRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IskraIcon(icon!, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            maxLines: 1,
            style: IskraType.label.copyWith(
              color: fg,
              letterSpacing: 0,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// A status dot, 8 px (or 10 px when [large]); [pulse] blinks it.
class IskraDot extends StatefulWidget {
  final IskraTone tone;
  final bool large;
  final bool pulse;

  /// Grey dot for "off".
  final bool off;

  const IskraDot({
    super.key,
    this.tone = IskraTone.ok,
    this.large = false,
    this.pulse = false,
    this.off = false,
  });

  @override
  State<IskraDot> createState() => _IskraDotState();
}

class _IskraDotState extends State<IskraDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(IskraDot old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.pulse && !IskraMotion.reduced(context);
    if (run && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!run && _c.isAnimating) {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final side = widget.large ? 10.0 : 8.0;
    final color = widget.off
        ? t.text3
        : widget.tone == IskraTone.accent
        ? t.accent
        : widget.tone.fg(t);
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.35).animate(_c),
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// The accent spinner (`.spinner`): 24 px, or 18 px when [small].
class IskraSpinner extends StatelessWidget {
  final bool small;
  final Color? color;

  const IskraSpinner({super.key, this.small = false, this.color});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final side = small ? 18.0 : 24.0;
    final c = color ?? t.accent;
    return SizedBox.square(
      dimension: side,
      child: CircularProgressIndicator(
        strokeWidth: small ? 2 : 2.5,
        color: c,
        backgroundColor: c.withValues(alpha: 0.2),
        value: IskraMotion.reduced(context) ? 0.25 : null,
      ),
    );
  }
}

/// A 40 px rounded square holding a row icon (`.row__icon`).
class IskraIconPlate extends StatelessWidget {
  final IskraIcons? icon;

  /// A letter or emoji instead of an icon (app initials, flags).
  final String? glyph;
  final IskraTone tone;

  /// Filled with the accent, ink on top.
  final bool accent;
  final double size;

  const IskraIconPlate({
    super.key,
    this.icon,
    this.glyph,
    this.tone = IskraTone.neutral,
    this.accent = false,
    this.size = 40,
  }) : assert(icon != null || glyph != null);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final fg = accent ? t.onAccent : tone.fg(t);
    final bg = accent
        ? t.accent
        : tone == IskraTone.neutral
        ? t.raised
        : tone.soft(t);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: IskraRadius.all(
          size >= 44 ? IskraRadius.m : IskraRadius.s,
        ),
      ),
      child: icon != null
          ? IskraIcon(icon!, size: 24, color: fg)
          : Text(
              glyph!,
              style: IskraType.titleS.copyWith(
                color: fg,
                fontFamilyFallback: const [IskraFonts.emoji],
              ),
            ),
    );
  }
}

/// Draws a dashed rounded border; used by dashed cards, chips and buttons.
class IskraDashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const IskraDashedBorderPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 1.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius.clamp(0, size.shortestSide / 2).toDouble();
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    const dash = 5.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(IskraDashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}

/// Step indicator for long flows (`.steps`).
class IskraSteps extends StatelessWidget {
  final int count;

  /// Steps up to and including this index are lit.
  final int current;

  const IskraSteps({super.key, required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= current ? t.accent : t.raised,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
