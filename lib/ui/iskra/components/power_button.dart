import 'dart:math' as math;

import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';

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
