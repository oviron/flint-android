import 'package:flint/common/group_chain.dart';
import 'package:flint/common/navigator.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/common.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/profile_edits.dart';
import 'package:flint/ui/screens/editor/profile/group_form_screen.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/ui/screens/editor/profile/yaml_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';

/// «Auto», «Fallback», «Manual», or the raw mihomo type of a group the
/// form does not model.
String groupModeLabel(AppLocalizations l10n, ServerGroup g) => switch (g) {
  SmartGroup(:final behavior) => switch (behavior) {
    GroupBehavior.autoFastest => l10n.edBModeAuto,
    GroupBehavior.failover => l10n.edBModeFallback,
    GroupBehavior.manual => l10n.edBModeManual,
  },
  RawGroup(:final spec) => spec.type,
};

/// «3 nodes · 1 group», «from subscription blanc». [groups] are the
/// profile's groups; [running] is what the core has in this one, the nodes of its
/// subscriptions too, when the profile is in use.
String groupSourceLabel(
  AppLocalizations l10n,
  ServerGroup g, {
  required Set<String> groups,
  Iterable<String>? running,
}) {
  final (listed, use) = switch (g) {
    SmartGroup(:final members, :final use) => (members, use),
    RawGroup(:final spec) => (spec.proxies, spec.use),
  };
  final members = running ?? listed;
  final nodes = nodesAmong(members, groups).length;
  final nested = members.where(groups.contains).length;
  return [
    if (nodes > 0 || (nested == 0 && use.isEmpty)) l10n.edBNodeCount(nodes),
    if (nested > 0) l10n.edBGroupCount(nested),
    if (use.isNotEmpty) l10n.edBFromSubscription(use.join(', ')),
  ].join(' · ');
}

/// «Groups»: the profile's groups in file order, each with how it picks a
/// node and where the nodes come from. «+» opens an empty form.
class GroupsScreen extends ConsumerStatefulWidget {
  final int profileId;

  const GroupsScreen({super.key, required this.profileId});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  RoutingModel? _model;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final model = await ref
        .read(profileEditRepoProvider)
        .readModel(widget.profileId);
    if (mounted) setState(() => _model = model);
  }

  Future<void> _open(ServerGroup? group) async {
    final Widget page = switch (group) {
      RawGroup(:final spec) => GroupYamlScreen(
        profileId: widget.profileId,
        group: group,
        raw: spec.raw,
      ),
      _ => GroupFormScreen(profileId: widget.profileId, groupName: group?.name),
    };
    await BaseNavigator.push(context, page);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    final groups = m?.groups ?? const <ServerGroup>[];
    final names = {for (final g in groups) g.name};
    final running = ref.watch(currentProfileIdProvider) == widget.profileId
        ? ref.watch(groupsProvider)
        : const <Group>[];
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edBGroupsTitle,
        subtitle:
            '${profileLabel(ref, widget.profileId)} · '
            '${l10n.edBGroupCount(groups.length)}',
        actions: [
          IskraIconButton(
            icon: IskraIcons.plus,
            tooltip: l10n.edBCreateGroup,
            onPressed: m == null ? null : () => _open(null),
          ),
        ],
      ),
      body: m == null
          ? const EditorLoading()
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                IskraSpace.s1,
                IskraSpace.pageX,
                IskraSpace.s8,
              ),
              children: [
                if (groups.isEmpty)
                  EmptyState(
                    icon: IskraIcons.layers,
                    title: l10n.edBGroupsEmpty,
                    text: l10n.edBGroupsEmptyText,
                    actions: [
                      IskraButton.primary(
                        label: l10n.edBCreateGroup,
                        onPressed: () => _open(null),
                      ),
                    ],
                  )
                else
                  IskraCardList(
                    children: [
                      for (final g in groups)
                        _GroupRow(
                          name: g.name,
                          mode: groupModeLabel(l10n, g),
                          source: groupSourceLabel(
                            l10n,
                            g,
                            groups: names,
                            running: running
                                .getGroup(g.name)
                                ?.all
                                .map((proxy) => proxy.name),
                          ),
                          onTap: () => _open(g),
                        ),
                    ],
                  ),
              ],
            ),
    );
  }
}

/// A group row: the name with its mode as an outlined badge, and the
/// source under it.
class _GroupRow extends StatelessWidget {
  final String name;
  final String mode;
  final String source;
  final VoidCallback onTap;

  const _GroupRow({
    required this.name,
    required this.mode,
    required this.source,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: IskraType.bodyL
                                  .weight(FontWeight.w500)
                                  .copyWith(color: t.text),
                            ),
                          ),
                          IskraBadge(mode, outlined: true),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        source,
                        style: IskraType.caption.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                IskraIcon(IskraIcons.chevronRight, size: 20, color: t.text3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
