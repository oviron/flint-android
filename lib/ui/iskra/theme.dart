import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'typography.dart';

/// The app theme in the Iskra language. Material components already look
/// like Iskra; the tokens ride along as an [IskraTokens] extension.
///
/// [accent] defaults to coral; [pureBlack] applies to dark only.
ThemeData buildIskraTheme({
  required Brightness brightness,
  Color? accent,
  bool pureBlack = false,
}) {
  final t = IskraTokens.of(
    brightness: brightness,
    accent: accent,
    pureBlack: pureBlack,
  );
  final scheme = iskraColorScheme(t);
  final textTheme = buildIskraTextTheme(text: t.text, text2: t.text2);
  const stadium = StadiumBorder();
  WidgetStateProperty<T> states<T>(T Function(Set<WidgetState>) f) =>
      WidgetStateProperty.resolveWith(f);
  final buttonText = IskraType.body.weight(FontWeight.w600);
  final overlay = states<Color?>(
    (s) => s.contains(WidgetState.pressed)
        ? t.text.withValues(alpha: 0.10)
        : s.contains(WidgetState.hovered) || s.contains(WidgetState.focused)
        ? t.text.withValues(alpha: 0.06)
        : null,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: IskraFonts.body,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    scaffoldBackgroundColor: t.bg,
    canvasColor: t.bg,
    cardColor: t.surface,
    dividerColor: t.line,
    disabledColor: t.text3,
    hintColor: t.text3,
    splashFactory: InkRipple.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: t.text.withValues(alpha: 0.08),
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: [t],
    iconTheme: IconThemeData(color: t.text, size: 24),
    primaryIconTheme: IconThemeData(color: t.onAccent, size: 24),
    navigationBarTheme: NavigationBarThemeData(
      height: IskraSize.appBarRoot,
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      indicatorColor: t.raised,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: states(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? t.accentText : t.text2,
        ),
      ),
      labelTextStyle: states(
        (s) => s.contains(WidgetState.selected)
            ? IskraType.label
                  .copyWith(letterSpacing: 0, color: t.text)
                  .weight(FontWeight.w600)
            : IskraType.label
                  .copyWith(letterSpacing: 0, color: t.text2)
                  .weight(FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: states(
          (s) => s.contains(WidgetState.disabled) ? t.text3 : t.accentText,
        ),
        overlayColor: overlay,
        minimumSize: const WidgetStatePropertyAll(Size(48, IskraSize.touch)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16),
        ),
        shape: const WidgetStatePropertyAll(stadium),
        textStyle: WidgetStatePropertyAll(buttonText),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: IskraType.bodyS.copyWith(color: t.text2),
      floatingLabelStyle: IskraType.label.copyWith(
        color: t.text2,
        letterSpacing: 0,
      ),
      hintStyle: IskraType.body.copyWith(color: t.text3),
      helperStyle: IskraType.caption.copyWith(color: t.text2),
      errorStyle: IskraType.caption.copyWith(color: t.danger),
      prefixIconColor: t.text2,
      suffixIconColor: t.text2,
      border: _field(t.line, 1),
      enabledBorder: _field(t.line, 1),
      disabledBorder: _field(t.line, 1),
      focusedBorder: _field(t.accent, 2),
      errorBorder: _field(t.danger, 2),
      focusedErrorBorder: _field(t.danger, 2),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.accent,
      selectionColor: t.accent.withValues(alpha: 0.32),
      selectionHandleColor: t.accent,
    ),
    // The sheet draws its own frame (`IskraSheet`), so Material's is empty.
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: t.scrim,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: t.scrim,
      elevation: 8,
      shadowColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.line),
        borderRadius: IskraRadius.all(IskraRadius.xl),
      ),
      titleTextStyle: IskraType.title.copyWith(color: t.text),
      contentTextStyle: IskraType.bodyS.copyWith(color: t.text2),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.overlay,
      contentTextStyle: IskraType.bodyS
          .weight(FontWeight.w500)
          .copyWith(color: t.text),
      actionTextColor: t.accentText,
      closeIconColor: t.text2,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: IskraRadius.all(IskraRadius.m),
      ),
    ),
    dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.accent,
      linearTrackColor: t.raised,
      circularTrackColor: Colors.transparent,
      refreshBackgroundColor: t.surface,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: t.overlay,
        borderRadius: IskraRadius.all(IskraRadius.s),
      ),
      textStyle: IskraType.caption.copyWith(color: t.text),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: t.accent,
      inactiveTrackColor: t.raised,
      thumbColor: t.accent,
      overlayColor: t.accentSoft,
      valueIndicatorColor: t.overlay,
      valueIndicatorTextStyle: IskraType.bodyS.copyWith(color: t.text),
    ),
  );
}

OutlineInputBorder _field(Color color, double width) => OutlineInputBorder(
  borderRadius: IskraRadius.all(IskraRadius.m),
  borderSide: BorderSide(color: color, width: width),
);

/// The Material colour scheme every Iskra role maps onto, so Material
/// widgets and screens not yet rebuilt pick up the same palette.
ColorScheme iskraColorScheme(IskraTokens t) {
  Color over(Color top) => Color.alphaBlend(top, t.surface);
  return ColorScheme(
    brightness: t.brightness,
    primary: t.isDark ? t.accent : t.accentText,
    onPrimary: t.isDark ? t.onAccent : iskraInkOn(t.accentText),
    primaryContainer: over(t.accentSoft),
    onPrimaryContainer: t.text,
    primaryFixed: t.accent,
    onPrimaryFixed: t.onAccent,
    secondary: t.text2,
    onSecondary: t.bg,
    secondaryContainer: t.raised,
    onSecondaryContainer: t.text,
    tertiary: t.info,
    onTertiary: t.bg,
    tertiaryContainer: over(t.infoSoft),
    onTertiaryContainer: t.text,
    error: t.danger,
    onError: t.onDanger,
    errorContainer: over(t.dangerSoft),
    onErrorContainer: t.text,
    surface: t.bg,
    onSurface: t.text,
    onSurfaceVariant: t.text2,
    surfaceDim: t.bg,
    surfaceBright: t.raised,
    surfaceContainerLowest: t.bg,
    surfaceContainerLow: t.surface,
    surfaceContainer: t.surface,
    surfaceContainerHigh: t.raised,
    surfaceContainerHighest: t.overlay,
    outline: t.control,
    outlineVariant: t.line,
    shadow: Colors.black,
    scrim: t.scrim,
    inverseSurface: t.text,
    onInverseSurface: t.bg,
    inversePrimary: t.accent,
    surfaceTint: Colors.transparent,
  );
}
