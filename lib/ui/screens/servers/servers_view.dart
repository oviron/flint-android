import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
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

  // The node a jump should bring into view inside the opened group.
  String? _focusNode;
  final _focusKey = GlobalKey();

  // The member rows of the open group that are built now, by index.
  final _rows = <int, BuildContext>{};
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
    final block = _backBlock;
    // Providers cannot change while the tree is torn down.
    if (block != null) scheduleMicrotask(block.release);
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

  void _jump(String name, {String? node}) {
    _closeSearch();
    _focusNode = node;
    _setOpen(name);
    _reveal(name, jump: true, node: node);
  }

  Duration get _motion =>
      IskraMotion.reduced(context) ? Duration.zero : IskraMotion.std;

  void _reveal(String name, {required bool jump, String? node}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final head = _heads[name]?.currentContext;
      if (head == null || !head.mounted) return;
      await Scrollable.ensureVisible(
        head,
        duration: _motion,
        curve: IskraMotion.ease,
        alignmentPolicy: jump
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      if (node != null && mounted) await _revealNode(name, node);
    });
  }

  // Members are built lazily and their height follows the text size, so a
  // node far down the group is reached by steps: measure the rows built now,
  // jump past them by that measure, and repeat until the node's row exists.
  Future<void> _revealNode(String group, String node) async {
    final members =
        ref.read(currentGroupsStateProvider).value.getGroup(group)?.all ??
        const <Proxy>[];
    final index = members.indexWhere((proxy) => proxy.name == node);
    if (index < 0) return;
    for (var step = 0; step < 16 && mounted; step++) {
      final row = _focusKey.currentContext;
      if (row != null && row.mounted) {
        await Scrollable.ensureVisible(
          row,
          alignment: 0.3,
          duration: _motion,
          curve: IskraMotion.ease,
        );
        return;
      }
      final target = _estimateOffset(index);
      if (target == null) return;
      _scroll.jumpTo(target);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  // The scroll offset that puts member [index] near the top, from the rows
  // built now: the nearest one's exact offset plus the rows between at their
  // measured average height.
  double? _estimateOffset(int index) {
    if (!_scroll.hasClients || _rows.isEmpty) return null;
    final built = _rows.keys.toList()..sort();
    final anchor = index > built.last ? built.last : built.first;
    final box = _rows[anchor]!.findRenderObject();
    if (box is! RenderBox || !box.attached) return null;
    var total = 0.0;
    for (final context in _rows.values) {
      total += (context.findRenderObject()! as RenderBox).size.height;
    }
    final average = total / _rows.length;
    final at = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    final position = _scroll.position;
    return (at + (index - anchor) * average).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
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

  // The home screen hears the same back press that closes the search and
  // would leave the app; the block keeps it in until that press is handled.
  BackBlock? _backBlock;

  void _openSearch() {
    final block = ref.read(backBlockProvider.notifier);
    block.value = true;
    _backBlock = block;
    setState(() => _searching = true);
  }

  void _closeSearch() {
    if (!_searching) return;
    _query.clear();
    setState(() => _searching = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _releaseBack());
  }

  void _releaseBack() {
    if (_searching) return;
    _backBlock?.release();
    _backBlock = null;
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
    final chain = routeChain(mode, visible, all);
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
            onShowSelected: _showSelected(visible, all, selectedMap, open),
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
      final empty = _emptyState(l10n, all);
      if (empty != null) slivers.add(SliverToBoxAdapter(child: empty));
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
            itemCount: members.length + 1,
            itemBuilder: (_, j) {
              if (j == members.length) {
                return CardSlice(
                  bottom: last,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      IskraSpace.pageX,
                      IskraSpace.s1,
                      IskraSpace.pageX,
                      IskraSpace.s3,
                    ),
                    child: Text(
                      l10n.srvLatencyHint,
                      style: IskraType.caption.copyWith(
                        color: context.iskra.text2,
                      ),
                    ),
                  ),
                );
              }
              final proxy = members[j];
              return _RowProbe(
                index: j,
                rows: _rows,
                child: CardSlice(
                  child: MemberTile(
                    key: proxy.name == _focusNode ? _focusKey : null,
                    group: group,
                    proxy: proxy,
                    route: route,
                    all: all,
                    onOpen:
                        names.contains(proxy.name) && proxy.name != group.name
                        ? () => _jump(proxy.name)
                        : null,
                  ),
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

  // A group link opens that group; a node opens the group that picked it,
  // scrolled to the node.
  // Why rule or global mode shows no group. Servers in hidden groups still
  // carry the traffic; only the core's answer tells a profile has none, and
  // until it comes nothing is said.
  EmptyState? _emptyState(AppLocalizations l10n, List<Group> all) {
    final profileId = ref.watch(
      currentProfileProvider.select((profile) => profile?.id),
    );
    if (profileId == null) {
      return EmptyState(
        icon: IskraIcons.server,
        title: l10n.srvEmptyTitle,
        text: l10n.srvEmptyText,
      );
    }
    if (all.hasProxy) {
      return EmptyState(
        icon: IskraIcons.server,
        title: l10n.srvHiddenGroupsTitle,
        text: l10n.srvHiddenGroupsText,
      );
    }
    if (ref.watch(groupsReadForProvider) != profileId) return null;
    return EmptyState(
      icon: IskraIcons.server,
      title: l10n.srvNoServersTitle,
      text: l10n.srvNoServersText,
    );
  }

  RouteStripLink _stripLink(List<String> chain, int i, List<Group> visible) {
    bool onScreen(String name) => visible.any((group) => group.name == name);
    final link = chain[i];
    if (onScreen(link)) {
      return RouteStripLink(link, onTap: () => _jump(link));
    }
    final picker = i > 0 ? chain[i - 1] : null;
    return RouteStripLink(
      link,
      onTap: picker != null && onScreen(picker)
          ? () => _jump(picker, node: link)
          : null,
    );
  }

  // Brings the node the open group goes through into view.
  VoidCallback? _showSelected(
    List<Group> visible,
    List<Group> all,
    Map<String, String> selectedMap,
    String? open,
  ) {
    final group = open == null ? null : visible.getGroup(open);
    if (group == null) return null;
    final choice = routeOf(group, all: all, selectedMap: selectedMap).choice;
    if (!group.all.any((proxy) => proxy.name == choice)) return null;
    return () => _jump(group.name, node: choice);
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

// Lines the first row of chips up with the 48 px buttons beside them.
const _chipInset = (IskraSize.touch - IskraSize.chip) / 2;

/// The mode chip, the group jump and «Свернуть все».
class _Toolbar extends ConsumerWidget {
  final Mode mode;
  final List<Group> groups;
  final String? open;
  final ValueChanged<String> onJump;
  final VoidCallback? onCollapse;
  final VoidCallback? onShowSelected;

  const _Toolbar({
    required this.mode,
    required this.groups,
    required this.open,
    required this.onJump,
    required this.onCollapse,
    required this.onShowSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // On a narrow screen or with large text a chip that does not fit
        // goes to the next line whole, never cut under the buttons.
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: _chipInset),
            child: Wrap(
              spacing: IskraSpace.s2,
              runSpacing: IskraSpace.s2,
              children: [
                Builder(
                  builder: (anchor) {
                    Future<void> pick() async {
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
                    }

                    // The label replaces the chip's semantics, so the tap is
                    // kept here for TalkBack.
                    return Semantics(
                      label: l10n.srvModeChip(modeLabel(l10n, mode)),
                      excludeSemantics: true,
                      button: true,
                      onTap: pick,
                      child: IskraChip(
                        label: modeLabel(l10n, mode),
                        icon: IskraIcons.route,
                        caret: true,
                        onTap: pick,
                      ),
                    );
                  },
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
        ),
        if (groups.isNotEmpty)
          IskraIconButton(
            icon: IskraIcons.checkCircle,
            tooltip: l10n.srvShowSelected,
            variant: IskraIconButtonVariant.muted,
            onPressed: onShowSelected,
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

/// Keeps [rows] in step with the member rows that are built.
class _RowProbe extends StatefulWidget {
  final int index;
  final Map<int, BuildContext> rows;
  final Widget child;

  const _RowProbe({
    required this.index,
    required this.rows,
    required this.child,
  });

  @override
  State<_RowProbe> createState() => _RowProbeState();
}

class _RowProbeState extends State<_RowProbe> {
  @override
  void initState() {
    super.initState();
    widget.rows[widget.index] = context;
  }

  @override
  void didUpdateWidget(_RowProbe old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      if (identical(old.rows[old.index], context)) old.rows.remove(old.index);
      widget.rows[widget.index] = context;
    }
  }

  @override
  void dispose() {
    if (identical(widget.rows[widget.index], context)) {
      widget.rows.remove(widget.index);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
