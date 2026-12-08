import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_state.dart';
import 'home_text.dart';

/// The server card's node, its route and the group the sheet lists.
final homeServerProvider = Provider.autoDispose<HomeServer?>((ref) {
  return homeServer(
    mode: ref.watch(patchClashConfigProvider.select((s) => s.mode)),
    visible: ref.watch(currentGroupsStateProvider).value,
    all: ref.watch(groupsProvider),
  );
});

final homeServerLatencyProvider = Provider.autoDispose<IskraLatency>((ref) {
  final server = ref.watch(homeServerProvider);
  if (server == null) return const IskraLatency.untested();
  return IskraLatency.fromDelay(
    ref.watch(
      getDelayProvider(proxyName: server.name, testUrl: server.testUrl),
    ),
  );
});

/// The server sheet: the routing mode as cards, then the choices of the top
/// group with nested groups one tap deeper.
Future<void> showServerSheet(BuildContext context) {
  return showIskraSheet<void>(
    context: context,
    title: AppLocalizations.of(context).homeServer,
    builder: (_) => const ServerSheetBody(),
  );
}

class ServerSheetBody extends ConsumerWidget {
  const ServerSheetBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final top = homeTopGroup(
      mode: mode,
      visible: ref.watch(currentGroupsStateProvider).value,
      all: ref.watch(groupsProvider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(l10n.homeRouteSection, first: true),
        Semantics(
          container: true,
          child: Column(
            spacing: IskraSpace.s2,
            children: [
              for (final m in Mode.values)
                IskraOption(
                  title: modeLabel(l10n, m),
                  subtitle: modeHint(l10n, m),
                  selected: m == mode,
                  onTap: m == mode ? null : () => appController.changeMode(m),
                ),
            ],
          ),
        ),
        if (mode != Mode.direct) ...[
          if (top == null)
            Padding(
              padding: const EdgeInsets.only(top: IskraSpace.s4),
              child: EmptyState(title: l10n.homeNoGroups),
            )
          else ...[
            SectionHeader(
              l10n.homeGroupSection(top.name),
              aside: Padding(
                padding: const EdgeInsets.only(right: IskraSpace.s3),
                child: IskraBadge(
                  groupTypeLabel(l10n, top.type),
                  outlined: true,
                ),
              ),
            ),
            GroupMembers(groupName: top.name),
          ],
        ],
        const SizedBox(height: IskraSpace.s3),
        IskraButton.secondary(
          label: l10n.homeAllServers,
          icon: IskraIcons.server,
          expand: true,
          onPressed: () {
            Navigator.of(context).pop();
            IskraRoutes.openServers(context);
          },
        ),
      ],
    );
  }
}

/// The members of [groupName]: tap picks; a member that is a group opens.
class GroupMembers extends ConsumerWidget {
  final String groupName;

  const GroupMembers({super.key, required this.groupName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(groupsProvider);
    final group = all.getGroup(groupName);
    if (group == null) return EmptyState(title: l10n.homeNoGroups);
    final selected = ref.watch(getSelectedProxyNameProvider(groupName));
    final pickable =
        group.type == GroupType.Selector || group.type.isComputedSelected;
    return IskraCardList(
      children: [
        for (final proxy in group.all)
          _MemberRow(
            group: group,
            proxy: proxy,
            nested: all.getGroup(proxy.name),
            selected: proxy.name == selected,
            pickable: pickable,
          ),
      ],
    );
  }
}

class _MemberRow extends ConsumerWidget {
  final Group group;
  final Proxy proxy;
  final Group? nested;
  final bool selected;
  final bool pickable;

  const _MemberRow({
    required this.group,
    required this.proxy,
    required this.nested,
    required this.selected,
    required this.pickable,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nested = this.nested;
    final latency = IskraLatency.fromDelay(
      ref.watch(
        getDelayProvider(proxyName: proxy.name, testUrl: group.testUrl),
      ),
    );
    return IskraRow(
      title: proxy.name,
      wrapTitle: false,
      selected: selected,
      subtitle: nested == null
          ? proxy.type
          : [
              groupTypeLabel(l10n, nested.type),
              if (nested.realNow.isNotEmpty) nested.realNow,
            ].join(' · '),
      leading: pickable ? IskraRadio(selected: selected) : null,
      onTap: pickable
          ? () => appController.selectGroupMember(
              groupName: group.name,
              proxyName: proxy.name,
              groupType: group.type,
            )
          : null,
      trailing: IskraTrailing.widget(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LatencyText(latency),
            if (nested != null)
              IskraIconButton(
                icon: IskraIcons.chevronRight,
                variant: IskraIconButtonVariant.muted,
                tooltip: l10n.groupOpen(nested.name),
                onPressed: () => IskraSheet.of(context).push(
                  IskraSheetPage(
                    title: nested.name,
                    crumb: group.name,
                    builder: (_) => GroupMembers(groupName: nested.name),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
