import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/app_route_sheet.dart';
import 'package:flint/ui/screens/editor/routing/common.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flint/ui/screens/editor/routing/pick_sheet.dart';
import 'package:material_ui/material_ui.dart';

// The rules of the profile's chain ([scenario] null) or of a scenario, top to
// bottom. Dragging reorders, a swipe deletes, the pill or a tap opens the
// rule's sheet; each applies at once with «Отменить».
class RuleList extends StatefulWidget {
  final int profileId;
  final String? scenario;
  final RoutingModel model;
  final String query;

  // The rule to scroll to and point out; [onFocusShown] once it is there.
  final int? focus;
  final VoidCallback? onFocusShown;

  // Scrolls with the rules, above them.
  final Widget header;

  const RuleList({
    super.key,
    required this.profileId,
    required this.scenario,
    required this.model,
    required this.header,
    this.query = '',
    this.focus,
    this.onFocusShown,
  });

  @override
  State<RuleList> createState() => _RuleListState();
}

class _RuleListState extends State<RuleList> {
  // How often each row was swiped away. A swipe the change does not take
  // out (a refused or no-op change) leaves its row in the list, and a
  // dismissed row cannot stay: it is built anew under the next count.
  final _swipes = <(int, ScenarioRule), int>{};

  final _scroll = ScrollController();
  final _focusKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.focus != null) _showFocus();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Rows are built only near the screen, so goes down a screen at a time
  // until the one to show is there.
  Future<void> _showFocus() async {
    while (true) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      if (_focusKey.currentContext case final target? when target.mounted) {
        await Scrollable.ensureVisible(target, alignment: 0.4);
        if (mounted) widget.onFocusShown?.call();
        return;
      }
      final at = _scroll.position;
      if (at.pixels >= at.maxScrollExtent) return;
      _scroll.jumpTo(
        (at.pixels + at.viewportDimension).clamp(0, at.maxScrollExtent),
      );
    }
  }

  // A row is the line of the file its rule came from, so after a swipe an
  // equal rule moving up into its place is not taken for the swiped one. A
  // rule not in the file yet goes by its place.
  static (int, ScenarioRule) _rowId(ScenarioRule rule, int index) =>
      (rule.origin?.line ?? -1 - index, rule);

  void _move(int from, int to) {
    final drag = widget.model.ruleDrag(widget.scenario, from, to);
    if (drag == null) return;
    applyWithUndo(
      context,
      widget.profileId,
      change: drag.change,
      undo: drag.undo,
      message: AppLocalizations.of(context).edARuleMoved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = localeCode(context);
    final m = widget.model;
    final rules = m.rulesIn(widget.scenario);
    final q = widget.query.trim().toLowerCase();
    final shown = [
      for (var i = 0; i < rules.length; i++)
        if (q.isEmpty ||
            _plainTitle(l10n, rules[i], m, locale).toLowerCase().contains(q))
          i,
    ];
    Widget row(BuildContext _, int n) {
      final i = shown[n];
      final id = _rowId(rules[i], i);
      return _RuleRow(
        key: ValueKey((id, _swipes[id] ?? 0)),
        profileId: widget.profileId,
        index: i,
        model: m,
        scenario: widget.scenario,
        first: n == 0,
        last: n == shown.length - 1,
        draggable: q.isEmpty,
        focusKey: i == widget.focus ? _focusKey : null,
        onSwiped: () =>
            setState(() => _swipes.update(id, (n) => n + 1, ifAbsent: () => 1)),
      );
    }

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        // In the tree whatever is below it, so the search field in it keeps
        // what was typed.
        SliverToBoxAdapter(child: widget.header),
        // Found rules are not all the rules, so they cannot be reordered, by
        // a screen reader either.
        if (q.isEmpty)
          SliverReorderableList(
            itemCount: shown.length,
            itemBuilder: row,
            onReorderItem: (from, to) {
              if (to != from) _move(from, to);
            },
            proxyDecorator: (child, _, _) => Material(
              type: MaterialType.transparency,
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: context.iskra.e2),
                child: child,
              ),
            ),
          )
        else
          SliverList.builder(itemCount: shown.length, itemBuilder: row),
        if (rules.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: IskraIcons.rules,
              title: l10n.edANoRules,
              text: widget.scenario == null ? l10n.edANoRulesText : null,
            ),
          )
        else if (shown.isEmpty)
          SliverToBoxAdapter(child: EmptyState(title: l10n.edANothingFound)),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }
}

