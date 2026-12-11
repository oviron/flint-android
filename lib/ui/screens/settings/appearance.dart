import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/pirate_icon.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'palette.dart';
import 'settings_view.dart';
import 'widgets.dart';

/// Back to the defaults of "Appearance". The pirate icon stays: it changes
/// the launcher, not the look of the app.
void resetAppearance(WidgetRef ref) {
  ref.read(themeSettingProvider.notifier).update((_) => defaultThemeProps);
  ref.read(appSettingProvider.notifier).update((s) => s.copyWith(locale: null));
}

/// A colour the person added; the shipped ones stay.
bool removable(int? color) =>
    color != null && !defaultPrimaryColors.contains(color);

/// What to call an accent: "blue", or "blue #1A73E8" for a colour the
/// person added, as there may be several blues.
String accentName(AppLocalizations l, int argb) {
  final name = _colorName(l, argb);
  if (!removable(argb)) return name;
  final hex = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  return '$name #${hex.toUpperCase()}';
}

String _colorName(AppLocalizations l, int argb) {
  if (argb == defaultPrimaryColor) return l.setColorCoral;
  final color = HSLColor.fromColor(Color(argb));
  if (color.lightness > 0.95) return l.setColorWhite;
  if (color.lightness < 0.06) return l.setColorBlack;
  if (color.saturation < 0.15) return l.setColorGrey;
  return switch (color.hue) {
    < 12 => l.setColorRed,
    < 45 when color.lightness < 0.45 && color.saturation < 0.75 =>
      l.setColorBrown,
    < 45 => l.setColorOrange,
    < 70 => l.setColorYellow,
    < 160 => l.setColorGreen,
    < 190 => l.setColorTeal,
    < 212 => l.setColorLightBlue,
    < 255 => l.setColorBlue,
    < 295 => l.setColorPurple,
    < 345 => l.setColorPink,
    _ => l.setColorRed,
  };
}

/// Theme, accent, screen and language on one page.
class AppearanceView extends ConsumerWidget {
  const AppearanceView({super.key});

  void _theme(WidgetRef ref, ThemeProps Function(ThemeProps) apply) =>
      ref.read(themeSettingProvider.notifier).update(apply);

