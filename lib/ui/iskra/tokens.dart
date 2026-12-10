import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The default Iskra accent (coral).
const kIskraDefaultAccent = Color(0xFFFF9A69);

/// Ink drawn on the default accent.
const _kDefaultOnAccent = Color(0xFF2A1408);

/// Every colour role of the Iskra design system, for one brightness.
///
/// Dark is the reference (`sys.css`); light keeps the same roles with values
/// that hold 4.5:1 for text on every surface. Read it with `context.iskra`.
@immutable
class IskraTokens extends ThemeExtension<IskraTokens> {
  final Brightness brightness;

  final Color bg;
  final Color surface;
  final Color raised;
  final Color overlay;
  final Color surfaceSel;
  final Color warm;
  final Color warmLine;
  final Color line;
  final Color lineStrong;
  final Color control;

  final Color text;
  final Color text2;
  final Color text3;

  /// The accent as a fill (buttons, power, switches).
  final Color accent;

  /// Ink on [accent].
  final Color onAccent;

  /// The accent as text or icon on a surface; equals [accent] when that
  /// already reads at 4.5:1.
  final Color accentText;
  final Color accentSoft;
  final Color accentLine;

  final Color ok;
  final Color okSoft;
  final Color warn;
  final Color warnSoft;
  final Color warnLine;
  final Color danger;
  final Color onDanger;
  final Color dangerSoft;
  final Color dangerLine;
  final Color info;
  final Color infoSoft;

  final Color scrim;
  final Color shimmer;

  final Color tokKey;
  final Color tokStr;
  final Color tokNum;
  final Color tokBool;
  final Color tokPunct;

  /// Toasts and the FAB.
  final List<BoxShadow> e1;

  /// Menus and the apply bar.
  final List<BoxShadow> e2;

  /// Sheets and dialogs.
  final List<BoxShadow> e3;

  const IskraTokens({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.raised,
    required this.overlay,
    required this.surfaceSel,
    required this.warm,
    required this.warmLine,
    required this.line,
    required this.lineStrong,
    required this.control,
    required this.text,
    required this.text2,
    required this.text3,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accentSoft,
    required this.accentLine,
    required this.ok,
    required this.okSoft,
    required this.warn,
    required this.warnSoft,
    required this.warnLine,
    required this.danger,
    required this.onDanger,
    required this.dangerSoft,
    required this.dangerLine,
    required this.info,
    required this.infoSoft,
    required this.scrim,
    required this.shimmer,
    required this.tokKey,
    required this.tokStr,
    required this.tokNum,
    required this.tokBool,
    required this.tokPunct,
    required this.e1,
    required this.e2,
    required this.e3,
  });

  /// The reference palette; [pureBlack] drops the background to #000.
  factory IskraTokens.dark({
    Color accent = kIskraDefaultAccent,
    bool pureBlack = false,
  }) {
    final bg = pureBlack ? const Color(0xFF000000) : const Color(0xFF171A20);
    final surface = pureBlack
        ? const Color(0xFF121419)
        : const Color(0xFF20242B);
    final raised = pureBlack
        ? const Color(0xFF1D2027)
        : const Color(0xFF2A2F38);
    // Accent text must read on the lightest surface it sits on.
    final accents = _AccentSet.resolve(accent, raised);
    return IskraTokens(
      brightness: Brightness.dark,
      bg: bg,
      surface: surface,
      raised: raised,
      overlay: pureBlack ? const Color(0xFF2A2F38) : const Color(0xFF3A404B),
      surfaceSel: pureBlack ? const Color(0xFF191C22) : const Color(0xFF262A31),
      warm: pureBlack ? const Color(0xFF241D1A) : const Color(0xFF2E2622),
      warmLine: const Color(0xFF4A3A33),
      line: pureBlack ? const Color(0xFF2A2F37) : const Color(0xFF343A44),
      lineStrong: const Color(0xFF4A515D),
      control: const Color(0xFF6A717D),
      text: const Color(0xFFF4F1ED),
      text2: const Color(0xFFB9BEC8),
      text3: const Color(0xFF9AA1AD),
      accent: accents.fill,
      onAccent: accents.ink,
      accentText: accents.text,
      accentSoft: accents.fill.withValues(alpha: 0.14),
      accentLine: accents.fill.withValues(alpha: 0.45),
      ok: const Color(0xFF6FD39B),
      okSoft: const Color(0x246FD39B),
      warn: const Color(0xFFF2C35B),
      warnSoft: const Color(0x1AF2C35B),
      warnLine: const Color(0x66F2C35B),
      danger: const Color(0xFFFF8F84),
      onDanger: const Color(0xFF2B0D0A),
      dangerSoft: const Color(0x1FFF8F84),
      dangerLine: const Color(0x73FF8F84),
      info: const Color(0xFF9DBBFF),
      infoSoft: const Color(0x1F9DBBFF),
      scrim: const Color(0xA308090C),
      shimmer: pureBlack ? const Color(0xFF262A31) : const Color(0xFF323843),
      tokKey: const Color(0xFFF4C7AE),
      tokStr: const Color(0xFF8FD9AE),
      tokNum: accents.text,
      tokBool: const Color(0xFF9DBBFF),
      tokPunct: const Color(0xFF9AA1AD),
      e1: const [
        BoxShadow(
          color: Color(0x59000000),
          offset: Offset(0, 10),
          blurRadius: 30,
        ),
      ],
      e2: const [
        BoxShadow(
          color: Color(0x80000000),
          offset: Offset(0, 18),
          blurRadius: 48,
        ),
      ],
      e3: const [
        BoxShadow(
          color: Color(0x8C000000),
          offset: Offset(0, 24),
          blurRadius: 64,
        ),
      ],
    );
  }

