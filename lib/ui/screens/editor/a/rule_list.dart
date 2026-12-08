import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/app_route_sheet.dart';
import 'package:flint/ui/screens/editor/a/common.dart';
import 'package:flint/ui/screens/editor/a/labels.dart';
import 'package:flutter/material.dart';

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
  // Goes into the rows' keys: after a swipe the next row may hold an equal
  // rule in the same place, and it must not pass for the swiped one.
  int _swiped = 0;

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
        return widget.onFocusShown?.call();
      }
      final at = _scroll.position;
      if (at.pixels >= at.maxScrollExtent) return;
      _scroll.jumpTo(
        (at.pixels + at.viewportDimension).clamp(0, at.maxScrollExtent),
      );
    }
  }

  void _move(int from, int to) {
    final m = widget.model;
    final scenario = widget.scenario;
    final l10n = AppLocalizations.of(context);
    final ref = m.ruleRef(scenario, from);
    final there = m.ruleSpot(scenario, from, to: to);
    final back = m.ruleSpot(scenario, from);
    final moved = m.ruleMovedTo(scenario, from, to);
    final landed = m
        .withRuleMoved(scenario, ref, there, moved)
        .ruleRef(scenario, to);
    applyWithUndo(
      context,
      widget.profileId,
      change: (m) => m.withRuleMoved(scenario, ref, there, moved),
      undo: (m) => m.withRuleMoved(scenario, landed, back, ref.rule),
      message: l10n.edARuleMoved,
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
    // One kind of list whatever is in it, so the header keeps its state: the
    // search field lives there.
    return ReorderableListView.builder(
      scrollController: _scroll,
      padding: const EdgeInsets.only(bottom: 120),
      header: widget.header,
      footer: rules.isEmpty
          ? EmptyState(
              icon: IskraIcons.rules,
              title: l10n.edANoRules,
              text: widget.scenario == null ? l10n.edANoRulesText : null,
            )
          : shown.isEmpty
          ? EmptyState(title: l10n.edANothingFound)
          : null,
      buildDefaultDragHandles: false,
      itemCount: shown.length,
      onReorder: (from, to) {
        if (to > from) to -= 1;
        if (to != from) _move(from, to);
      },
      itemBuilder: (_, n) {
        final i = shown[n];
        return _RuleRow(
          key: ValueKey<(int, int, ScenarioRule)>((_swiped, i, rules[i])),
          profileId: widget.profileId,
          index: i,
          model: m,
          scenario: widget.scenario,
          first: n == 0,
          last: n == shown.length - 1,
          draggable: q.isEmpty,
          focusKey: i == widget.focus ? _focusKey : null,
          onSwiped: () => setState(() => _swiped++),
        );
      },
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
        if (dest != ruleDestination(rule)) _route(context, dest);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final dest = ruleDestination(rule);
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

// Routes a rule may take: scenarios only from the profile's chain, and not
// for a rule of several conditions.
List<Destination> ruleDestinations(
  RoutingModel model, {
  String? scenario,
  bool logic = false,
}) => [
  toVpn,
  toBypass,
  if (scenario == null && !logic)
    for (final s in model.scenarios) ToScenario(s.name),
  toBlock,
];

// A rule's sheet: where it sends traffic, and delete.
Future<_RuleSheetResult?> _showRuleSheet(
  BuildContext context, {
  required RoutingModel model,
  required ScenarioRule rule,
  required String? scenario,
}) {
  final l10n = AppLocalizations.of(context);
  final dest = ruleDestination(rule);
  return showIskraSheet<_RuleSheetResult>(
    context: context,
    title: _plainTitle(l10n, rule, model, localeCode(context)),
    crumb: ruleSubtitle(l10n, rule),
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dest != null)
          DestinationOptions(
            options: ruleDestinations(
              model,
              scenario: scenario,
              logic: rule is LogicRule,
            ),
            selected: dest,
            onSelected: (d) => Navigator.of(sheetContext).pop(_RouteRule(d)),
          ),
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
    if (scenario == null) return model.fallback;
    for (final s in model.scenarios) {
      if (s.name == scenario) return s.defaultDest;
    }
    return null;
  }

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final before = _current;
    final picked = await showIskraSheet<Destination>(
      context: context,
      title: l10n.edAEverythingElse,
      crumb: l10n.edAIfNothingMatched,
      builder: (sheetContext) => DestinationOptions(
        // Traffic nothing matched goes through the VPN or nowhere; a file's
        // own «direct» stays offered so it shows as chosen.
        options: [toVpn, if (before is ToBypass) toBypass, toBlock],
        selected: before,
        onSelected: (d) => Navigator.of(sheetContext).pop(d),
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
                  : l10n.edAIfNothingMatched,
              trailing: trailing,
              onTap: () => _pick(context),
            ),
          ],
        ),
      ],
    );
  }
}
