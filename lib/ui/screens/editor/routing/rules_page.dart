import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flint/ui/screens/editor/routing/rule_list.dart';
import 'package:flint/ui/screens/editor/routing/rule_new_sheet.dart';
import 'package:flint/ui/screens/editor/routing/scenario_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';
import 'package:flint/ui/screens/editor/common/text_sheet.dart';

enum RulesSegment { rules, scenarios, lists }

// The profile's rules, its scenarios and its lists, as three segments of one
// screen. «Everything else» stays pinned under the rules.
class RulesPage extends ConsumerStatefulWidget {
  final int profileId;
  final RulesSegment initial;

  // What to bring into view and point out: a rule or «Everything else», or a
  // scenario.
  final RulePlace? focus;
  final String? focusScenario;

  const RulesPage({
    super.key,
    required this.profileId,
    this.initial = RulesSegment.rules,
    this.focus,
    this.focusScenario,
  });

  @override
  ConsumerState<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends ConsumerState<RulesPage> {
  late RulesSegment _segment = widget.initial;
  bool _searching = false;
  final _search = TextEditingController();
  late RulePlace? _focus = widget.focus;
  late String? _focusScenario = widget.focusScenario;
  final _focusKey = GlobalKey();
  Timer? _focusTimer;

  // Once the target is on the screen, shows it for a while.
  void _focusShown() {
    _focusTimer ??= Timer(Spotlight.duration, () {
      if (mounted) setState(() => _focus = _focusScenario = null);
    });
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _newScenario() async {
    final l10n = AppLocalizations.of(context);
    final name = (await showTextSheet(
      context,
      title: l10n.edANewScenario,
      label: l10n.edAScenarioName,
      confirmLabel: l10n.edACreate,
    ))?.trim();
    if (name == null || name.isEmpty || !mounted) return;
    var created = '';
    final error = await ref
        .read(profileRoutingProvider(widget.profileId).notifier)
        .apply((m) {
          final r = m.withNewScenario(name);
          created = r.name;
          return r.model;
        });
    if (!mounted) return;
    if (error != null) {
      return showEditError(context, widget.profileId, error);
    }
    await _openScenario(created);
  }

  Future<void> _openScenario(String name) => BaseNavigator.push<void>(
    context,
    ScenarioPage(profileId: widget.profileId, name: name),
  );

  Future<void> _openList([String? id]) async {
    await IskraRoutes.openListForm(context, widget.profileId, listId: id);
    if (!mounted) return;
    await ref.read(profileRoutingProvider(widget.profileId).notifier).reload();
  }

  @override
  void initState() {
    super.initState();
    if (_focus is FallbackPlace) _focusShown();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final routing = ref.watch(profileRoutingProvider(widget.profileId));
    final m = routing.value;
    final label = profileLabel(ref, widget.profileId);
    final count = m == null
        ? null
        : switch (_segment) {
            RulesSegment.rules => l10n.edARulesCount(m.globalRules.length),
            RulesSegment.scenarios => l10n.edAScenariosCount(
              m.scenarios.length,
            ),
            RulesSegment.lists => l10n.edAListsCount(m.lists.length),
          };
    final onRules = _segment == RulesSegment.rules;
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edARules,
        subtitle: count == null ? label : '$label · $count',
        actions: [
          if (onRules)
            IskraIconButton(
              icon: _searching ? IskraIcons.close : IskraIcons.search,
              tooltip: _searching ? l10n.actionClose : l10n.edASearch,
              selected: _searching,
              onPressed: () => setState(() {
                _searching = !_searching;
                _search.clear();
              }),
            ),
        ],
      ),
      fab: m == null
          ? null
          : switch (_segment) {
              RulesSegment.rules => IskraFab(
                label: l10n.edANewRule,
                icon: IskraIcons.plus,
                onPressed: () =>
                    showNewRuleSheet(context, profileId: widget.profileId),
              ),
              RulesSegment.scenarios => IskraFab(
                label: l10n.edANewScenario,
                icon: IskraIcons.plus,
                onPressed: _newScenario,
              ),
              RulesSegment.lists => IskraFab(
                label: l10n.edANewList,
                icon: IskraIcons.plus,
                onPressed: _openList,
              ),
            },
      bottom: m != null && onRules
          ? FallbackDock(
              profileId: widget.profileId,
              model: m,
              focused: _focus is FallbackPlace,
            )
          : null,
      body: routingBody(context, routing, (m) => _body(l10n, m)),
    );
  }