// A rule's title without the invisible marks that let it wrap.
String _plainTitle(
  AppLocalizations l10n,
  ScenarioRule rule,
  RoutingModel model,
  String locale,
) => ruleTitle(l10n, rule, model, locale).replaceAll(wrapMark, '');

class _RuleRow extends StatelessWidget {
  final int profileId;
  final int index;
  final RoutingModel model;
  final String? scenario;
  final bool first;
  final bool last;
  final bool draggable;

  // Set on the row to point out.
  final GlobalKey? focusKey;
  final VoidCallback onSwiped;

  const _RuleRow({
    super.key,
    required this.profileId,
    required this.index,
    required this.model,
    required this.scenario,
    required this.first,
    required this.last,
    required this.draggable,
    required this.focusKey,
    required this.onSwiped,
  });

  ScenarioRule get rule => model.rulesIn(scenario)[index];

  void _delete(BuildContext context) {
    final ref = model.ruleRef(scenario, index);
    final spot = model.ruleSpot(scenario, index);
    applyWithUndo(
      context,
      profileId,
      change: (m) => m.withoutRule(scenario, ref),
      undo: (m) => m.withRuleAt(scenario, spot, ref.rule),
      message: AppLocalizations.of(context).edARuleDeleted,
    );
  }

  void _route(BuildContext context, Destination dest) {
    final l10n = AppLocalizations.of(context);
    final ref = model.ruleRef(scenario, index);
    final spot = model.ruleSpot(scenario, index);
    final routed = model
        .withRuleDestination(scenario, ref, dest)
        .ruleRef(scenario, index);
    applyWithUndo(
      context,
      profileId,
      change: (m) => m.withRuleDestination(scenario, ref, dest),
      // Back to its place too: a new route may have made it a safety rule,
      // which the file keeps first.
      undo: (m) => m.withRuleMoved(scenario, routed, spot, ref.rule),
      message: l10n.edARuleRouted(
        _plainTitle(l10n, rule, model, localeCode(context)),
        routeLabel(l10n, dest),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final picked = await _showRuleSheet(
      context,
      model: model,
      rule: rule,
      scenario: scenario,
    );
    if (!context.mounted) return;
    switch (picked) {
      case _DeleteRule():
        _delete(context);
      case _RouteRule(:final dest):
        if (dest != _ruleRoute(rule)) _route(context, dest);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final dest = _ruleRoute(rule);
    final raw = switch (rule) {
      RawScenarioRule(:final raw) => policyTargetOf(raw),
      _ => null,
    };
    final row = IskraRow(
      title: ruleTitle(l10n, rule, model, localeCode(context)),
      subtitle: [
        ruleSubtitle(l10n, rule),
        if (scenario == null &&
            model.apps.isNotEmpty &&
            ruleTier(rule) == RuleTier.priority)
          l10n.edAAboveApps,
      ].join(' · '),
      onTap: () => _open(context),
      trailing: switch ((dest, raw)) {
        (ToGroup(:final name), _) => IskraTrailing.widget(
          RoutePill(
            kind: RouteKind.scenario,
            label: name,
            onTap: () => _open(context),
          ),
        ),
        (final Destination d, _) => IskraTrailing.widget(
          routePill(d, onTap: () => _open(context)),
        ),
        (null, final String target) => IskraTrailing.widget(
          RoutePill(kind: RouteKind.scenario, label: target),
        ),
        _ => null,
      },
    );
    return Dismissible(
      key: ValueKey<Key?>(key),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: IskraSpace.pageX + 16),
        color: t.dangerSoft,
        child: IskraIcon(IskraIcons.trash, color: t.danger),
      ),
      onDismissed: (_) {
        onSwiped();
        _delete(context);
      },
      child: CardSlice(
        first: first,
        last: last,
        child: Spotlight(
          key: focusKey,
          on: focusKey != null,
          child: !draggable
              ? row
              : Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: row,
                    ),
                    // Over the row's own padding, to be wide enough to hit.
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: IskraSize.touch,
                      child: ReorderableDragStartListener(
                        index: index,
                        // For a screen reader the list gives the row itself
                        // the actions to move it.
                        child: ExcludeSemantics(
                          child: ColoredBox(
                            color: Colors.transparent,
                            child: Center(
                              child: IskraIcon(
                                IskraIcons.drag,
                                size: 24,
                                color: t.text3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

sealed class _RuleSheetResult {
  const _RuleSheetResult();
}

final class _RouteRule extends _RuleSheetResult {
  final Destination dest;

  const _RouteRule(this.dest);
}

final class _DeleteRule extends _RuleSheetResult {
  const _DeleteRule();
}

// Where a rule sends traffic, a group included; null for a line the editor
// does not understand.
Destination? _ruleRoute(ScenarioRule r) => ruleDestination(readableRule(r));

// Routes a rule may take: scenarios only from the profile's chain, and not
// for a rule of several conditions. Past [_mostGroups] groups only the one in
// use is among them; [pickRuleGroup] offers the rest.
({List<Destination> routes, bool moreGroups}) ruleDestinations(
  RoutingModel model, {
  required Destination? current,
  String? scenario,
  bool logic = false,
}) {
  final groups = _ruleGroups(model);
  final more = groups.length > _mostGroups;
  return (
    routes: [
      toVpn,
      toBypass,
      toBlock,
      if (scenario == null && !logic)
        for (final s in model.scenarios) ToScenario(s.name),
      for (final g in groups)
        if (!more || current == ToGroup(g)) ToGroup(g),
      // A hidden group or a node the file names.
      if (current case ToGroup(:final name) when !groups.contains(name))
        current,
    ],
    moreGroups: more,
  );
}

const _mostGroups = 6;

// The profile's groups a rule may be sent to. The exit group is «Через VPN»
// already, and a hidden group is not for picking.
List<String> _ruleGroups(RoutingModel m) => [
  for (final g in m.groups)
    if (g.name != m.exitGroup &&
        !switch (g) {
          SmartGroup(:final hidden) => hidden,
          RawGroup(:final spec) => spec.hidden,
        })
      g.name,
];

Future<Destination?> pickRuleGroup(
  BuildContext context,
  RoutingModel model,
) async {
  final picked = await showPickSheet(
    context,
    title: AppLocalizations.of(context).srvGroupsJump,
    options: [for (final g in _ruleGroups(model)) (value: g, label: g)],
  );
  return picked == null ? null : ToGroup(picked);
}

// A rule's sheet: where it sends traffic, and delete.
Future<_RuleSheetResult?> _showRuleSheet(
  BuildContext context, {
  required RoutingModel model,
  required ScenarioRule rule,
  required String? scenario,
}) {
  final l10n = AppLocalizations.of(context);
  final dest = _ruleRoute(rule);
  final (:routes, :moreGroups) = ruleDestinations(
    model,
    current: dest,
    scenario: scenario,
    logic: readableRule(rule) is LogicRule,
  );
  return showIskraSheet<_RuleSheetResult>(
    context: context,
    title: _plainTitle(l10n, rule, model, localeCode(context)),
    crumb: ruleSubtitle(l10n, rule),
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dest != null) ...[
          DestinationOptions(
            options: routes,
            selected: dest,
            onSelected: (d) => Navigator.of(sheetContext).pop(_RouteRule(d)),
          ),
          if (moreGroups)
            IskraRow(
              title: l10n.srvGroupsJump,
              icon: IskraIcons.route,
              iconStyle: IskraRowIcon.plain,
              trailing: const IskraTrailing.chevron(),
              onTap: () async {
                final group = await pickRuleGroup(sheetContext, model);
                if (group == null || !sheetContext.mounted) return;
                Navigator.of(sheetContext).pop(_RouteRule(group));
              },
            ),
        ],
        IskraRow(
          title: l10n.edADeleteRule,
          icon: IskraIcons.trash,
          iconStyle: IskraRowIcon.plain,
          danger: true,
          onTap: () => Navigator.of(sheetContext).pop(const _DeleteRule()),
        ),
      ],
    ),
  );
}

// The pinned last row: where traffic goes when no rule matched. In the
// profile's chain it is the terminal MATCH; in a scenario, the scenario's
// own default, or on to the main rules when it has none.
class FallbackDock extends StatelessWidget {
  final int profileId;
  final RoutingModel model;
  final String? scenario;

  // Points the row out.
  final bool focused;

  const FallbackDock({
    super.key,
    required this.profileId,
    required this.model,
    this.scenario,
    this.focused = false,
  });

  Destination? get _current {
    if (scenario == null) return model.defaultRoute;
    for (final s in model.scenarios) {
      if (s.name == scenario) return s.defaultDest;
    }
    return null;
  }

  String? get _spare => scenario == null ? model.spareFallback : null;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final before = _current;
    final picked = await showIskraSheet<Destination>(
      context: context,
      title: l10n.edAEverythingElse,
      crumb: l10n.edAIfNothingMatched,
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DestinationOptions(
            // Traffic nothing matched goes through the VPN or nowhere; a
            // file's own «direct» stays offered so it shows as chosen.
            options: [toVpn, if (before is ToBypass) toBypass, toBlock],
            selected: before,
            onSelected: (d) => Navigator.of(sheetContext).pop(d),
          ),
          if (_spare case final spare?) ...[
            const SizedBox(height: IskraSpace.s3),
            EditorHint(l10n.edASpareMatchHint(spare)),
          ],
        ],
      ),
    );
    if (picked == null || picked == before || !context.mounted) return;
    final scenario = this.scenario;
    await applyWithUndo(
      context,
      profileId,
      change: (m) => scenario == null
          ? m.withFallback(picked)
          : m.withScenarioDefault(scenario, picked),
      undo: (m) => scenario == null
          ? m.withFallbackOf(model)
          : m.withScenarioDefault(scenario, before),
      message: l10n.edARuleRouted(
        l10n.edAEverythingElse,
        routeLabel(l10n, picked),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final current = _current;
    final target = scenario == null ? model.fallbackTarget : null;
    // A scenario without its own default hands the traffic back to the
    // main rules; a chain without MATCH sends it direct, as mihomo does.
    final fallsThrough = scenario != null && current == null;
    final IskraTrailing trailing = switch ((current, target)) {
      (final Destination d, _) => IskraTrailing.widget(
        routePill(d, onTap: () => _pick(context)),
      ),
      (null, final String group) => IskraTrailing.widget(
        RoutePill(
          kind: RouteKind.scenario,
          label: group,
          onTap: () => _pick(context),
        ),
      ),
      _ when fallsThrough => const IskraTrailing.chevron(),
      _ => IskraTrailing.widget(
        routePill(toBypass, onTap: () => _pick(context)),
      ),
    };
    return IskraDock(
      children: [
        IskraCardList(
          borderColor: focused ? t.accent : t.lineStrong,
          children: [
            IskraRow(
              title: l10n.edAEverythingElse,
              subtitle: fallsThrough
                  ? l10n.edAFallThrough
                  : [
                      l10n.edAIfNothingMatched,
                      if (_spare case final spare?) l10n.edASpareMatch(spare),
                    ].join('\n'),
              trailing: trailing,
              onTap: () => _pick(context),
            ),
          ],
        ),
      ],
    );
  }
}
