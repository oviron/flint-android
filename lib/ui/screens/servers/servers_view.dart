import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/views/proxies/group_chain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers_page.dart';
import 'servers_actions.dart';
import 'servers_logic.dart';
import 'servers_rows.dart';
import 'servers_search.dart';

/// The Servers tab: every group as an accordion row with one open, the route
/// strip, the routing mode, sort, search and the latency test.
class ServersView extends ConsumerStatefulWidget {
  const ServersView({super.key});

  @override
  ConsumerState<ServersView> createState() => _ServersViewState();
}

class _ServersViewState extends ConsumerState<ServersView> {
  // The group the user opened in this session; null defers to the profile.
  String? _chosen;
  bool _searching = false;
  final _query = TextEditingController();
  final _scroll = ScrollController();
  final _heads = <String, GlobalKey>{};
  final _testing = <String>{};
  static const _everyGroup = '';

  ServersActions get _actions => ref.read(serversActionsProvider);

  @override
  void initState() {
    super.initState();
    // Switching to «Всё через прокси» opens GLOBAL through the profile.
    ref.listenManual(
      currentProfileProvider.select((profile) => profile?.currentGroupName),
      (prev, next) {
        if (prev != next && next != _chosen) setState(() => _chosen = null);
      },
    );
    ref.listenManual(
      currentPageLabelProvider.select((label) => label == PageLabel.proxies),
      (prev, next) {
        if (prev == true && !next) _closeSearch();
      },
    );
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _setOpen(String name) {
    setState(() => _chosen = name);
    _actions.rememberOpenGroup(name);
  }

  void _toggle(String name, String? open) {
    if (open == name) {
      _setOpen('');
      return;
    }
    _setOpen(name);
    _reveal(name, jump: false);
  }

  void _jump(String name) {
    _closeSearch();
    _setOpen(name);
    _reveal(name, jump: true);
  }

  void _reveal(String name, {required bool jump}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _heads[name]?.currentContext;
      if (target == null || !target.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: IskraMotion.reduced(context)
              ? Duration.zero
              : IskraMotion.std,
          curve: IskraMotion.ease,
          alignmentPolicy: jump
              ? ScrollPositionAlignmentPolicy.explicit
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ),
      );
    });
  }

  Future<void> _test(List<Group> groups, String key) async {
    if (groups.isEmpty || !_testing.add(key)) return;
    setState(() {});
    try {
      await _actions.testGroups(groups);
    } finally {
      if (mounted) setState(() => _testing.remove(key));
    }
  }

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() {
    if (!_searching) return;
    _query.clear();
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = ref.watch(currentGroupsStateProvider).value;
    final all = ref.watch(groupsProvider);
    final selectedMap = ref.watch(selectedMapProvider);
    final stored = ref.watch(
      currentProfileProvider.select((profile) => profile?.currentGroupName),
    );
    final open = openGroupOf(visible, _chosen ?? stored);
    final isLoading = ref.watch(loadingProvider(LoadingTag.proxies));
    final body = _searching
        ? ServersSearchResults(
            query: _query,
            visible: visible,
            all: all,
            selectedMap: selectedMap,
            onOpen: _jump,
          )
        : _buildList(context, visible, all, selectedMap, open);
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: IskraScaffold(
        resizeToAvoidBottomInset: false,
        appBar: _searching
            ? ServersSearchBar(controller: _query, onClose: _closeSearch)
            : IskraAppBar(
                title: l10n.tabServers,
                root: true,
                actions: [
                  IskraIconButton(
                    icon: IskraIcons.search,
                    tooltip: l10n.srvSearch,
                    onPressed: _openSearch,
                  ),
                  const _SortButton(),
                  IskraIconButton(
                    icon: IskraIcons.layers,
                    tooltip: l10n.srvProviders,
                    onPressed: () => BaseNavigator.push<void>(
                      context,
                      const ProvidersPage(),
                    ),
                  ),
                ],
              ),
        body: Column(
          children: [
            if (isLoading)
              LinearProgressIndicator(
                minHeight: 2,
                color: context.iskra.accent,
                backgroundColor: Colors.transparent,
              ),
            Expanded(child: body),
          ],
        ),
        fab: _searching || visible.isEmpty
            ? null
            : _buildFab(l10n, visible, open),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<Group> visible,
    List<Group> all,
    Map<String, String> selectedMap,
    String? open,
  ) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final chain = activeChain(visible, all);
    final slivers = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s1,
          IskraSpace.s2,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: _Toolbar(
            mode: mode,
            groups: visible,
            open: open,
            onJump: _jump,
            onCollapse: open == null ? null : () => _setOpen(''),
          ),
        ),
      ),
      if (chain.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.pageX,
            IskraSpace.s3,
            IskraSpace.pageX,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Semantics(
              label: l10n.srvRoute,
              container: true,
              child: RouteStrip(
                links: [
                  for (var i = 0; i < chain.length; i++)
                    _stripLink(chain, i, visible),
                ],
              ),
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: IskraSpace.s4)),
    ];
    if (mode == Mode.direct) {
      slivers.add(
        SliverToBoxAdapter(
          child: EmptyState(
            icon: IskraIcons.direct,
            title: l10n.srvModeDirect,
            text: l10n.srvDirectText,
          ),
        ),
      );
    } else if (visible.isEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: EmptyState(
            icon: IskraIcons.server,
            title: l10n.srvEmptyTitle,
            text: l10n.srvEmptyText,
          ),
        ),
      );
    } else {
      final names = {for (final group in visible) group.name};
      for (var i = 0; i < visible.length; i++) {
        final group = visible[i];
        final last = i == visible.length - 1;
        final expanded = group.name == open;
        final route = routeOf(group, all: all, selectedMap: selectedMap);
        final members = expanded ? group.all : const <Proxy>[];
        slivers.add(
          SliverToBoxAdapter(
            child: CardSlice(
              top: i == 0,
              bottom: last && members.isEmpty,
              divider: i > 0,
              child: KeyedSubtree(
                key: _heads.putIfAbsent(group.name, GlobalKey.new),
                child: GroupHead(
                  group: group,
                  route: route,
                  all: all,
                  expanded: expanded,
                  onToggle: () => _toggle(group.name, open),
                  onTest: _testing.contains(group.name)
                      ? null
                      : () => _test([group], group.name),
                ),
              ),
            ),
          ),
        );
        if (members.isEmpty) continue;
        slivers.add(
          SliverList.builder(
            itemCount: members.length,
            itemBuilder: (_, j) {
              final proxy = members[j];
              return CardSlice(
                bottom: last && j == members.length - 1,
                child: MemberTile(
                  group: group,
                  proxy: proxy,
                  route: route,
                  all: all,
                  onOpen: names.contains(proxy.name) && proxy.name != group.name
                      ? () => _jump(proxy.name)
                      : null,
                ),
              );
            },
          ),
        );
      }
    }
    slivers.add(
      SliverToBoxAdapter(
        child: SizedBox(height: 96 + MediaQuery.paddingOf(context).bottom),
      ),
    );
    return CustomScrollView(controller: _scroll, slivers: slivers);
  }

  // A group link opens that group; the node at the end opens the group that
  // picked it.
  RouteStripLink _stripLink(List<String> chain, int i, List<Group> visible) {
    final target = i == chain.length - 1 && i > 0 ? chain[i - 1] : chain[i];
    final onScreen = visible.any((group) => group.name == target);
    return RouteStripLink(
      chain[i],
      onTap: onScreen ? () => _jump(target) : null,
    );
  }

  Widget _buildFab(AppLocalizations l10n, List<Group> visible, String? open) {
    final group = open == null ? null : visible.getGroup(open);
    final key = group?.name ?? _everyGroup;
    final busy = _testing.contains(key) || _testing.contains(_everyGroup);
    return Builder(
      builder: (context) => IskraFab(
        label: group == null
            ? l10n.latencyTest
            : '${l10n.latencyTest} · ${group.name}',
        icon: IskraIcons.bolt,
        onPressed: busy
            ? null
            : () => _test(group == null ? visible : [group], key),
        menuTooltip: l10n.srvTestAllTooltip,
        onMenu: group == null
            ? null
            : () async {
                final all = await showMenuBelow<bool>(context, [
                  IskraMenuItem(
                    value: true,
                    label: l10n.srvTestAll,
                    icon: IskraIcons.layers,
                    enabled: !_testing.contains(_everyGroup),
                  ),
                ], above: true);
                if (all == true) unawaited(_test(visible, _everyGroup));
              },
      ),
    );
  }
}

