import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'controls.dart';
import 'surfaces.dart';

/// One of the four latency states of a node or group.
@immutable
sealed class IskraLatency {
  const IskraLatency();

  /// «—»: never measured.
  const factory IskraLatency.untested() = LatencyUntested;

  /// «измеряем»: a test is running.
  const factory IskraLatency.measuring() = LatencyMeasuring;

  /// «таймаут»: the test failed.
  const factory IskraLatency.timeout() = LatencyTimeout;

  /// «N мс».
  const factory IskraLatency.ms(int value) = LatencyMs;

  /// Maps the app's delay value: null untested, 0 in progress, below 0 a
  /// timeout, otherwise milliseconds.
  factory IskraLatency.fromDelay(int? delay) {
    if (delay == null) return const LatencyUntested();
    if (delay == 0) return const LatencyMeasuring();
    if (delay < 0) return const LatencyTimeout();
    return LatencyMs(delay);
  }
}

/// Never measured.
final class LatencyUntested extends IskraLatency {
  const LatencyUntested();

  @override
  bool operator ==(Object other) => other is LatencyUntested;

  @override
  int get hashCode => 0;
}

/// A test is running.
final class LatencyMeasuring extends IskraLatency {
  const LatencyMeasuring();

  @override
  bool operator ==(Object other) => other is LatencyMeasuring;

  @override
  int get hashCode => 1;
}

/// The test failed.
final class LatencyTimeout extends IskraLatency {
  const LatencyTimeout();

  @override
  bool operator ==(Object other) => other is LatencyTimeout;

  @override
  int get hashCode => 2;
}

/// A measured value in milliseconds.
final class LatencyMs extends IskraLatency {
  final int value;

  const LatencyMs(this.value);

  @override
  bool operator ==(Object other) => other is LatencyMs && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// The latency text (`.lat`): «—», «измеряем», «таймаут» or «142 мс» in the
/// colour of its tier. With [onTap] it is a button that tests again.
class LatencyText extends StatelessWidget {
  final IskraLatency latency;
  final VoidCallback? onTap;

  const LatencyText(this.latency, {super.key, this.onTap});

  /// The words a screen reader says for [latency].
  static String describe(AppLocalizations l10n, IskraLatency latency) {
    return switch (latency) {
      LatencyUntested() => l10n.latencyUntested,
      LatencyMeasuring() => l10n.latencyMeasuring,
      LatencyTimeout() => l10n.latencyTimeout,
      LatencyMs(:final value) => '$value ${l10n.latencyUnit}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final numStyle = IskraType.latency;
    final unitStyle = IskraType.label.copyWith(letterSpacing: 0, height: 1);
    final Widget content = switch (latency) {
      LatencyUntested() => Text('—', style: numStyle.copyWith(color: t.text2)),
      LatencyMeasuring() => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          IskraSpinner(small: true, color: t.text2),
          Text(
            l10n.latencyMeasuring,
            style: IskraType.caption
                .weight(FontWeight.w500)
                .copyWith(color: t.text2, height: 1),
          ),
        ],
      ),
      LatencyTimeout() => Text(
        l10n.latencyTimeout,
        style: numStyle.copyWith(color: t.danger),
      ),
      LatencyMs(:final value) => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$value'),
            const WidgetSpan(child: SizedBox(width: 2)),
            TextSpan(text: l10n.latencyUnit, style: unitStyle),
          ],
        ),
        style: numStyle.copyWith(color: IskraLatencyScale.color(t, value)),
      ),
    };
    final label = describe(l10n, latency);
    if (onTap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return Semantics(
      container: true,
      button: true,
      label: label,
      hint: l10n.latencyTest,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: IskraSize.touch,
            minWidth: IskraSize.touch,
          ),
          child: Center(widthFactor: 1, child: content),
        ),
      ),
    );
  }
}

/// An inline route chain («VPN → auto → qde»); the last link is bold.
class RouteText extends StatelessWidget {
  final List<String> links;
  final bool boldLast;

  const RouteText(this.links, {super.key, this.boldLast = true});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final style = IskraType.caption
        .weight(FontWeight.w500)
        .copyWith(color: t.text2);
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < links.length; i++) ...[
            if (i > 0)
              TextSpan(
                text: '  →  ',
                style: TextStyle(color: t.text3),
              ),
            TextSpan(
              text: links[i],
              style: boldLast && i == links.length - 1
                  ? IskraType.caption
                        .weight(FontWeight.w600)
                        .copyWith(color: t.text)
                  : null,
            ),
          ],
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// A proxy group as an accordion row (`.acc`): name, type badge, current
/// choice, optional latency, and its members when [expanded].
class AccordionGroup extends StatelessWidget {
  final String name;