  /// The light counterpart: the same roles, text at 4.5:1 or more.
  factory IskraTokens.light({Color accent = kIskraDefaultAccent}) {
    const raised = Color(0xFFF0EDE9);
    // Accent text must read on the darkest surface it sits on.
    final accents = _AccentSet.resolve(accent, raised);
    return IskraTokens(
      brightness: Brightness.light,
      bg: const Color(0xFFF5F3F0),
      surface: const Color(0xFFFFFFFF),
      raised: raised,
      overlay: const Color(0xFFE6E2DD),
      surfaceSel: const Color(0xFFFFF6F1),
      warm: const Color(0xFFFDF0E9),
      warmLine: const Color(0xFFF0CDB9),
      line: const Color(0xFFE3DFDA),
      lineStrong: const Color(0xFFCBC5BE),
      control: const Color(0xFF7D776F),
      text: const Color(0xFF191B20),
      text2: const Color(0xFF4A505B),
      text3: const Color(0xFF5E6470),
      accent: accents.fill,
      onAccent: accents.ink,
      accentText: accents.text,
      accentSoft: accents.fill.withValues(alpha: 0.16),
      accentLine: accents.text.withValues(alpha: 0.55),
      ok: const Color(0xFF136B41),
      okSoft: const Color(0x1F136B41),
      warn: const Color(0xFF8A5C00),
      warnSoft: const Color(0x1A8A5C00),
      warnLine: const Color(0x668A5C00),
      danger: const Color(0xFFB3261E),
      onDanger: const Color(0xFFFFFFFF),
      dangerSoft: const Color(0x1AB3261E),
      dangerLine: const Color(0x73B3261E),
      info: const Color(0xFF2F59B5),
      infoSoft: const Color(0x1A2F59B5),
      scrim: const Color(0x6614141A),
      shimmer: const Color(0xFFE6E2DD),
      tokKey: const Color(0xFF9A3F12),
      tokStr: const Color(0xFF136B41),
      tokNum: accents.text,
      tokBool: const Color(0xFF2F59B5),
      tokPunct: const Color(0xFF5E6470),
      e1: const [
        BoxShadow(
          color: Color(0x1F14141A),
          offset: Offset(0, 8),
          blurRadius: 24,
        ),
      ],
      e2: const [
        BoxShadow(
          color: Color(0x2914141A),
          offset: Offset(0, 14),
          blurRadius: 40,
        ),
      ],
      e3: const [
        BoxShadow(
          color: Color(0x3314141A),
          offset: Offset(0, 20),
          blurRadius: 56,
        ),
      ],
    );
  }

  /// Picks the palette for [brightness].
  factory IskraTokens.of({
    required Brightness brightness,
    Color? accent,
    bool pureBlack = false,
  }) {
    final value = accent ?? kIskraDefaultAccent;
    return brightness == Brightness.dark
        ? IskraTokens.dark(accent: value, pureBlack: pureBlack)
        : IskraTokens.light(accent: value);
  }