/// Opens an Iskra menu under [anchor], or over it with [above].
Future<T?> showMenuBelow<T>(
  BuildContext anchor,
  List<IskraMenuItem<T>> items, {
  bool above = false,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(anchor).overlay!.context.findRenderObject()! as RenderBox;
  final topLeft = box.localToGlobal(
    above ? Offset.zero : Offset(0, box.size.height),
    ancestor: overlay,
  );
  final rect = RelativeRect.fromRect(
    Rect.fromPoints(
      topLeft,
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    ),
    Offset.zero & overlay.size,
  );
  return showIskraMenu<T>(context: anchor, position: rect, items: items);
}

class _SortButton extends ConsumerWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sort = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.sortType),
    );
    return IskraMenuButton<ProxiesSortType>(
      icon: IskraIcons.sort,
      tooltip: l10n.srvSort(sortLabel(l10n, sort).toLowerCase()),
      items: [
        for (final type in ProxiesSortType.values)
          IskraMenuItem(
            value: type,
            label: sortLabel(l10n, type),
            selected: type == sort,
          ),
      ],
      onSelected: ref.read(serversActionsProvider).changeSort,
    );
  }
}

/// The mode chip, the group jump and «Свернуть все».
class _Toolbar extends ConsumerWidget {
  final Mode mode;
  final List<Group> groups;
  final String? open;
  final ValueChanged<String> onJump;
  final VoidCallback? onCollapse;

