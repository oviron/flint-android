import 'package:flint/common/l10n_labels.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/common/group_chain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'servers_actions.dart';
import 'servers_logic.dart';

/// A horizontal slice of one card that spans several slivers: the groups and
/// the members of the open one are built lazily, yet read as one `.card.list`.
class CardSlice extends StatelessWidget {
  final bool top;
  final bool bottom;

  /// A line above, between two groups.
  final bool divider;
  final Widget child;

  const CardSlice({
    super.key,
    this.top = false,
    this.bottom = false,
    this.divider = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    // The line colour shows through this inset as the card's border.
    const border = 1.0;
    const outer = Radius.circular(IskraRadius.l);
    const inner = Radius.circular(IskraRadius.l - border);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.line,
          borderRadius: BorderRadius.vertical(
            top: top ? outer : Radius.zero,
            bottom: bottom ? outer : Radius.zero,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            border,
            top ? border : 0,
            border,
            bottom ? border : 0,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: top ? inner : Radius.zero,
              bottom: bottom ? inner : Radius.zero,
            ),
            child: Material(
              color: t.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (divider) Divider(height: 1, thickness: 1, color: t.line),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The head of a group in the accordion: its type, what it goes through, its
/// latency, and the pin plate when a node is pinned.
class GroupHead extends ConsumerWidget {
  final Group group;
  final GroupRoute route;

  /// Every group, `now` included.
  final List<Group> all;
  final bool expanded;
  final VoidCallback onToggle;

  /// Tests the group; null while it is being tested.
  final VoidCallback? onTest;

  const GroupHead({
    super.key,
    required this.group,
    required this.route,
    required this.all,
    required this.expanded,
    required this.onToggle,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // The node at the end, measured under the url of the group that picked
    // it: a nested group's url can differ from this one's.
    final latency = IskraLatency.fromDelay(
      ref.watch(
        route.chain.isEmpty
            ? getDelayProvider(proxyName: group.name, testUrl: group.testUrl)
            : getDelayProvider(
                proxyName: route.leaf,
                testUrl: leafTestUrl(all, [group.name, ...route.chain]),
              ),
      ),
    );
    final String? summary;
    if (route.pinned) {
      summary = route.pinTakenUp || route.choice.isEmpty
          ? l10n.srvPinnedLine(route.pin)
          : l10n.srvPinnedVia(route.pin, route.choice);
    } else if (route.choice.isEmpty) {
      final groups = {for (final g in all) g.name};
      summary = l10n.srvNodeCount(
        nodesAmong(group.all.map((proxy) => proxy.name), groups).length,
      );
    } else {
      summary = null;
    }
    final leaf = route.leaf;
    return AccordionGroup(
      name: group.name,
      typeLabel: groupTypeLabel(l10n, group.type),
      choice: summary == null ? route.choice : null,
      now: summary == null && expanded && leaf != route.choice ? leaf : null,
      summary: summary,
      latency: latency is LatencyUntested ? null : latency,
      onLatencyTap: onTest,
      expanded: expanded,
      onToggle: onToggle,
      plate: route.pinned
          ? PinnedPlate(
              node: route.pin,
              now: route.pinTakenUp || route.choice.isEmpty
                  ? null
                  : route.chain.join(' → '),
              onUnpin: () =>
                  ref.read(serversActionsProvider).select(group, route.pin),
            )
          : null,
    );
  }
}

/// A member of a group: choose it in a manual group, pin it in an auto one,
/// open it when it is a group, and test it by its latency.
class MemberTile extends ConsumerWidget {
  final Group group;
  final Proxy proxy;
  final GroupRoute route;
  final List<Group> all;

  /// Opens the member that is itself a group; null when it is not on screen.
  final VoidCallback? onOpen;

  /// Lit in the name (search).
  final String? highlight;

  const MemberTile({
    super.key,
    required this.group,
    required this.proxy,
    required this.route,
    required this.all,
    this.onOpen,
    this.highlight,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(serversActionsProvider);
    final latency = IskraLatency.fromDelay(
      ref.watch(
        getDelayProvider(proxyName: proxy.name, testUrl: group.testUrl),
      ),
    );
    final manual = group.type == GroupType.Selector;
    final auto = group.type.isComputedSelected;
    final isChoice = route.choice == proxy.name;
    final runsElsewhere = auto && isChoice && !route.pinTakenUp;
    return MemberRow(
      name: proxy.name,
      note: memberNote(proxy, all),
      highlight: highlight,
      radio: manual,
      selected: (manual || auto) && isChoice && !runsElsewhere,
      badge: runsElsewhere
          ? IskraBadge(l10n.groupNow, tone: IskraTone.ok)
          : null,
      latency: latency,
      onLatencyTap: () => actions.testNode(proxy.name, group.testUrl),
      onTap: manual ? () => actions.select(group, proxy.name) : onOpen,
      onPin: auto ? () => actions.select(group, proxy.name) : null,
      pinned: auto && route.pin == proxy.name,
      pinTooltip: route.pin == proxy.name
          ? l10n.srvUnpinNode(proxy.name)
          : l10n.srvPinNode(proxy.name),
      onOpen: onOpen,
    );
  }
}
