import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/app_route_sheet.dart';
import 'package:flint/ui/screens/editor/a/common.dart';
import 'package:flint/ui/screens/editor/a/labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The rules of the profile's chain ([scenario] null) or of a scenario, top to
// bottom. Dragging reorders, a swipe deletes, the pill or a tap opens the
// rule's sheet; each applies at once with «Отменить».
class RuleList extends ConsumerWidget {
  final int profileId;
  final String? scenario;
  final RoutingModel model;
  final String query;

  // Scrolls with the rules, above them.
  final Widget header;

  const RuleList({
    super.key,
    required this.profileId,
    required this.scenario,
    required this.model,
    required this.header,
    this.query = '',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = localeCode(context);
    final routing = ref.read(profileRoutingProvider(profileId).notifier);
    final rules = model.rulesIn(scenario);
    final q = query.trim().toLowerCase();
    final shown = [
      for (var i = 0; i < rules.length; i++)
        if (q.isEmpty ||
            ruleTitle(
              l10n,
              rules[i],
              model,
              locale,
            ).replaceAll('​', '').toLowerCase().contains(q))
          i,
    ];
    const padding = EdgeInsets.only(bottom: 120);
    final empty = rules.isEmpty
        ? EmptyState(
            icon: IskraIcons.rules,
            title: l10n.edANoRules,
            text: scenario == null ? l10n.edANoRulesText : null,
          )
        : shown.isEmpty
        ? EmptyState(title: l10n.edANothingFound)
        : null;
    if (empty != null) {
      return ListView(padding: padding, children: [header, empty]);
    }
    Widget row(int i, {required bool draggable}) => _RuleRow(
      key: ValueKey<(int, ScenarioRule)>((i, rules[i])),
      index: i,
      rule: rules[i],
      model: model,
      scenario: scenario,
      routing: routing,
      first: i == shown.first,
      last: i == shown.last,
      draggable: draggable,
    );
    if (q.isNotEmpty) {
      return ListView(
        padding: padding,
        children: [header, for (final i in shown) row(i, draggable: false)],
      );
    }
    return ReorderableListView.builder(
      padding: padding,
      header: header,
      buildDefaultDragHandles: false,
      itemCount: rules.length,
      onReorder: (from, to) {
        if (to > from) to -= 1;
        if (to == from) return;
        final rule = rules[from];
        applyWithUndo(
          context,
          routing,
          change: (m) => m.withRuleMoved(scenario, from, to),
          undo: (m) => m.withRuleMovedBack(scenario, rule, from),
          message: l10n.edARuleMoved,
        );
      },
      itemBuilder: (_, i) => row(i, draggable: true),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final int index;
  final ScenarioRule rule;
  final RoutingModel model;
  final String? scenario;
  final ProfileRouting routing;
  final bool first;
  final bool last;
  final bool draggable;

  const _RuleRow({
    super.key,
    required this.index,
    required this.rule,
    required this.model,
    required this.scenario,
    required this.routing,
    required this.first,
    required this.last,
    required this.draggable,
  });

  Future<void> _delete(BuildContext context) => applyWithUndo(
    context,
    routing,
    change: (m) => m.withoutRule(scenario, rule),
    undo: (m) => m.withRuleAt(scenario, index, rule),
    message: AppLocalizations.of(context).edARuleDeleted,
  );

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final before = ruleDestination(rule);
    final picked = await _showRuleSheet(
      context,
      model: model,
      rule: rule,
      scenario: scenario,
    );
    if (picked == null || !context.mounted) return;
    switch (picked) {
      case _DeleteRule():
        await _delete(context);
      case _RouteRule(:final dest) when before != null && dest != before:
        final moved = ruleWithDestination(rule, dest);
        await applyWithUndo(
          context,
          routing,
          change: (m) => m.withRuleDestination(scenario, rule, dest),
          undo: (m) => m.withRuleDestination(scenario, moved, before),
          message: l10n.edARuleRouted(
            ruleTitle(
              l10n,
              rule,
              model,
              localeCode(context),
            ).replaceAll('​', ''),
            routeLabel(l10n, dest),
          ),
        );
      case _RouteRule():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final dest = ruleDestination(rule);
    final raw = rule is RawScenarioRule
        ? policyTargetOf((rule as RawScenarioRule).raw)
        : null;
    final handle = IskraIcon(IskraIcons.drag, size: 24, color: t.text3);
    return Dismissible(
      key: ValueKey<(String, int, ScenarioRule)>(('swipe', index, rule)),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: IskraSpace.pageX + 16),
        color: t.dangerSoft,
        child: IskraIcon(IskraIcons.trash, color: t.danger),
      ),
      onDismissed: (_) => _delete(context),
      child: CardSlice(
        first: first,
        last: last,
        child: IskraRow(
          title: ruleTitle(l10n, rule, model, localeCode(context)),
          subtitle: ruleSubtitle(l10n, rule),
          leading: draggable
              ? ReorderableDragStartListener(index: index, child: handle)
              : null,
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
    title: ruleTitle(
      l10n,
      rule,
      model,
      localeCode(context),
    ).replaceAll('​', ''),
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
class FallbackDock extends ConsumerWidget {
  final int profileId;
  final RoutingModel model;
  final String? scenario;

  const FallbackDock({
    super.key,
    required this.profileId,
    required this.model,
    this.scenario,
  });

  Destination? get _current {
    if (scenario == null) return model.fallback;
    for (final s in model.scenarios) {
      if (s.name == scenario) return s.defaultDest;
    }
    return null;
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final before = _current;
    final terminal = model.terminalRaw;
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
      ref.read(profileRoutingProvider(profileId).notifier),
      change: (m) => scenario == null
          ? m.withFallback(picked)
          : m.withScenarioDefault(scenario, picked),
      undo: (m) => switch ((scenario, before, terminal)) {
        (null, final Destination d, _) => m.withFallback(d),
        (null, null, final RoutingRule raw) => m.withRawFallback(raw),
        (final String s, final Destination d, _) => m.withScenarioDefault(s, d),
        _ => null,
      },
      message: l10n.edARuleRouted(
        l10n.edAEverythingElse,
        routeLabel(l10n, picked),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final current = _current;
    final target = scenario == null ? model.fallbackTarget : null;
    // A scenario without its own default hands the traffic back to the
    // main rules; a chain without MATCH sends it direct, as mihomo does.
    final fallsThrough = scenario != null && current == null;
    final IskraTrailing trailing = switch ((current, target)) {
      (final Destination d, _) => IskraTrailing.widget(
        routePill(d, onTap: () => _pick(context, ref)),
      ),
      (null, final String group) => IskraTrailing.widget(
        RoutePill(
          kind: RouteKind.scenario,
          label: group,
          onTap: () => _pick(context, ref),
        ),
      ),
      _ when fallsThrough => const IskraTrailing.chevron(),
      _ => IskraTrailing.widget(
        routePill(toBypass, onTap: () => _pick(context, ref)),
      ),
    };
    return IskraDock(
      children: [
        IskraCardList(
          borderColor: t.lineStrong,
          children: [
            IskraRow(
              title: l10n.edAEverythingElse,
              subtitle: fallsThrough
                  ? l10n.edAFallThrough
                  : l10n.edAIfNothingMatched,
              trailing: trailing,
              onTap: () => _pick(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}
