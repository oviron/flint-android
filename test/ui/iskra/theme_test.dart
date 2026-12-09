import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildIskraTheme', () {
    test('dark carries the reference tokens', () {
      final theme = buildIskraTheme(brightness: Brightness.dark);
      final t = theme.extension<IskraTokens>()!;
      expect(theme.brightness, Brightness.dark);
      expect(t.bg, const Color(0xFF171A20));
      expect(t.surface, const Color(0xFF20242B));
      expect(t.accent, const Color(0xFFFF9A69));
      expect(t.onAccent, const Color(0xFF2A1408));
      expect(theme.scaffoldBackgroundColor, t.bg);
      expect(theme.colorScheme.primary, t.accent);
      expect(theme.colorScheme.error, t.danger);
    });

    test('pure black drops the background to black', () {
      final theme = buildIskraTheme(
        brightness: Brightness.dark,
        pureBlack: true,
      );
      final t = theme.extension<IskraTokens>()!;
      expect(t.bg, const Color(0xFF000000));
      expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(theme.colorScheme.surface, const Color(0xFF000000));
    });

    test('pure black does not touch light', () {
      final plain = buildIskraTheme(brightness: Brightness.light);
      final black = buildIskraTheme(
        brightness: Brightness.light,
        pureBlack: true,
      );
      expect(
        black.extension<IskraTokens>()!.bg,
        plain.extension<IskraTokens>()!.bg,
      );
    });

    test('light keeps every text role at 4.5:1 on every surface', () {
      final t = buildIskraTheme(
        brightness: Brightness.light,
      ).extension<IskraTokens>()!;
      expect(t.brightness, Brightness.light);
      for (final bg in [t.bg, t.surface, t.raised]) {
        for (final fg in [
          t.text,
          t.text2,
          t.text3,
          t.accentText,
          t.ok,
          t.warn,
          t.danger,
          t.info,
        ]) {
          expect(
            iskraContrast(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: '$fg on $bg',
          );
        }
      }
    });

    test('dark keeps secondary text at 4.5:1 on surfaces', () {
      final t = IskraTokens.dark();
      for (final bg in [t.bg, t.surface, t.raised]) {
        expect(iskraContrast(t.text2, bg), greaterThanOrEqualTo(4.5));
        expect(iskraContrast(t.text3, bg), greaterThanOrEqualTo(4.5));
        expect(iskraContrast(t.accentText, bg), greaterThanOrEqualTo(4.5));
      }
    });

    test('a custom accent gets readable ink and text', () {
      for (final accent in const [
        Color(0xFF795548),
        Color(0xFF03A9F4),
        Color(0xFFFFFF00),
        Color(0xFF665390),
      ]) {
        for (final brightness in Brightness.values) {
          final t = buildIskraTheme(
            brightness: brightness,
            accent: accent,
          ).extension<IskraTokens>()!;
          expect(t.accent, accent);
          expect(
            iskraContrast(t.onAccent, t.accent),
            greaterThanOrEqualTo(4.5),
            reason: 'ink on $accent',
          );
          expect(
            iskraContrast(t.accentText, t.surface),
            greaterThanOrEqualTo(4.5),
            reason: '$accent as text, $brightness',
          );
        }
      }
    });

    test('the type scale uses the bundled fonts and sets the weight axis', () {
      expect(IskraType.display.fontFamily, IskraFonts.display);
      expect(IskraType.display.fontSize, 34);
      expect(IskraType.titleL.fontSize, 26);
      expect(IskraType.title.fontSize, 20);
      expect(IskraType.titleS.fontSize, 16);
      expect(IskraType.body.fontFamily, IskraFonts.body);
      expect(
        [
          IskraType.bodyL,
          IskraType.body,
          IskraType.bodyS,
          IskraType.caption,
          IskraType.label,
        ].map((s) => s.fontSize),
        [16, 15, 14, 13, 12],
      );
      expect(IskraType.mono.fontFamily, IskraFonts.mono);
      final bold = IskraType.body.weight(FontWeight.w700);
      expect(bold.fontWeight, FontWeight.w700);
      expect(
        bold.fontVariations!.where((v) => v.axis == 'wght').single.value,
        700,
      );
    });

    test('the Material text theme has nothing under 12', () {
      final theme = buildIskraTheme(brightness: Brightness.dark).textTheme;
      for (final style in [
        theme.labelSmall,
        theme.labelMedium,
        theme.bodySmall,
        theme.bodyMedium,
      ]) {
        expect(style!.fontSize, greaterThanOrEqualTo(12));
      }
    });
  });

  group('IskraIcons', () {
    test('every icon parses to shapes inside the 24 grid', () {
      for (final icon in IskraIcons.values) {
        final shapes = IskraIconGeometry.of(icon);
        expect(shapes, isNotEmpty, reason: icon.name);
        for (final shape in shapes) {
          // getBounds counts curve control points; walk the outline instead.
          for (final metric in shape.path.computeMetrics()) {
            for (var d = 0.0; d <= metric.length; d += 0.25) {
              final p = metric.getTangentForOffset(d)!.position;
              expect(p.dx, inInclusiveRange(0, 24), reason: icon.name);
              expect(p.dy, inInclusiveRange(0, 24), reason: icon.name);
            }
          }
        }
      }
    });

    test('relative commands, arcs and implicit repeats are followed', () {
      final path = IskraIconGeometry.parsePathData(
        'M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6z',
      );
      final b = path.getBounds();
      expect(b.left, closeTo(4, 0.01));
      expect(b.right, closeTo(20, 0.01));
      expect(b.top, closeTo(3, 0.01));
      expect(b.bottom, closeTo(21, 0.5));

      final arc = IskraIconGeometry.parsePathData('M3 12a9 9 0 0 1 18 0');
      expect(arc.getBounds().top, closeTo(3, 0.01));
    });

    test('filled elements are marked', () {
      final more = IskraIconGeometry.of(IskraIcons.more);
      expect(more.every((s) => s.filled), isTrue);
      expect(
        IskraIconGeometry.of(IskraIcons.power).any((s) => s.filled),
        isFalse,
      );
    });
  });
}
