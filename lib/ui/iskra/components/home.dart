import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'servers.dart';
import 'surfaces.dart';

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
    return _TapCard(
      radius: IskraRadius.m,
      line: tone == IskraTone.neutral ? t.line : tone.line(t),
      minHeight: IskraSize.touch,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      onTap: onTap,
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
                  if (title != null) TextSpan(text: '$title\n', style: bold),
                  TextSpan(text: text),
                  if (strong != null) TextSpan(text: strong, style: bold),
                ],
              ),
              style: body,
            ),
          ),
          if (onTap != null)
            IskraIcon(IskraIcons.chevronRight, size: 20, color: t.text3),
        ],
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
    return _TapCard(
      radius: IskraRadius.l,
      line: t.line,
      minHeight: 80,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      onTap: onTap,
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
                      .copyWith(fontSize: 17, height: 24 / 17, color: t.text),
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
    );
  }
}

/// An outlined surface that opens something: the shape of [ReasonLine] and
/// [ServerCard].
class _TapCard extends StatelessWidget {
  final double radius;
  final Color line;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Widget child;

  const _TapCard({
    required this.radius,
    required this.line,
    required this.minHeight,
    required this.padding,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    child: Material(
      color: context.iskra.surface,
      shape: RoundedRectangleBorder(
        borderRadius: IskraRadius.all(radius),
        side: BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}