  const _Toolbar({
    required this.mode,
    required this.groups,
    required this.open,
    required this.onJump,
    required this.onCollapse,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: IskraSpace.s2,
            runSpacing: IskraSpace.s2,
            children: [
              Builder(
                builder: (anchor) => Semantics(
                  label: l10n.srvModeChip(modeLabel(l10n, mode)),
                  excludeSemantics: true,
                  button: true,
                  child: IskraChip(
                    label: modeLabel(l10n, mode),
                    icon: IskraIcons.route,
                    caret: true,
                    onTap: () async {
                      final next = await showMenuBelow<Mode>(anchor, [
                        for (final m in Mode.values)
                          IskraMenuItem(
                            value: m,
                            label: modeLabel(l10n, m),
                            selected: m == mode,
                          ),
                      ]);
                      if (next != null && next != mode) {
                        ref.read(serversActionsProvider).changeMode(next);
                      }
                    },
                  ),
                ),
              ),
              if (groups.isNotEmpty)
                Builder(
                  builder: (anchor) => IskraChip(
                    label: l10n.srvGroupsJump,
                    caret: true,
                    onTap: () async {
                      final name = await showMenuBelow<String>(anchor, [
                        for (final group in groups)
                          IskraMenuItem(
                            value: group.name,
                            label: group.name,
                            subtitle: groupTypeLabel(l10n, group.type),
                            selected: group.name == open,
                          ),
                      ]);
                      if (name != null) onJump(name);
                    },
                  ),
                ),
            ],
          ),
        ),
        if (groups.isNotEmpty)
          IskraIconButton(
            icon: IskraIcons.chevronUp,
            tooltip: l10n.srvCollapseAll,
            variant: IskraIconButtonVariant.muted,
            onPressed: onCollapse,
          ),
      ],
    );
  }
}