  bool get isDark => brightness == Brightness.dark;

  @override
  IskraTokens copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? raised,
    Color? overlay,
    Color? surfaceSel,
    Color? warm,
    Color? warmLine,
    Color? line,
    Color? lineStrong,
    Color? control,
    Color? text,
    Color? text2,
    Color? text3,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? accentSoft,
    Color? accentLine,
    Color? ok,
    Color? okSoft,
    Color? warn,
    Color? warnSoft,
    Color? warnLine,
    Color? danger,
    Color? onDanger,
    Color? dangerSoft,
    Color? dangerLine,
    Color? info,
    Color? infoSoft,
    Color? scrim,
    Color? shimmer,
    Color? tokKey,
    Color? tokStr,
    Color? tokNum,
    Color? tokBool,
    Color? tokPunct,
    List<BoxShadow>? e1,
    List<BoxShadow>? e2,
    List<BoxShadow>? e3,
  }) {
    return IskraTokens(
      brightness: brightness ?? this.brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      overlay: overlay ?? this.overlay,
      surfaceSel: surfaceSel ?? this.surfaceSel,
      warm: warm ?? this.warm,
      warmLine: warmLine ?? this.warmLine,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      control: control ?? this.control,
      text: text ?? this.text,
      text2: text2 ?? this.text2,
      text3: text3 ?? this.text3,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      accentLine: accentLine ?? this.accentLine,
      ok: ok ?? this.ok,
      okSoft: okSoft ?? this.okSoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      warnLine: warnLine ?? this.warnLine,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      dangerLine: dangerLine ?? this.dangerLine,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      scrim: scrim ?? this.scrim,
      shimmer: shimmer ?? this.shimmer,
      tokKey: tokKey ?? this.tokKey,
      tokStr: tokStr ?? this.tokStr,
      tokNum: tokNum ?? this.tokNum,
      tokBool: tokBool ?? this.tokBool,
      tokPunct: tokPunct ?? this.tokPunct,
      e1: e1 ?? this.e1,
      e2: e2 ?? this.e2,
      e3: e3 ?? this.e3,
    );
  }

  @override
  IskraTokens lerp(ThemeExtension<IskraTokens>? other, double t) {
    if (other is! IskraTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    List<BoxShadow> s(List<BoxShadow> a, List<BoxShadow> b) =>
        BoxShadow.lerpList(a, b, t) ?? b;
    return IskraTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      raised: c(raised, other.raised),
      overlay: c(overlay, other.overlay),
      surfaceSel: c(surfaceSel, other.surfaceSel),
      warm: c(warm, other.warm),
      warmLine: c(warmLine, other.warmLine),
      line: c(line, other.line),
      lineStrong: c(lineStrong, other.lineStrong),
      control: c(control, other.control),
      text: c(text, other.text),
      text2: c(text2, other.text2),
      text3: c(text3, other.text3),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      accentText: c(accentText, other.accentText),
      accentSoft: c(accentSoft, other.accentSoft),
      accentLine: c(accentLine, other.accentLine),
      ok: c(ok, other.ok),
      okSoft: c(okSoft, other.okSoft),
      warn: c(warn, other.warn),
      warnSoft: c(warnSoft, other.warnSoft),
      warnLine: c(warnLine, other.warnLine),
      danger: c(danger, other.danger),
      onDanger: c(onDanger, other.onDanger),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      dangerLine: c(dangerLine, other.dangerLine),
      info: c(info, other.info),
      infoSoft: c(infoSoft, other.infoSoft),
      scrim: c(scrim, other.scrim),
      shimmer: c(shimmer, other.shimmer),
      tokKey: c(tokKey, other.tokKey),
      tokStr: c(tokStr, other.tokStr),
      tokNum: c(tokNum, other.tokNum),
      tokBool: c(tokBool, other.tokBool),
      tokPunct: c(tokPunct, other.tokPunct),
      e1: s(e1, other.e1),
      e2: s(e2, other.e2),
      e3: s(e3, other.e3),
    );
  }
}

