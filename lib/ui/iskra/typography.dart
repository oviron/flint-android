import 'package:material_ui/material_ui.dart';

/// Font families bundled in `assets/fonts`.
abstract final class IskraFonts {
  /// Display and numbers: Unbounded (variable, `wght`).
  static const display = 'Unbounded';

  /// Body text: Inter (variable, `opsz` and `wght`).
  static const body = 'Inter';

  /// Code and addresses.
  static const mono = 'JetBrainsMono';

  /// Flags and emoji drawn the same on every device.
  static const emoji = 'Twemoji';
}

/// The Iskra type scale (`--fs-*`, `--lh-*`). Styles carry no colour; the
/// theme or the component sets it. Weights are applied through the `wght`
/// axis, so they render on the variable fonts.
abstract final class IskraType {
  /// Unbounded 34/40, the biggest number or word on a screen.
  static final display = _display(34, 40, -0.02);

  /// Unbounded 26/32: root app bar and large titles.
  static final titleL = _display(26, 32, -0.02);

  /// Unbounded 20/26: app bar, sheet and dialog titles.
  static final title = _display(20, 26, -0.01);

  /// Unbounded 16/22: group names and card titles.
  static final titleS = _display(16, 22, -0.01);

  /// Inter 14 semibold with tabular figures: latency.
  static final latency = _body(
    14,
    14,
    FontWeight.w600,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Inter 16/22 medium: row titles.
  static final bodyL = _body(16, 22, FontWeight.w500);

  /// Inter 17/24 medium: what is typed into a field, and a card's name. Keeps
  /// the optical size of [body].
  static final lead = body
      .weight(FontWeight.w500)
      .copyWith(fontSize: 17, height: 24 / 17);

  /// Inter 16/22 regular: Material's `bodyLarge`.
  static final bodyM = body.copyWith(fontSize: 16, height: 22 / 16);

  /// Inter 15/21: running text.
  static final body = _body(15, 21, FontWeight.w400);

  /// Inter 14/20: secondary text and pills.
  static final bodyS = _body(14, 20, FontWeight.w400);

  /// Inter 13/18: subtitles, hints and helpers.
  static final caption = _body(13, 18, FontWeight.w400);

  /// Inter 12/16 semibold, spaced; upper-case it with [upper].
  static final label = _body(
    12,
    16,
    FontWeight.w600,
  ).copyWith(letterSpacing: 12 * 0.08);

  /// JetBrains Mono 14/20.
  static const mono = TextStyle(
    fontFamily: IskraFonts.mono,
    fontSize: 14,
    height: 20 / 14,
  );

  /// JetBrains Mono 13/20, code blocks.
  static const monoS = TextStyle(
    fontFamily: IskraFonts.mono,
    fontSize: 13,
    height: 20 / 13,
  );

  /// JetBrains Mono 16/24: what is typed into a field of addresses.
  static const monoL = TextStyle(
    fontFamily: IskraFonts.mono,
    fontSize: 16,
    height: 24 / 16,
  );

  /// Unbounded 28/34 medium, tabular: the running timer.
  static final timer = display.copyWith(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w500,
    fontVariations: const [FontVariation('wght', 500)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// A flag in a list row, 18 on a line of its own height.
  static const flag = TextStyle(
    fontFamily: IskraFonts.emoji,
    fontSize: 18,
    height: 1,
  );

  /// A flag on a card's plate.
  static const flagL = TextStyle(
    fontFamily: IskraFonts.emoji,
    fontSize: 24,
    height: 1,
  );

  /// Section headers are written in capitals.
  static String upper(String text) => text.toUpperCase();

  static TextStyle _display(double size, double line, double tracking) {
    return TextStyle(
      fontFamily: IskraFonts.display,
      fontSize: size,
      height: line / size,
      letterSpacing: size * tracking,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      fontFamilyFallback: const [IskraFonts.body],
    );
  }

  static TextStyle _body(double size, double line, FontWeight weight) {
    return TextStyle(
      fontFamily: IskraFonts.body,
      fontSize: size,
      height: line / size,
      // Unset, it would take Material's own spacing from the text around.
      letterSpacing: 0,
      fontWeight: weight,
      fontVariations: _bodyAxes(size, weight),
    );
  }

  static List<FontVariation> _bodyAxes(double size, FontWeight weight) => [
    FontVariation('wght', weight.value.toDouble()),
    FontVariation('opsz', size.clamp(14, 32).toDouble()),
  ];
}

/// Changing the weight of an Iskra style keeps the variable axes in step.
extension IskraTextStyle on TextStyle {
  /// This style at [weight], with the `wght` axis set to match.
  TextStyle weight(FontWeight weight) {
    final axes = [
      for (final v in fontVariations ?? const <FontVariation>[])
        if (v.axis != 'wght') v,
      FontVariation('wght', weight.value.toDouble()),
    ];
    return copyWith(fontWeight: weight, fontVariations: axes);
  }
}

/// The Material text theme drawn from the Iskra scale, for Material widgets
/// and screens not yet rebuilt. Nothing is smaller than 12.
TextTheme buildIskraTextTheme({required Color text, required Color text2}) {
  TextStyle c(TextStyle s, [Color? color]) => s.copyWith(color: color ?? text);
  return TextTheme(
    displayLarge: c(IskraType.display),
    displayMedium: c(IskraType.titleL),
    displaySmall: c(IskraType.title),
    headlineLarge: c(IskraType.titleL),
    headlineMedium: c(IskraType.title),
    headlineSmall: c(IskraType.title),
    titleLarge: c(IskraType.title),
    titleMedium: c(IskraType.bodyL),
    titleSmall: c(IskraType.bodyS.weight(FontWeight.w600)),
    bodyLarge: c(IskraType.bodyM),
    bodyMedium: c(IskraType.bodyS),
    bodySmall: c(IskraType.caption, text2),
    labelLarge: c(IskraType.body.weight(FontWeight.w600)),
    labelMedium: c(IskraType.label.copyWith(letterSpacing: 0)),
    labelSmall: c(IskraType.label.copyWith(letterSpacing: 0.4)),
  );
}
