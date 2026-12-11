import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/common/l10n_labels.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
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
                  onTap: m == mode
                      ? null
                      : () => ref.read(proxiesControllerProvider).changeMode(m),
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

/// The members of [groupName]. In a manual group a tap picks; in an auto
/// or fallback group the pin is its own button, with "Back to auto" on the
/// plate above. A member that is a group opens one page deeper.
class GroupMembers extends ConsumerWidget {
  final String groupName;

  const GroupMembers({super.key, required this.groupName});

  // Longer lists scroll inside the sheet and build only what shows.
  static const _shortList = 20;
  static const _rowHeight = 64.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(groupsProvider);
    final group = all.getGroup(groupName);
    if (group == null) return EmptyState(title: l10n.homeNoGroups);
    final pin = group.type.isComputedSelected
        ? ref.watch(getProxyNameProvider(groupName))
        : null;
    Widget row(int i) => _MemberRow(
      group: group,
      proxy: group.all[i],
      nested: all.getGroup(group.all[i].name),
      pin: pin,
    );
    final members = group.all.length <= _shortList
        ? IskraCardList(
            children: [for (var i = 0; i < group.all.length; i++) row(i)],
          )
        : IskraCard(
            child: SizedBox(
              height: _rowHeight * 8,
              child: ListView.separated(
                itemCount: group.all.length,
                itemBuilder: (_, i) => row(i),
                separatorBuilder: (_, _) =>
                    Divider(height: 1, thickness: 1, color: context.iskra.line),
              ),
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (pin != null && pin.isNotEmpty)
          PinnedPlate(
            node: pin,
            now: group.realNow.isEmpty || group.realNow == pin
                ? null
                : group.realNow,
            onUnpin: () => ref
                .read(proxiesControllerProvider)
                .selectGroupMember(
                  groupName: group.name,
                  proxyName: pin,
                  groupType: group.type,
                ),
          ),
        members,
      ],
    );
  }
}

class _MemberRow extends ConsumerWidget {
  final Group group;
  final Proxy proxy;
  final Group? nested;

  /// The pinned member of an auto or fallback group.
  final String? pin;

  const _MemberRow({
    required this.group,
    required this.proxy,
    required this.nested,
    required this.pin,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nested = this.nested;
    final manual = group.type == GroupType.Selector;
    final auto = group.type.isComputedSelected;
    final selected = manual
        ? ref.watch(getSelectedProxyNameProvider(group.name)) == proxy.name
        : group.realNow == proxy.name;
    void pick() => ref
        .read(proxiesControllerProvider)
        .selectGroupMember(
          groupName: group.name,
          proxyName: proxy.name,
          groupType: group.type,
        );
    return MemberRow(
      name: proxy.name,
      note: nested == null
          ? nodeTypeLabel(proxy.type)
          : [
              groupTypeLabel(l10n, nested.type),
              if (nested.realNow.isNotEmpty) nested.realNow,
            ].join(' · '),
      selected: selected,
      radio: manual,
      latency: IskraLatency.fromDelay(
        ref.watch(
          getDelayProvider(proxyName: proxy.name, testUrl: group.testUrl),
        ),
      ),
      onTap: manual ? pick : null,
      onPin: auto ? pick : null,
      pinned: auto && pin == proxy.name,
      onOpen: nested == null
          ? null
          : () => IskraSheet.of(context).push(
              IskraSheetPage(
                title: nested.name,
                crumb: group.name,
                builder: (_) => GroupMembers(groupName: nested.name),
              ),
            ),
    );
  }
}
