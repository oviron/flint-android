import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'surfaces.dart';

/// The look of an [IskraButton].
enum IskraButtonVariant {
  /// Accent fill: the main action of a screen or sheet.
  primary,

  /// Raised fill: a second action.
  secondary,

  /// No fill, text colour.
  text,

  /// No fill, accent colour.
  textAccent,

  /// Danger fill: an irreversible action in a dialog.
  danger,

  /// Soft danger fill: a risky action on a card.
  dangerSoft,

  /// Dashed outline with an accent icon: "add".
  dashed,
}

/// A pill button, 48 px (56 px when [large]) or taller for a label on two
/// lines; [expand] fills the width.
class IskraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IskraIcons? icon;
  final IskraButtonVariant variant;
  final bool large;
  final bool expand;

  /// Shows a spinner in place of the icon and ignores taps.
  final bool busy;

  const IskraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = IskraButtonVariant.primary,
    this.large = false,
    this.expand = false,
    this.busy = false,
  });

  /// The main action.
  const IskraButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.large = false,
    this.expand = false,
    this.busy = false,
  }) : variant = IskraButtonVariant.primary;

  /// A second action on a raised fill.
  const IskraButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.large = false,
    this.expand = false,
    this.busy = false,
  }) : variant = IskraButtonVariant.secondary;

  /// A text-only action; [accent] colours it.
  const IskraButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    bool accent = false,
    this.expand = false,
    this.busy = false,
  }) : variant = accent
           ? IskraButtonVariant.textAccent
           : IskraButtonVariant.text,
       large = false;

  /// An irreversible action; [soft] for the tinted variant on cards.
  const IskraButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    bool soft = false,
    this.large = false,
    this.expand = false,
    this.busy = false,
  }) : variant = soft
           ? IskraButtonVariant.dangerSoft
           : IskraButtonVariant.danger;

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final enabled = onPressed != null && !busy;
    final isText =
        variant == IskraButtonVariant.text ||
        variant == IskraButtonVariant.textAccent;
    var (bg, fg) = switch (variant) {
      IskraButtonVariant.primary => (t.accent, t.onAccent),
      IskraButtonVariant.secondary => (t.raised, t.text),
      IskraButtonVariant.text => (Colors.transparent, t.text),
      IskraButtonVariant.textAccent => (Colors.transparent, t.accentText),
      IskraButtonVariant.danger => (t.danger, t.onDanger),
      IskraButtonVariant.dangerSoft => (t.dangerSoft, t.danger),
      IskraButtonVariant.dashed => (Colors.transparent, t.text),
    };
    if (onPressed == null) {
      bg = isText || variant == IskraButtonVariant.dashed
          ? Colors.transparent
          : t.raised;
      fg = t.text3;
    }
    final iconColor = variant == IskraButtonVariant.dashed && enabled
        ? t.accentText
        : fg;
    final height = large ? IskraSize.controlLg : IskraSize.touch;
    final hPad = large
        ? 24.0
        : isText
        ? 16.0
        : 20.0;
    final style = (large ? IskraType.bodyL : IskraType.body)
        .weight(FontWeight.w600)
        .copyWith(color: fg, height: 1.2);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy) ...[
          IskraSpinner(small: true, color: fg),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          IskraIcon(icon!, size: 20, color: iconColor),
          const SizedBox(width: 8),
        ],
        // A label too wide for one line (a narrow screen, a large font)
        // takes a second one and the button grows, instead of cutting it.
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ],
    );

    Widget button = Material(
      color: bg,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: IskraSize.touch,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 6),
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: content,
            ),
          ),
        ),
      ),
    );
    if (variant == IskraButtonVariant.dashed) {
      button = CustomPaint(
        foregroundPainter: IskraDashedBorderPainter(
          color: t.lineStrong,
          radius: height / 2,
        ),
        child: button,
      );
    }
    // The label replaces the child's semantics, so the tap is declared
    // here; otherwise TalkBack reads the button but cannot press it.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onPressed : null,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: SizedBox(width: expand ? double.infinity : null, child: button),
      ),
    );
  }
}

/// The look of an [IskraIconButton].
enum IskraIconButtonVariant { plain, muted, tonal, accent, danger, ok }

/// A 48×48 round icon button; [tooltip] is also its accessible name.
class IskraIconButton extends StatelessWidget {
  final IskraIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final IskraIconButtonVariant variant;

  /// Lit with the accent colour (a toggled pin, for example).
  final bool selected;

  const IskraIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = IskraIconButtonVariant.plain,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final enabled = onPressed != null;
    final fg = !enabled
        ? t.text3
        : selected
        ? t.accentText
        : switch (variant) {
            IskraIconButtonVariant.plain => t.text,
            IskraIconButtonVariant.muted => t.text2,
            IskraIconButtonVariant.tonal => t.text,
            IskraIconButtonVariant.accent => t.onAccent,
            IskraIconButtonVariant.danger => t.danger,
            IskraIconButtonVariant.ok => t.ok,
          };
    final bg = switch (variant) {
      IskraIconButtonVariant.tonal => t.surface,
      IskraIconButtonVariant.accent => enabled ? t.accent : t.raised,
      _ => Colors.transparent,
    };
    return Tooltip(
      message: tooltip,
      // The button says the same; on its own the tooltip would be read as
      // the whole screen's.
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        selected: selected,
        label: tooltip,
        // The label replaces the inner semantics, so the tap is kept here.
        onTap: onPressed,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: IskraSize.touch,
          child: Material(
            color: bg,
            shape: CircleBorder(
              side: variant == IskraIconButtonVariant.tonal
                  ? BorderSide(color: t.line)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(child: IskraIcon(icon, size: 24, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}

/// The extended floating button (`.fab`): raised pill, accent icon.
/// With [onMenu], a divider and a chevron open a menu of more targets.
class IskraFab extends StatelessWidget {
  final String label;
  final IskraIcons icon;
  final VoidCallback? onPressed;
  final VoidCallback? onMenu;

  /// Accessible name of the menu part.
  final String? menuTooltip;

  const IskraFab({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.onMenu,
    this.menuTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final style = IskraType.body
        .weight(FontWeight.w600)
        .copyWith(color: t.text, height: 1.2);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: IskraRadius.all(IskraRadius.pill),
        boxShadow: t.e1,
      ),
      child: Material(
        color: t.raised,
        shape: StadiumBorder(side: BorderSide(color: t.lineStrong)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: IskraSize.controlLg,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Semantics(
                  container: true,
                  button: true,
                  child: InkWell(
                    onTap: onPressed,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        0,
                        onMenu == null ? 22 : 14,
                        0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IskraIcon(icon, size: 24, color: t.accentText),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onMenu != null) ...[
                Container(width: 1, height: 24, color: t.lineStrong),
                Semantics(
                  container: true,
                  button: true,
                  label: menuTooltip,
                  onTap: onMenu,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: onMenu,
                    child: SizedBox(
                      width: IskraSize.touch,
                      height: IskraSize.controlLg,
                      child: Center(
                        child: IskraIcon(
                          IskraIcons.chevronDown,
                          size: 20,
                          color: t.text2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A bottom bar for the main action of a page (`.dock`): the buttons share
/// the width over a fade into the background.
class IskraDock extends StatelessWidget {
  final List<Widget> children;

  const IskraDock({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.28],
          colors: [t.bg.withValues(alpha: 0), t.bg],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s4,
          IskraSpace.pageX,
          IskraSpace.s4 + bottom,
        ),
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}