/// WCAG contrast ratio of two opaque colours, 1..21.
double iskraContrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The ink that reads best on [fill]: a dark shade of its own hue, or white.
Color iskraInkOn(Color fill) {
  if (fill.toARGB32() == kIskraDefaultAccent.toARGB32()) {
    return _kDefaultOnAccent;
  }
  final hsl = HSLColor.fromColor(fill);
  final dark = hsl
      .withSaturation(math.min(hsl.saturation, 0.7))
      .withLightness(0.09)
      .toColor();
  const light = Color(0xFFFFFFFF);
  return iskraContrast(dark, fill) >= iskraContrast(light, fill) ? dark : light;
}

/// [color] moved in lightness until it reads at [ratio] on [background].
Color iskraReadableOn(Color color, Color background, {double ratio = 4.5}) {
  if (iskraContrast(color, background) >= ratio) return color;
  final lighten = background.computeLuminance() < 0.5;
  var hsl = HSLColor.fromColor(color);
  for (var i = 0; i < 50; i++) {
    final next = lighten
        ? math.min(1.0, hsl.lightness + 0.02)
        : math.max(0.0, hsl.lightness - 0.02);
    hsl = hsl.withLightness(next);
    final candidate = hsl.toColor();
    if (iskraContrast(candidate, background) >= ratio) return candidate;
  }
  return lighten ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
}

class _AccentSet {
  final Color fill;
  final Color ink;
  final Color text;

  const _AccentSet(this.fill, this.ink, this.text);

  factory _AccentSet.resolve(Color accent, Color background) {
    final fill = accent.withValues(alpha: 1);
    return _AccentSet(
      fill,
      iskraInkOn(fill),
      iskraReadableOn(fill, background),
    );
  }
}

/// The spacing scale (`--s-*`): steps of 4, and the half steps between the
/// smaller ones.
abstract final class IskraSpace {
  static const double s0_5 = 2;
  static const double s1 = 4;
  static const double s1_5 = 6;
  static const double s2 = 8;
  static const double s2_5 = 10;
  static const double s3 = 12;
  static const double s3_5 = 14;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
  static const double s20 = 80;

  /// Side padding of a screen.
  static const double pageX = 20;

  /// Inner padding of a card.
  static const double card = 16;
}

/// Corner radii (`--r-*`).
abstract final class IskraRadius {
  /// Checkbox.
  static const double xs = 6;

  /// Icon plate, code block.
  static const double s = 12;

  /// Field, menu item, plate.
  static const double m = 16;

  /// Card, tile, menu, event.
  static const double l = 24;

  /// Sheet, dialog, hero.
  static const double xl = 28;

  /// Empty-state art plate.
  static const double art = 36;

  /// The sheet's drag handle, 4 px tall.
  static const double handle = 2;

  /// Fully rounded ends.
  static const double pill = 999;

  static BorderRadius all(double r) => BorderRadius.all(Radius.circular(r));
}

/// Fixed heights (`--h-*`).
abstract final class IskraSize {
  /// The smallest touch target, and the height of a control.
  static const double touch = 48;
  static const double controlLg = 56;
  static const double chip = 40;
  static const double row = 56;
  static const double appBar = 64;

  /// A root page's bar, and the bottom navigation bar.
  static const double appBarRoot = 68;

  /// Space under scrolling content, so its end clears the floating button.
  static const double fabClearance = 96;
}

/// Motion (`--m-*`).
abstract final class IskraMotion {
  static const fast = Duration(milliseconds: 120);
  static const std = Duration(milliseconds: 200);

  /// One turn of the busy spinner.
  static const spin = Duration(milliseconds: 1200);

  /// One sweep of the skeleton shimmer.
  static const shimmer = Duration(milliseconds: 1400);

  /// One pulse of the power button's ring.
  static const ring = Duration(milliseconds: 1100);
  static const ease = Cubic(0.2, 0, 0, 1);

  /// Whether the platform asks to cut animations.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Latency thresholds shared by every latency surface.
abstract final class IskraLatencyScale {
  static const int good = 300;
  static const int mid = 800;

  /// Colour for a measured [ms]; timeouts and slow values are [IskraTokens.danger].
  static Color color(IskraTokens t, int ms) {
    if (ms <= 0) return t.danger;
    if (ms < good) return t.ok;
    if (ms < mid) return t.warn;
    return t.danger;
  }
}

/// `context.iskra` reads the tokens of the nearest theme, falling back to the
/// dark reference when the theme has none.
extension IskraContext on BuildContext {
  IskraTokens get iskra =>
      Theme.of(this).extension<IskraTokens>() ??
      IskraTokens.of(brightness: Theme.of(this).brightness);
}
