import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

// The switch: a 52×32 pill with a 2 px border; the thumb grows from 16 (off)
// to 24 (on) and sits 6 or 2 px in from the border, so it is centred.
const _trackWidth = 52.0;
const _trackHeight = 32.0;
const _trackBorder = 2.0;
const _thumbOff = 16.0;
const _thumbOn = 24.0;
const _thumbInsetOff = 6.0;
const _thumbInsetOn = 2.0;

/// The Iskra switch (`.switch`), 52×32; null [onChanged] disables it.
class IskraSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Accessible name when the switch stands alone.
  final String? semanticLabel;

  /// Takes taps over the 48 dp touch height and [targetPadding] around the
  /// track, for a switch that stands alone rather than in a row that toggles
  /// it.
  final bool touchTarget;
  final EdgeInsetsGeometry targetPadding;

  const IskraSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.touchTarget = false,
    this.targetPadding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final enabled = onChanged != null;
    final duration = IskraMotion.reduced(context)
        ? Duration.zero
        : IskraMotion.fast;
    final thumb = value ? _thumbOn : _thumbOff;
    final track = AnimatedContainer(
      duration: duration,
      curve: IskraMotion.ease,
      width: _trackWidth,
      height: _trackHeight,
      decoration: BoxDecoration(
        color: value ? t.accent : t.raised,
        borderRadius: BorderRadius.circular(_trackHeight / 2),
        border: Border.all(
          color: value ? t.accent : t.control,
          width: _trackBorder,
        ),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: IskraMotion.ease,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.all(value ? _thumbInsetOn : _thumbInsetOff),
          child: AnimatedContainer(
            duration: duration,
            width: thumb,
            height: thumb,
            decoration: BoxDecoration(
              color: value ? t.onAccent : t.text2,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: _target(Opacity(opacity: enabled ? 1 : 0.45, child: track)),
      ),
    );
  }

  Widget _target(Widget track) {
    if (!touchTarget) return track;
    return Padding(
      padding: targetPadding,
      child: SizedBox(
        height: IskraSize.touch,
        child: Center(widthFactor: 1, child: track),
      ),
    );
  }
}

/// The Iskra radio mark (`.radio`), 24 px; the row around it handles taps.
class IskraRadio extends StatelessWidget {
  final bool selected;
  final bool enabled;

  const IskraRadio({super.key, required this.selected, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final color = !enabled
        ? t.text3
        : selected
        ? t.accent
        : t.control;
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        padding: const EdgeInsets.all(2),
        child: selected
            ? DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
            : null,
      ),
    );
  }
}

/// The Iskra checkbox mark (`.check`), 24 px; null [value] is "mixed".
class IskraCheckbox extends StatelessWidget {
  final bool? value;
  final bool enabled;

  const IskraCheckbox({super.key, required this.value, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final on = value != false;
    final fill = enabled ? t.accent : t.text3;
    return Semantics(
      checked: value == true,
      mixed: value == null,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: on ? fill : Colors.transparent,
          borderRadius: IskraRadius.all(IskraRadius.xs),
          border: on ? null : Border.all(color: t.control, width: 2),
        ),
        child: on
            ? CustomPaint(
                painter: _CheckMarkPainter(color: t.onAccent, mixed: !value!),
              )
            : null,
      ),
    );
  }
}

class _CheckMarkPainter extends CustomPainter {
  final Color color;
  final bool mixed;

  _CheckMarkPainter({required this.color, required this.mixed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final s = size.width / 24;
    if (mixed) {
      canvas.drawLine(Offset(7 * s, 12 * s), Offset(17 * s, 12 * s), paint);
      return;
    }
    final path = Path()
      ..moveTo(6.5 * s, 12.5 * s)
      ..lineTo(10.5 * s, 16.5 * s)
      ..lineTo(17.5 * s, 8 * s);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckMarkPainter old) =>
      old.color != color || old.mixed != mixed;
}