  /// The group type in words: «Вручную», «Авто», «Резерв».
  final String? typeLabel;

  /// The current choice («→ auto»).
  final String? choice;

  /// The node really in use when it differs from [choice]
  /// («· сейчас qde-xhttp-2053»).
  final String? now;

  /// Replaces the choice line, e.g. «3 узла».
  final String? summary;
  final IskraLatency? latency;
  final VoidCallback? onLatencyTap;
  final bool expanded;
  final VoidCallback onToggle;

  /// Shown above the members, e.g. a [PinnedPlate].
  final Widget? plate;

  /// The members, usually [MemberRow]s.
  final List<Widget> children;

  const AccordionGroup({
    super.key,
    required this.name,
    this.typeLabel,
    this.choice,
    this.now,
    this.summary,
    this.latency,
    this.onLatencyTap,
    required this.expanded,
    required this.onToggle,
    this.plate,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final duration = IskraMotion.reduced(context)
        ? Duration.zero
        : IskraMotion.std;
    final bold = IskraType.caption
        .weight(FontWeight.w600)
        .copyWith(color: t.text);
    final line = summary != null
        ? TextSpan(text: summary)
        : TextSpan(
            children: [
              if (choice != null) ...[
                const TextSpan(text: '→ '),
                TextSpan(text: choice, style: bold),
              ],
              if (now != null) ...[
                TextSpan(text: choice != null ? ' · ${l10n.groupNow} ' : ''),
                TextSpan(text: now, style: bold),
              ],
            ],
          );
    final head = Semantics(
      container: true,
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 4, expanded ? 8 : 12),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            name,
                            style: IskraType.titleS.copyWith(color: t.text),
                          ),
                          if (typeLabel != null)
                            IskraBadge(typeLabel!, outlined: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IskraType.caption.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                if (latency != null) LatencyText(latency!, onTap: onLatencyTap),
                SizedBox.square(
                  dimension: IskraSize.touch,
                  child: AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: duration,
                    curve: IskraMotion.ease,
                    child: Center(
                      child: IskraIcon(IskraIcons.chevronDown, color: t.text2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ColoredBox(
      color: t.surface,
      child: AnimatedSize(
        duration: duration,
        curve: IskraMotion.ease,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            if (expanded) ...[?plate, ...children, const SizedBox(height: 8)],
          ],
        ),
      ),
    );
  }
}

/// A member of a group (`.member`). In a manual group pass [radio] and
/// tap to choose; in an auto group pass [onPin] for the 📌 button.
/// [onOpen] adds a chevron for a member that is itself a group.
class MemberRow extends StatelessWidget {
  final String name;

  /// A second line: where this member leads («→ qde → qde-xhttp-2053»).
  final String? note;

  /// Emoji flag before the name.
  final String? flag;

  /// Shown after the name, e.g. an «сейчас» badge.
  final Widget? badge;
  final bool selected;

  /// Draws a radio mark (manual groups).
  final bool radio;
  final IskraLatency latency;
  final VoidCallback? onTap;

  /// Tests only this member.
  final VoidCallback? onLatencyTap;

  /// Pins or unpins; null hides the pin button.
  final VoidCallback? onPin;
  final bool pinned;

  /// Opens the nested group.
  final VoidCallback? onOpen;

  /// Lights every case-insensitive match of this text in [name] (search).
  final String? highlight;

  /// The pin button's name; by default «Закрепить» / «Вернуть авто». Give
  /// the node's name so a screen reader tells the rows apart.
  final String? pinTooltip;

  const MemberRow({
    super.key,
    required this.name,
    this.note,
    this.flag,
    this.badge,
    this.selected = false,
    this.radio = false,
    this.latency = const IskraLatency.untested(),
    this.onTap,
    this.onLatencyTap,
    this.onPin,
    this.pinned = false,
    this.onOpen,
    this.highlight,
    this.pinTooltip,
  });

  List<TextSpan> _nameSpans(Color lit) {
    final needle = highlight?.trim().toLowerCase() ?? '';
    if (needle.isEmpty) return [TextSpan(text: name)];
    final hay = name.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final at = hay.indexOf(needle, start);
      if (at < 0) break;
      if (at > start) spans.add(TextSpan(text: name.substring(start, at)));
      spans.add(
        TextSpan(
          text: name.substring(at, at + needle.length),
          style: TextStyle(color: lit),
        ),
      );
      start = at + needle.length;
    }
    if (start < name.length) spans.add(TextSpan(text: name.substring(start)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final nameStyle = IskraType.body
        .weight(selected || pinned ? FontWeight.w600 : FontWeight.w500)
        .copyWith(color: selected ? t.accentText : t.text);
    final row = Row(
      spacing: 14,
      children: [
        if (radio) IskraRadio(selected: selected),
        if (flag != null)
          SizedBox(
            width: 24,
            child: Text(
              flag!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                height: 1,
                fontFamily: IskraFonts.emoji,
              ),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: Text.rich(
                      TextSpan(children: _nameSpans(t.accentText)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: nameStyle,
                    ),
                  ),
                  ?badge,
                ],
              ),
              if (note != null)
                Text(
                  note!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IskraType.caption.copyWith(color: t.text2),
                ),
            ],
          ),
        ),
        LatencyText(latency, onTap: onLatencyTap),
        if (onPin != null)
          IskraIconButton(
            icon: IskraIcons.pin,
            tooltip: pinTooltip ?? (pinned ? l10n.pinUnpin : l10n.pinAction),
            selected: pinned,
            variant: IskraIconButtonVariant.muted,
            onPressed: onPin,
          ),
        if (onOpen != null)
          IskraIconButton(
            icon: IskraIcons.chevronRight,
            tooltip: l10n.groupOpen(name),
            variant: IskraIconButtonVariant.muted,
            onPressed: onOpen,
          ),
        if (onPin == null && onOpen == null) const SizedBox(width: 12),
      ],
    );
    return Semantics(
      container: true,
      selected: selected,
      inMutuallyExclusiveGroup: radio,
      child: Material(
        color: pinned ? t.accentSoft : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: IskraSize.row),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 4, 4),
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}