  Widget _body(AppLocalizations l10n, RoutingModel m) {
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        4,
        IskraSpace.pageX,
        IskraSpace.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s4,
        children: [
          IskraSegmented<RulesSegment>(
            segments: [
              IskraSegment(value: RulesSegment.rules, label: l10n.edARules),
              IskraSegment(
                value: RulesSegment.scenarios,
                label: l10n.edASegScenarios,
              ),
              IskraSegment(value: RulesSegment.lists, label: l10n.edASegLists),
            ],
            value: _segment,
            onChanged: (s) => setState(() {
              _segment = s;
              _focus = _focusScenario = null;
              _searching = false;
              _search.clear();
            }),
          ),
          EditorHint(switch (_segment) {
            RulesSegment.rules => l10n.edARulesHint,
            RulesSegment.scenarios => l10n.edAScenariosHint,
            RulesSegment.lists => l10n.edAListsHint,
          }),
          if (_searching)
            IskraSearchField(
              hint: l10n.edASearchRules,
              controller: _search,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
        ],
      ),
    );
    return switch (_segment) {
      RulesSegment.rules => RuleList(
        profileId: widget.profileId,
        scenario: null,
        model: m,
        query: _search.text,
        focus: switch (_focus) {
          ChainPlace(:final index) => index,
          _ => null,
        },
        onFocusShown: _focusShown,
        header: header,
      ),
      RulesSegment.scenarios => _scenarios(l10n, m, header),
      RulesSegment.lists => _lists(l10n, m, header),
    };
  }

  Widget _scenarios(AppLocalizations l10n, RoutingModel m, Widget header) {
    if (_focusScenario != null && _focusTimer == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _focusKey.currentContext;
        if (!mounted || target == null) return;
        _focusShown();
        Scrollable.ensureVisible(target, alignment: 0.4);
      });
    }
    final labels = appLabels(ref);
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        header,
        if (m.scenarios.isEmpty)
          EmptyState(icon: IskraIcons.route, title: l10n.edANoScenarios)
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
            child: IskraCardList(
              children: [
                for (final s in m.scenarios)
                  Spotlight(
                    key: s.name == widget.focusScenario ? _focusKey : null,
                    on: s.name == _focusScenario,
                    child: IskraRow(
                      icon: IskraIcons.route,
                      title: s.name,
                      subtitle: _scenarioLine(l10n, m, s.name, labels),
                      trailing: const IskraTrailing.chevron(),
                      onTap: () => _openScenario(s.name),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _lists(AppLocalizations l10n, RoutingModel m, Widget header) {
    final counts = _ruleCounts();
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        header,
        if (m.lists.isEmpty)
          EmptyState(icon: IskraIcons.list, title: l10n.edANoLists2)
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
            child: IskraCardList(
              children: [
                for (final l in m.lists)
                  IskraRow(
                    icon: l.kind == ListKind.paste
                        ? IskraIcons.clipboard
                        : IskraIcons.link,
                    title: l.name,
                    subtitle: listLines(l10n, m, l, counts[l.id]),
                    trailing: const IskraTrailing.chevron(),
                    onTap: () => _openList(l.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // Rules the core loaded for each list; known only for the running profile.
  Map<String, int> _ruleCounts() {
    final current = ref.watch(currentProfileIdProvider);
    if (current != widget.profileId) return const {};
    return {
      for (final p in ref.watch(providersProvider))
        if (p.type == 'Rule') p.name: p.count,
    };
  }
}

// «19 rules · used by Chrome, Edge».
String _scenarioLine(
  AppLocalizations l10n,
  RoutingModel m,
  String name,
  Map<String, String> labels,
) {
  final rules = m.rulesUsing(name);
  final users = [
    for (final p in m.appsUsing(name)) appTitle(labels, p),
    if (rules > 0) l10n.edARulesCount(rules),
  ];
  return [
    l10n.edARulesCount(m.rulesIn(name).length),
    if (users.isEmpty) l10n.edANotUsed else l10n.edAUsedBy(users.join(', ')),
  ].join(' · ');
}

// «Domains · 72946 rules» and «Own link · used in browser-route».
String listLines(
  AppLocalizations l10n,
  RoutingModel m,
  RoutingList l,
  int? count,
) {
  final kind = switch (l.behavior) {
    'ipcidr' => l10n.edAListIps,
    'classical' => l10n.edAListMixed,
    _ => l10n.edAListDomains,
  };
  // A pasted list carries its entries; the core knows the size of the others.
  final size = l.kind == ListKind.paste ? l.payload.length : count;
  final uses = listUses(m, l.id);
  final where = [
    if (uses.any((u) => u.scenario == null)) l10n.edAListInRules,
    ...{for (final u in uses) ?u.scenario},
  ];
  return [
    [kind, if (size != null) l10n.edBEntryCount(size)].join(' · '),
    [
      switch (l) {
        RoutingList(kind: ListKind.paste) => l10n.edAListPasted,
        RoutingList(url: null) => l10n.edAFile,
        _ => l10n.edAListOwnLink,
      },
      if (where.isEmpty)
        l10n.edANotUsed
      else
        l10n.edAListUsedIn(where.join(', ')),
    ].join(' · '),
  ].join('\n');
}