  Future<void> _customColor(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final controller = ValueNotifier<Color>(context.iskra.accent);
    final picked = await showDialog<bool>(
      context: context,
      barrierColor: context.iskra.scrim,
      builder: (ctx) => IskraDialog(
        title: l.setAccentCustom,
        content: Center(
          child: SizedBox(
            width: 240,
            height: 240,
            child: Palette(controller: controller),
          ),
        ),
        actions: [
          IskraButton.text(
            label: l.actionCancel,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          IskraButton.primary(
            label: l.setAdd,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    final color = controller.value.toARGB32();
    controller.dispose();
    if (picked != true) return;
    _theme(
      ref,
      (s) => s.copyWith(
        primaryColor: color,
        primaryColors: s.primaryColors.contains(color)
            ? s.primaryColors
            : [...s.primaryColors, color],
      ),
    );
  }

  Future<void> _language(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final current = ref.read(appSettingProvider).locale;
    await showIskraSheet<void>(
      context: context,
      title: l.setLanguage,
      builder: (ctx) => IskraCardList(
        children: [
          for (final locale in [
            null,
            ...AppLocalizations.delegate.supportedLocales.map(
              (e) => e.toString(),
            ),
          ])
            IskraRow(
              title: locale == null
                  ? l.setLanguageSystem
                  : localeDisplayName(locale),
              trailing: IskraTrailing.radio(locale == current),
              onTap: () {
                ref
                    .read(appSettingProvider.notifier)
                    .update((s) => s.copyWith(locale: locale));
                Navigator.of(ctx).pop();
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final theme = ref.watch(themeSettingProvider);
    final locale = ref.watch(appSettingProvider.select((s) => s.locale));
    final pirate = ref.watch(pirateIconProvider);
    final wallpaper = theme.primaryColor == null;
    final scale = theme.textScale;
    return SettingsPage(
      title: l.setAppearance,
      onReset: () => resetAppearance(ref),
      resetText: l.setAppearanceResetText,
      children: [
        SectionHeader(l.setSectionTheme, first: true),
        IskraSegmented<ThemeMode>(
          segments: [
            for (final mode in [
              ThemeMode.system,
              ThemeMode.light,
              ThemeMode.dark,
            ])
              IskraSegment(value: mode, label: themeModeLabel(l, mode)),
          ],
          value: theme.themeMode,
          onChanged: (m) => _theme(ref, (s) => s.copyWith(themeMode: m)),
        ),
        SectionHeader(l.setSectionAccent),
        IskraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IskraRow(
                title: l.setAccentWallpaper,
                subtitle: l.setAccentWallpaperDesc,
                trailing: IskraTrailing.switcher(
                  value: wallpaper,
                  onChanged: (v) => _theme(
                    ref,
                    (s) => s.copyWith(
                      primaryColor: v
                          ? null
                          : s.primaryColors.contains(defaultPrimaryColor)
                          ? defaultPrimaryColor
                          : s.primaryColors.firstOrNull ?? defaultPrimaryColor,
                    ),
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: t.line),
              Padding(
                padding: const EdgeInsets.all(IskraSpace.card),
                child: Wrap(
                  spacing: IskraSpace.s3,
                  runSpacing: IskraSpace.s3,
                  children: [
                    for (final color in theme.primaryColors)
                      _Swatch(
                        color: Color(color),
                        label: l.setAccentColor(accentName(l, color)),
                        selected: theme.primaryColor == color,
                        onTap: () =>
                            _theme(ref, (s) => s.copyWith(primaryColor: color)),
                      ),
                    _Swatch(
                      label: l.setAccentCustom,
                      selected: false,
                      onTap: () => _customColor(context, ref),
                    ),
                  ],
                ),
              ),
              if (removable(theme.primaryColor))
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    IskraSpace.s1,
                    0,
                    IskraSpace.s1,
                    IskraSpace.s2,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IskraButton.text(
                      label: l.setAccentRemove,
                      icon: IskraIcons.trash,
                      onPressed: () => _theme(
                        ref,
                        (s) => s.copyWith(
                          primaryColor: defaultPrimaryColor,
                          primaryColors: [
                            for (final c in s.primaryColors)
                              if (c != s.primaryColor) c,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SectionHeader(l.setSectionScreen),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setPureBlack,
              subtitle: l.setPureBlackDesc,
              trailing: IskraTrailing.switcher(
                value: theme.pureBlack,
                onChanged: (v) => _theme(ref, (s) => s.copyWith(pureBlack: v)),
              ),
            ),
            IskraRow(
              title: l.setTextScale,
              subtitle: scale.enable
                  ? l.setTextScaleValue((scale.scale * 100).round())
                  : l.setTextScaleSystem,
              trailing: IskraTrailing.switcher(
                value: scale.enable,
                onChanged: (v) =>
                    _theme(ref, (s) => s.copyWith.textScale(enable: v)),
              ),
            ),
            if (scale.enable)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  IskraSpace.s2,
                  0,
                  IskraSpace.s2,
                  IskraSpace.s2,
                ),
                child: Slider(
                  min: minTextScale,
                  max: maxTextScale,
                  divisions: ((maxTextScale - minTextScale) * 20).round(),
                  value: scale.scale.clamp(minTextScale, maxTextScale),
                  label: '${(scale.scale * 100).round()} %',
                  onChanged: (v) =>
                      _theme(ref, (s) => s.copyWith.textScale(scale: v)),
                ),
              ),
            IskraRow(
              title: l.setPirateIcon,
              subtitle: l.setPirateIconDesc,
              enabled: pirate != null,
              trailing: IskraTrailing.switcher(
                value: pirate ?? false,
                onChanged: pirate == null
                    ? null
                    : (v) =>
                          ref.read(pirateIconProvider.notifier).setEnabled(v),
              ),
            ),
            IskraRow(
              title: l.setLanguage,
              trailing: IskraTrailing.value(
                locale == null
                    ? l.setLanguageSystem
                    : localeDisplayName(locale),
              ),
              onTap: () => _language(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}

/// A round accent sample; without [color] it is the dashed "Custom colour".
class _Swatch extends StatelessWidget {
  final Color? color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({
    this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final fill = color;
    // The selection ring, and a gap of 1 px between it and the sample.
    const ring = 2.0;
    const inset = ring + 1;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(inset),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? t.text : Colors.transparent,
              width: ring,
            ),
          ),
          child: fill == null
              ? CustomPaint(
                  foregroundPainter: IskraDashedBorderPainter(
                    color: t.lineStrong,
                    radius: 21,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.raised,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: IskraIcon(
                        IskraIcons.plus,
                        size: 20,
                        color: t.text,
                      ),
                    ),
                  ),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                  ),
                  child: selected
                      ? Center(
                          child: IskraIcon(
                            IskraIcons.check,
                            size: 20,
                            color: iskraInkOn(fill),
                          ),
                        )
                      : null,
                ),
        ),
      ),
    );
  }
}