/// The plate of a pinned node (`.pin-plate`): «Закреплён ru», where traffic
/// goes now if that differs, and «Вернуть авто».
class PinnedPlate extends StatelessWidget {
  final String node;

  /// The node in use when the pin cannot be followed.
  final String? now;
  final VoidCallback onUnpin;

  const PinnedPlate({
    super.key,
    required this.node,
    this.now,
    required this.onUnpin,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      decoration: BoxDecoration(
        color: t.warm,
        borderRadius: IskraRadius.all(IskraRadius.m),
        border: Border.all(color: t.accentLine),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              IskraIcon(IskraIcons.pin, size: 20, color: t.accentText),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120, maxWidth: 220),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.pinnedNode(node),
                      style: IskraType.body
                          .weight(FontWeight.w600)
                          .copyWith(color: t.text),
                    ),
                    if (now != null)
                      Text(
                        l10n.pinNowVia(now!),
                        style: IskraType.caption.copyWith(color: t.text2),
                      ),
                  ],
                ),
              ),
            ],
          ),
          IskraButton.text(
            label: l10n.pinUnpin,
            accent: true,
            onPressed: onUnpin,
          ),
        ],
      ),
    );
  }
}

/// One link of a [RouteStrip].
@immutable
class RouteStripLink {
  final String label;
  final VoidCallback? onTap;

  const RouteStripLink(this.label, {this.onTap});
}

/// The route strip (`.route-strip`): «VPN → auto → qde → node»; each link
/// is tappable, the last one (the node) is lit.
class RouteStrip extends StatelessWidget {
  final List<RouteStripLink> links;

  const RouteStrip({super.key, required this.links});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Container(
      width: double.infinity,
      // The links' 48 px hit areas take 8 px each side of the 32 px pills.
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: IskraRadius.all(IskraRadius.l),
        border: Border.all(color: t.line),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < links.length; i++) ...[
            if (i > 0)
              IskraIcon(IskraIcons.chevronRight, size: 16, color: t.text3),
            _StripLink(link: links[i], end: i == links.length - 1),
          ],
        ],
      ),
    );
  }
}

class _StripLink extends StatelessWidget {
  final RouteStripLink link;
  final bool end;

  const _StripLink({required this.link, required this.end});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      container: true,
      button: link.onTap != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: link.onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: end ? t.accentSoft : t.raised,
                borderRadius: IskraRadius.all(IskraRadius.pill),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  link.label,
                  maxLines: 1,
                  style: IskraType.bodyS
                      .weight(FontWeight.w600)
                      .copyWith(
                        color: end ? t.accentText : t.text,
                        height: 1.2,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
