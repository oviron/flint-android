import 'package:flint/common/group_chain.dart';
import 'package:flint/common/l10n_labels.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';

import 'servers_logic.dart';
import 'servers_rows.dart';

/// The app bar while searching: back and the search field.
class ServersSearchBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final VoidCallback onClose;

  const ServersSearchBar({
    super.key,
    required this.controller,
    required this.onClose,
  });

  @override
  Size get preferredSize => const Size.fromHeight(IskraSize.appBar);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: IskraSize.appBar,
          child: Padding(
            padding: const EdgeInsets.only(
              left: IskraSpace.s1,
              right: IskraSpace.s3,
            ),
            child: Row(
              children: [
                IskraIconButton(
                  icon: IskraIcons.back,
                  tooltip: l10n.srvSearchClose,
                  onPressed: onClose,
                ),
                const SizedBox(width: IskraSpace.s1),
                Expanded(
                  child: IskraSearchField(
                    hint: l10n.srvSearchHint,
                    controller: controller,
                    autofocus: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nodes matching the query in every group, each under its group with what
/// that group uses now; a node can be chosen or pinned right here.
class ServersSearchResults extends StatelessWidget {
  final TextEditingController query;
  final List<Group> visible;
  final List<Group> all;
  final Map<String, String> selectedMap;

  /// Leaves the search and opens the group.
  final ValueChanged<String> onOpen;

  const ServersSearchResults({
    super.key,
    required this.query,
    required this.visible,
    required this.all,
    required this.selectedMap,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: query,
      builder: (context, value, _) => _results(context, value.text),
    );
  }

  Widget _results(BuildContext context, String text) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final hits = searchGroups(visible, text);
    if (hits.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            icon: IskraIcons.search,
            title: text.trim().isEmpty ? l10n.srvSearch : l10n.srvSearchEmpty,
            text: l10n.srvSearchEmptyText,
          ),
        ],
      );
    }
    final nodes = nodesAmong(
      [
        for (final group in hits)
          for (final proxy in group.all) proxy.name,
      ],
      {for (final group in all) group.name},
    ).length;
    final names = {for (final group in visible) group.name};
    final hint = IskraType.caption.copyWith(color: t.text2);
    final media = MediaQuery.of(context);
    // Built lazily: one letter can match thousands of nodes. The keyboard
    // covers the page, so the end of the list clears it.
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.pageX + IskraSpace.s1,
            IskraSpace.s1,
            IskraSpace.pageX + IskraSpace.s1,
            0,
          ),
          sliver: SliverToBoxAdapter(
            // Found groups alone are no nodes to count.
            child: nodes == 0
                ? const SizedBox.shrink()
                : Text(
                    '${l10n.srvNodeCount(nodes)} ${l10n.srvSearchInGroups(hits.length)}',
                    style: hint,
                  ),
          ),
        ),
        for (final group in hits) ..._groupSlivers(context, group, names, text),
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                IskraSpace.s6 + media.padding.bottom + media.viewInsets.bottom,
          ),
        ),
      ],
    );
  }

  List<Widget> _groupSlivers(
    BuildContext context,
    Group group,
    Set<String> names,
    String text,
  ) {
    final route = routeOf(group, all: all, selectedMap: selectedMap);
    final members = group.all;
    return [
      SliverToBoxAdapter(child: _groupLine(context, group, route.choice)),
      SliverList.builder(
        itemCount: members.length,
        itemBuilder: (_, j) {
          final proxy = members[j];
          return CardSlice(
            top: j == 0,
            bottom: j == members.length - 1,
            divider: j > 0,
            child: MemberTile(
              group: group,
              proxy: proxy,
              route: route,
              all: all,
              highlight: text,
              onOpen: names.contains(proxy.name) && proxy.name != group.name
                  ? () => onOpen(proxy.name)
                  : null,
            ),
          );
        },
      ),
    ];
  }

  Widget _groupLine(BuildContext context, Group group, String now) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final hint = IskraType.caption.copyWith(color: t.text2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX + IskraSpace.s1,
        IskraSpace.s5,
        IskraSpace.pageX + IskraSpace.s1,
        IskraSpace.s2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: IskraSpace.s2,
              children: [
                Flexible(
                  child: Text(
                    group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IskraType.titleS.copyWith(color: t.text),
                  ),
                ),
                IskraBadge(groupTypeLabel(l10n, group.type), outlined: true),
              ],
            ),
          ),
          if (now.isNotEmpty) ...[
            const SizedBox(width: IskraSpace.s3),
            Flexible(
              child: Text(
                '${l10n.groupNow} $now',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: hint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
