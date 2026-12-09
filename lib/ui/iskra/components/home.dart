import 'dart:math' as math;

import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'servers.dart';
import 'surfaces.dart';

/// The state the [PowerButton] draws.
enum PowerState {
  /// Grey surface: tap to connect.
  off,

  /// Grey surface, accent icon and a spinning ring.
  connecting,

  /// Accent fill with a glow.
  on,
}

/// The 176 px power button of Home; the state change animates.
class PowerButton extends StatefulWidget {
  final PowerState state;
  final VoidCallback? onPressed;

  /// Overrides the accessible name («Подключить» / «Отключить»).
  final String? semanticLabel;

  const PowerButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.semanticLabel,
  });

  @override
  State<PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends State<PowerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PowerButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run =
        widget.state == PowerState.connecting && !IskraMotion.reduced(context);
    if (run && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!run && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final on = state == PowerState.on;
    final duration = IskraMotion.reduced(context)
        ? Duration.zero
        : IskraMotion.std;
    final iconColor = switch (state) {
      PowerState.off => t.text,
      PowerState.connecting => t.accentText,
      PowerState.on => t.onAccent,
    };
    final halo = t.isDark
        ? const Color(0x8C2A2F38)
        : t.raised.withValues(alpha: 0.9);
    final shadows = on
        ? [
            BoxShadow(
              color: t.accent.withValues(alpha: 0.14),
              spreadRadius: 12,
            ),
            BoxShadow(
              color: t.accent.withValues(alpha: 0.06),
              spreadRadius: 24,
            ),
            BoxShadow(
              color: t.accent.withValues(alpha: 0.22),
              offset: const Offset(0, 16),
              blurRadius: 48,
            ),
          ]
        : [BoxShadow(color: halo, spreadRadius: 14)];
    final label =
        widget.semanticLabel ??
        (on || state == PowerState.connecting
            ? l10n.powerDisconnect
            : l10n.powerConnect);

    return Semantics(
      container: true,
      button: true,
      enabled: widget.onPressed != null,
      toggled: on,
      label: label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 176 + 2 * 24,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: IskraMotion.ease,
                width: 176,
                height: 176,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? t.accent : t.surface,
                  border: on ? null : Border.all(color: t.line),
                  boxShadow: shadows,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: widget.onPressed,
                    child: Center(
                      child: TweenAnimationBuilder<Color?>(
                        duration: duration,
                        tween: ColorTween(end: iconColor),
                        builder: (_, color, _) => IskraIcon(
                          IskraIcons.power,
                          size: 52,
                          strokeWidth: 2.2,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (state == PowerState.connecting)
                IgnorePointer(
                  child: RotationTransition(
                    turns: _spin,
                    child: CustomPaint(
                      size: const Size.square(176 + 28),
                      painter: _RingPainter(
                        track: t.accent.withValues(alpha: 0.16),
                        arc: t.accent,
                      ),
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

class _RingPainter extends CustomPainter {
  final Color track;
  final Color arc;

  _RingPainter({required this.track, required this.arc});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = track;
    canvas.drawOval(rect, paint);
    paint
      ..color = arc
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2 - math.pi / 4, math.pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.track != track || old.arc != arc;
}

// A line of [IskraType.title], the status word.
const double _wordLine = 26;

/// The status under the power button: a word with a dot, the timer, a
/// check line and an optional footer (the IP and traffic line).
class StatusBlock extends StatelessWidget {
  /// «Отключено», «Подключаемся…», «Подключено».
  final String word;

  /// Dot before the word; null hides it.
  final IskraTone? dot;
  final bool dotPulse;

  /// «00:00:14».
  final String? timer;

  /// The check line («Проверено через VPN · 142 мс») or a hint.
  final String? hint;
  final IskraIcons? hintIcon;
  final IskraTone hintTone;

  /// Usually a [StatusTraffic].
  final Widget? footer;

  const StatusBlock({
    super.key,
    required this.word,
    this.dot,
    this.dotPulse = false,
    this.timer,
    this.hint,
    this.hintIcon,
    this.hintTone = IskraTone.ok,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              // Beside the first line of a word that wraps, not halfway
              // down it.
              if (dot != null)
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(_wordLine),
                  child: Center(
                    child: IskraDot(tone: dot!, large: true, pulse: dotPulse),
                  ),
                ),
              // A long word («Ждём разрешения Android») wraps instead of
              // overflowing, its box as wide as its longest line, so the
              // dot stays by the text.
              Flexible(
                child: Text(
                  word,
                  textAlign: TextAlign.center,
                  textWidthBasis: TextWidthBasis.longestLine,
                  style: IskraType.title.copyWith(color: t.text),
                ),
              ),
            ],
          ),
          if (timer != null)
            Text(
              timer!,
              style: IskraType.display.copyWith(
                fontSize: 28,
                height: 34 / 28,
                color: t.text,
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          if (hint != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (hintIcon != null)
                  IskraIcon(hintIcon!, size: 16, color: hintTone.fg(t)),
                Flexible(
                  child: Text(
                    hint!,
                    textAlign: TextAlign.center,
                    style: IskraType.caption.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
          ?footer,
        ],
      ),
    );
  }
}

/// The line «🇳🇱 45.142.164.71 · ↓ 12 KB ↑ 3 KB ›» under the status; opens
/// diagnostics.
class StatusTraffic extends StatelessWidget {
  final String? flag;

  /// Shown bold: the external IP.
  final String primary;

  /// Shown after a dot: the traffic.
  final String? secondary;
  final VoidCallback? onTap;

  const StatusTraffic({
    super.key,
    this.flag,
    required this.primary,
    this.secondary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final style = IskraType.bodyS
        .weight(FontWeight.w500)
        .copyWith(color: t.text2);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (flag != null) ...[
                          TextSpan(
                            text: flag,
                            style: const TextStyle(
                              fontFamily: IskraFonts.emoji,
                            ),
                          ),
                          const TextSpan(text: ' '),
                        ],
                        TextSpan(
                          text: primary,
                          style: IskraType.bodyS
                              .weight(FontWeight.w600)
                              .copyWith(color: t.text),
                        ),
                        if (secondary != null) TextSpan(text: ' · $secondary'),
                      ],
                    ),
                    style: style,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onTap != null)
                  IskraIcon(IskraIcons.chevronRight, size: 16, color: t.text3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The reason line (`.reason`): why automation decided something, e.g.
/// «Выключен правилом по сети: **Wi-Fi HOME**». [title] adds a bold first
/// line; [tone] tints the icon and border.
class ReasonLine extends StatelessWidget {
  final IskraIcons icon;
  final String? title;
  final String text;

  /// Appended to [text] in bold.
  final String? strong;
  final IskraTone tone;
  final VoidCallback? onTap;

  const ReasonLine({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.strong,
    this.tone = IskraTone.neutral,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final body = IskraType.bodyS.copyWith(color: t.text2);
    final bold = IskraType.bodyS
        .weight(FontWeight.w600)
        .copyWith(color: t.text);
    final radius = IskraRadius.all(IskraRadius.m);
    return Semantics(
      container: true,
      button: onTap != null,
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: tone == IskraTone.neutral ? t.line : tone.line(t),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                spacing: 10,
                children: [
                  IskraIcon(
                    icon,
                    size: 20,
                    color: tone == IskraTone.neutral ? t.text2 : tone.fg(t),
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          if (title != null)
                            TextSpan(text: '$title\n', style: bold),
                          TextSpan(text: text),
                          if (strong != null)
                            TextSpan(text: strong, style: bold),
                        ],
                      ),
                      style: body,
                    ),
                  ),
                  if (onTap != null)
                    IskraIcon(
                      IskraIcons.chevronRight,
                      size: 20,
                      color: t.text3,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The kind of an [EventCard].
enum EventKind { warning, error, info }

/// One button of an [EventCard].
@immutable
class EventAction {
  final String label;
  final VoidCallback? onPressed;
  final IskraIcons? icon;
  final IskraButtonVariant variant;

  const EventAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = IskraButtonVariant.secondary,
  });
}

/// An event card (`.event`): something on Home that needs attention, with
/// up to two actions (more are not drawn).
class EventCard extends StatelessWidget {
  final EventKind kind;
  final String title;
  final String? text;
  final List<EventAction> actions;

  const EventCard({
    super.key,
    required this.kind,
    required this.title,
    this.text,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final (icon, color, tint, border) = switch (kind) {
      EventKind.warning => (
        IskraIcons.warning,
        t.warn,
        t.warn.withValues(alpha: 0.06),
        t.warnLine,
      ),
      EventKind.error => (
        IskraIcons.error,
        t.danger,
        t.danger.withValues(alpha: 0.07),
        t.dangerLine,
      ),
      EventKind.info => (IskraIcons.info, t.info, Colors.transparent, t.line),
    };
    return Semantics(
      container: true,
      liveRegion: kind != EventKind.info,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color.alphaBlend(tint, t.surface),
          borderRadius: IskraRadius.all(IskraRadius.l),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: IskraIcon(icon, color: color),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: IskraType.bodyL
                        .weight(FontWeight.w600)
                        .copyWith(color: t.text),
                  ),
                  if (text != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      text!,
                      style: IskraType.bodyS.copyWith(color: t.text2),
                    ),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final a in actions.take(2))
                          IskraButton(
                            label: a.label,
                            icon: a.icon,
                            variant: a.variant,
                            onPressed: a.onPressed,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The server card of Home (`.server-card`): flag, node name, the route to
/// it and its latency; opens the server sheet.
class ServerCard extends StatelessWidget {
  final String name;
  final String? flag;

  /// The chain to the node, e.g. `['VPN', 'auto', 'qde']`.
  final List<String> route;
  final IskraLatency latency;
  final VoidCallback? onTap;

  const ServerCard({
    super.key,
    required this.name,
    this.flag,
    this.route = const [],
    this.latency = const IskraLatency.untested(),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final radius = IskraRadius.all(IskraRadius.l);
    return Semantics(
      container: true,
      button: onTap != null,
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: t.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                spacing: 14,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.raised,
                      borderRadius: IskraRadius.all(IskraRadius.m),
                    ),
                    child: flag != null
                        ? Text(
                            flag!,
                            style: const TextStyle(
                              fontSize: 24,
                              height: 1,
                              fontFamily: IskraFonts.emoji,
                            ),
                          )
                        : IskraIcon(IskraIcons.server, color: t.text2),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IskraType.body
                              .weight(FontWeight.w600)
                              .copyWith(
                                fontSize: 17,
                                height: 24 / 17,
                                color: t.text,
                              ),
                        ),
                        if (route.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          RouteText(route),
                        ],
                      ],
                    ),
                  ),
                  LatencyText(latency),
                  if (onTap != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: IskraIcon(IskraIcons.chevronRight, color: t.text3),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile row of Home (`.profile-row`): «Mobile.yaml · обновлён …» with
/// a caret; opens the profiles sheet. [error] turns the detail red.
class ProfileRow extends StatelessWidget {
  final String name;
  final String? detail;
  final bool error;
  final VoidCallback? onTap;

  const ProfileRow({
    super.key,
    required this.name,
    this.detail,
    this.error = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final detailStyle = IskraType.bodyS.copyWith(
      color: error ? t.danger : t.text2,
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: [name, ?detail].join(' · '),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                spacing: 10,
                children: [
                  IskraIcon(IskraIcons.layers, size: 20, color: t.text2),
                  // A detail that does not fit beside the name goes under it.
                  Expanded(
                    child: ExcludeSemantics(
                      child: _BesideOrBelow(
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IskraType.body
                                .weight(FontWeight.w600)
                                .copyWith(color: t.text),
                          ),
                          if (detail != null) ...[
                            Text(' · ', style: detailStyle),
                            Text(
                              detail!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.line),
                    ),
                    child: IskraIcon(
                      IskraIcons.chevronDown,
                      size: 18,
                      color: t.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A name, a separator and a detail on one line, or the detail under the name
/// and no separator when the line is too short. The name may be alone.
class _BesideOrBelow extends MultiChildRenderObjectWidget {
  const _BesideOrBelow({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBesideOrBelow();
}

class _PartData extends ContainerBoxParentData<RenderBox> {
  bool shown = true;
}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PartData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PartData) child.parentData = _PartData();
  }

  // The size, and where each part goes; null for one that is not shown.
  (Size, List<Offset?>) _arrange(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final sizes = [
      for (final part in getChildrenAsList()) layoutChild(part, loose),
    ];
    final width = sizes.fold(0.0, (sum, size) => sum + size.width);
    if (width <= constraints.maxWidth || sizes.length < 3) {
      final height = sizes.fold(0.0, (max, s) => math.max(max, s.height));
      var x = 0.0;
      final offsets = <Offset?>[];
      for (final size in sizes) {
        offsets.add(Offset(x, (height - size.height) / 2));
        x += size.width;
      }
      return (constraints.constrain(Size(width, height)), offsets);
    }
    final [name, _, detail] = sizes;
    return (
      constraints.constrain(
        Size(math.max(name.width, detail.width), name.height + detail.height),
      ),
      [Offset.zero, null, Offset(0, name.height)],
    );
  }

  @override
  void performLayout() {
    final (arranged, offsets) = _arrange(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = arranged;
    for (final (i, part) in getChildrenAsList().indexed) {
      (part.parentData! as _PartData)
        ..shown = offsets[i] != null
        ..offset = offsets[i] ?? Offset.zero;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).$1;

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (max, part) => math.max(max, part.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (sum, part) => sum + part.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final part in getChildrenAsList()) {
      final data = part.parentData! as _PartData;
      if (data.shown) context.paintChild(part, offset + data.offset);
    }
  }
}
