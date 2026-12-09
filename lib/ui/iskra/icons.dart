import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The Iskra icon set: a 24 grid, stroke 2, round caps and joins, no fill.
/// The SVG fragments are copied from the design's `icons.md`.
enum IskraIcons {
  power('<path d="M12 3v9"/><path d="M6.3 7.5a8 8 0 1 0 11.4 0"/>'),
  server(
    '<rect x="3" y="4" width="18" height="7" rx="2.5"/><rect x="3" y="13" width="18" height="7" rx="2.5"/><path d="M7 7.5h.01M7 16.5h.01"/>',
  ),
  settings(
    '<path d="M4 7h9M19 7h1M4 17h3M13 17h7"/><circle cx="16" cy="7" r="2.5"/><circle cx="10" cy="17" r="2.5"/>',
  ),
  globe(
    '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"/>',
  ),
  shield('<path d="M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6z"/>'),
  shieldCheck(
    '<path d="M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
  ),
  direct('<path d="M7 17L17 7M9 7h8v8"/>'),
  block('<circle cx="12" cy="12" r="9"/><path d="M5.6 5.6l12.8 12.8"/>'),
  route(
    '<circle cx="6" cy="5.5" r="2.5"/><circle cx="18" cy="18.5" r="2.5"/><path d="M8.5 5.5H15a3.5 3.5 0 0 1 0 7H9a3.5 3.5 0 0 0 0 7h6.5"/>',
  ),
  rules(
    '<circle cx="6" cy="5.5" r="2.2"/><circle cx="6" cy="18.5" r="2.2"/><circle cx="18" cy="8" r="2.2"/><path d="M6 7.7v8.6M18 10.2c0 4.3-6.5 3.3-11 6.3"/>',
  ),
  list('<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>'),
  apps(
    '<rect x="4" y="4" width="6.5" height="6.5" rx="2"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="2"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="2"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="2"/>',
  ),
  layers('<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 13l9 5 9-5"/>'),
  search('<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>'),
  sort('<path d="M7 4v16M3 16l4 4 4-4M17 20V4M13 8l4-4 4 4"/>'),
  filter('<path d="M4 5h16l-6 7.5V19l-4 1.5v-8z"/>'),
  more(
    '<circle cx="12" cy="5" r="1.2" fill="currentColor"/><circle cx="12" cy="12" r="1.2" fill="currentColor"/><circle cx="12" cy="19" r="1.2" fill="currentColor"/>',
  ),
  back('<path d="M15 5l-7 7 7 7"/>'),
  close('<path d="M6 6l12 12M18 6L6 18"/>'),
  plus('<path d="M12 5v14M5 12h14"/>'),
  check('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
  chevronRight('<path d="M9 5l7 7-7 7"/>'),
  chevronDown('<path d="M6 9l6 6 6-6"/>'),
  chevronUp('<path d="M6 15l6-6 6 6"/>'),
  unfold('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),
  arrowRight('<path d="M4 12h15M13 6l6 6-6 6"/>'),
  pin('<path d="M9 3h6l-1 6 4 4H6l4-4z"/><path d="M12 13v8"/>'),
  refresh(
    '<path d="M20 11a8 8 0 0 0-14.3-4.9L4 8"/><path d="M4 4v4h4"/><path d="M4 13a8 8 0 0 0 14.3 4.9L20 16"/><path d="M20 20v-4h-4"/>',
  ),
  undo('<path d="M9 14L4 9l5-5"/><path d="M4 9h11a5 5 0 0 1 0 10h-3"/>'),
  reset('<path d="M4 12a8 8 0 1 0 2.4-5.7L4 8.6"/><path d="M4 4v4.6h4.6"/>'),
  copy(
    '<rect x="8.5" y="8.5" width="11.5" height="11.5" rx="3"/><path d="M15.5 8.5V6.5a2.5 2.5 0 0 0-2.5-2.5H6.5A2.5 2.5 0 0 0 4 6.5V13a2.5 2.5 0 0 0 2.5 2.5h2"/>',
  ),
  trash(
    '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-12M9 7V4h6v3"/>',
  ),
  edit('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>'),
  drag(
    '<circle cx="9" cy="6" r="1"/><circle cx="15" cy="6" r="1"/><circle cx="9" cy="12" r="1"/><circle cx="15" cy="12" r="1"/><circle cx="9" cy="18" r="1"/><circle cx="15" cy="18" r="1"/>',
  ),
  qr(
    '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><path d="M14 14h3v3h-3zM20 14v.01M14 20h.01M17 20h4v-3"/>',
  ),
  file(
    '<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/>',
  ),
  link(
    '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  ),
  external(
    '<path d="M14 4h6v6M20 4l-9 9"/><path d="M18 14v4a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4"/>',
  ),
  clipboard(
    '<rect x="5" y="4" width="14" height="17" rx="2.5"/><rect x="9" y="2.5" width="6" height="3.5" rx="1"/><path d="M9 11h6M9 15h4"/>',
  ),
  wifi(
    '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0M9 16a5 5 0 0 1 6 0"/><path d="M12 19.5h.01"/>',
  ),
  cellular('<path d="M5 19v-3M10 19v-6M15 19v-9M20 19V5"/>'),
  dns('<path d="M12 21v-9M12 6V3"/><path d="M5 6h12l2.5 3L17 12H5z"/>'),
  database(
    '<ellipse cx="12" cy="5.5" rx="8" ry="2.5"/><path d="M4 5.5v13c0 1.4 3.6 2.5 8 2.5s8-1.1 8-2.5v-13M4 12c0 1.4 3.6 2.5 8 2.5s8-1.1 8-2.5"/>',
  ),
  chip(
    '<rect x="6" y="6" width="12" height="12" rx="2"/><rect x="9.5" y="9.5" width="5" height="5" rx="1"/><path d="M9 2.5V6M15 2.5V6M9 18v3.5M15 18v3.5M2.5 9H6M2.5 15H6M18 9h3.5M18 15h3.5"/>',
  ),
  bolt('<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>'),
  activity('<path d="M3 12h4l3-8 4 16 3-8h4"/>'),
  clock('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
  history(
    '<path d="M4 12a8 8 0 1 0 2.4-5.7L4 8.6"/><path d="M4 4v4.6h4.6M12 8v4l3 2"/>',
  ),
  warning(
    '<path d="M10.3 4.2L2.6 17.5a2 2 0 0 0 1.7 3h15.4a2 2 0 0 0 1.7-3L13.7 4.2a2 2 0 0 0-3.4 0z"/><path d="M12 9.5v4M12 17h.01"/>',
  ),
  error('<circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/>'),
  info('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 7.5h.01"/>'),
  checkCircle(
    '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.7 2.7L16 9.5"/>',
  ),
  download(
    '<path d="M12 4v11M7.5 10.5L12 15l4.5-4.5"/><path d="M4 16v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>',
  ),
  upload(
    '<path d="M12 15V4M7.5 8.5L12 4l4.5 4.5"/><path d="M4 16v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>',
  ),
  arrowDown('<path d="M12 4v15M6 13l6 6 6-6"/>'),
  arrowUp('<path d="M12 20V5M6 11l6-6 6 6"/>'),
  eye(
    '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  ),
  eyeOff(
    '<path d="M3 3l18 18"/><path d="M10.6 5.1A10 10 0 0 1 12 5c5.5 0 9 5 9.5 7a11 11 0 0 1-2.6 3.6M6.6 6.6C4.3 8 2.9 10.3 2.5 12c.5 2 4 7 9.5 7a9.7 9.7 0 0 0 4.6-1.1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
  ),
  lock(
    '<rect x="5" y="11" width="14" height="10" rx="2.5"/><path d="M8 11V7.5a4 4 0 0 1 8 0V11"/>',
  ),
  key('<circle cx="8" cy="15" r="4"/><path d="M11 12l9-9M16 7l3 3"/>'),
  code('<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M14 4l-4 16"/>'),
  terminal(
    '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M7 9l3 3-3 3M12.5 15H17"/>',
  ),
  palette(
    '<path d="M12 3a9 9 0 0 0 0 18c1.4 0 2-1 2-2 0-1.5-1.2-1.8-1.2-3 0-1 .8-1.8 1.8-1.8H17a4 4 0 0 0 4-4c0-3.9-4-7.2-9-7.2z"/><path d="M7.5 11.5h.01M9.5 7.5h.01M14.5 7.5h.01"/>',
  ),
  language('<path d="M3 19L8 6l5 13M5 15h6M14.5 19l3-8 3 8M15.5 16.5h4"/>'),
  backup(
    '<path d="M7 18a4.5 4.5 0 1 1 .9-8.9A6 6 0 0 1 19.5 11 3.5 3.5 0 0 1 18.5 18z"/><path d="M12 15v-5M9.5 12l2.5-2.5 2.5 2.5"/>',
  ),
  bug(
    '<rect x="7" y="7" width="10" height="13" rx="5"/><path d="M9 4.5l1.5 2.5M15 4.5L13.5 7M3 12h4M17 12h4M4 18l3-1.5M20 18l-3-1.5M4 7l3 2M20 7l-3 2"/>',
  );

  /// The SVG elements of the icon on the 24 grid.
  final String svg;

  const IskraIcons(this.svg);
}

/// One Iskra icon, drawn from its SVG paths in the current icon colour.
class IskraIcon extends StatelessWidget {
  final IskraIcons icon;

  /// Defaults to the [IconTheme] size, 24.
  final double? size;

  /// Defaults to the [IconTheme] colour.
  final Color? color;

  /// Stroke width on the 24 grid; scales with [size].
  final double strokeWidth;

  /// Read by screen readers; leave null when a label is next to the icon.
  final String? semanticLabel;

  const IskraIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    final paintColor = color ?? theme.color ?? const Color(0xFF000000);
    final painted = SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _IskraIconPainter(
          shapes: IskraIconGeometry.of(icon),
          color: paintColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

/// A parsed icon element: an outline, filled when the SVG says so.
@immutable
class IskraIconShape {
  final Path path;
  final bool filled;

  const IskraIconShape(this.path, {this.filled = false});
}

/// Parses and caches the geometry of every [IskraIcons] value.
abstract final class IskraIconGeometry {
  static final _cache = <IskraIcons, List<IskraIconShape>>{};
  static final _element = RegExp(r'<(path|circle|rect|ellipse)\s([^>]*?)/>');
  static final _attribute = RegExp(r'([a-z-]+)="([^"]*)"');

  /// The shapes of [icon] on the 24 grid.
  static List<IskraIconShape> of(IskraIcons icon) =>
      _cache.putIfAbsent(icon, () => parse(icon.svg));

  /// Parses SVG elements (`path`, `circle`, `rect`, `ellipse`).
  static List<IskraIconShape> parse(String svg) {
    final shapes = <IskraIconShape>[];
    for (final m in _element.allMatches(svg)) {
      final attrs = {
        for (final a in _attribute.allMatches(m.group(2)!))
          a.group(1)!: a.group(2)!,
      };
      double n(String key) => double.tryParse(attrs[key] ?? '') ?? 0;
      final filled = attrs['fill'] == 'currentColor';
      final path = switch (m.group(1)) {
        'circle' =>
          Path()..addOval(
            Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r')),
          ),
        'ellipse' =>
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(n('cx'), n('cy')),
              width: n('rx') * 2,
              height: n('ry') * 2,
            ),
          ),
        'rect' =>
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')),
              Radius.circular(n('rx')),
            ),
          ),
        _ => parsePathData(attrs['d'] ?? ''),
      };
      shapes.add(IskraIconShape(path, filled: filled));
    }
    return shapes;
  }

  static final _token = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?',
  );

  /// Converts SVG path data to a [Path]; supports every command the set uses
  /// (M L H V C S Q T A Z, absolute and relative).
  static Path parsePathData(String d) {
    final tokens = _token.allMatches(d).map((m) => m.group(0)!).toList();
    final path = Path();
    var i = 0;
    var cmd = '';
    var cur = Offset.zero;
    var start = Offset.zero;
    Offset? lastCtrl;
    var prevCmd = '';

    bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
    double next() => double.parse(tokens[i++]);

    while (i < tokens.length) {
      if (isCmd(tokens[i])) {
        cmd = tokens[i++];
      } else if (cmd == 'M') {
        cmd = 'L';
      } else if (cmd == 'm') {
        cmd = 'l';
      }
      final rel = cmd == cmd.toLowerCase();
      Offset pt(double x, double y) => rel ? cur + Offset(x, y) : Offset(x, y);
      switch (cmd.toUpperCase()) {
        case 'M':
          cur = pt(next(), next());
          start = cur;
          path.moveTo(cur.dx, cur.dy);
          lastCtrl = null;
        case 'L':
          cur = pt(next(), next());
          path.lineTo(cur.dx, cur.dy);
          lastCtrl = null;
        case 'H':
          final x = next();
          cur = Offset(rel ? cur.dx + x : x, cur.dy);
          path.lineTo(cur.dx, cur.dy);
          lastCtrl = null;
        case 'V':
          final y = next();
          cur = Offset(cur.dx, rel ? cur.dy + y : y);
          path.lineTo(cur.dx, cur.dy);
          lastCtrl = null;
        case 'C':
          final c1 = pt(next(), next());
          final c2 = pt(next(), next());
          final end = pt(next(), next());
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
          lastCtrl = c2;
          cur = end;
        case 'S':
          final c1 = 'CcSs'.contains(prevCmd) && lastCtrl != null
              ? cur * 2 - lastCtrl
              : cur;
          final c2 = pt(next(), next());
          final end = pt(next(), next());
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
          lastCtrl = c2;
          cur = end;
        case 'Q':
          final c = pt(next(), next());
          final end = pt(next(), next());
          path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
          lastCtrl = c;
          cur = end;
        case 'T':
          final c = 'QqTt'.contains(prevCmd) && lastCtrl != null
              ? cur * 2 - lastCtrl
              : cur;
          final end = pt(next(), next());
          path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
          lastCtrl = c;
          cur = end;
        case 'A':
          final rx = next();
          final ry = next();
          final rotation = next();
          final largeArc = next() != 0;
          final sweep = next() != 0;
          final end = pt(next(), next());
          path.arcToPoint(
            end,
            radius: Radius.elliptical(rx, ry),
            rotation: rotation,
            largeArc: largeArc,
            clockwise: sweep,
          );
          lastCtrl = null;
          cur = end;
        case 'Z':
          path.close();
          cur = start;
          lastCtrl = null;
        default:
          i++;
      }
      prevCmd = cmd;
    }
    return path;
  }
}

class _IskraIconPainter extends CustomPainter {
  final List<IskraIconShape> shapes;
  final Color color;
  final double strokeWidth;

  _IskraIconPainter({
    required this.shapes,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 24;
    canvas.save();
    canvas.scale(scale);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    for (final shape in shapes) {
      if (shape.filled) canvas.drawPath(shape.path, fill);
      canvas.drawPath(shape.path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IskraIconPainter old) =>
      old.shapes != shapes ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
