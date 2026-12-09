import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';

// The edits the profile editor makes, each a pure step from one model to the
// next. Quick actions undo by applying another edit to the model as it is
// then, so an undo never throws away what changed in between.
//
// A rule list is addressed by [scenario]: null is the profile's own chain,
// a name is that scenario's rules.
extension RoutingEdits on RoutingModel {
  List<ScenarioRule> rulesIn(String? scenario) {
    if (scenario == null) return globalRules;
    for (final s in scenarios) {
      if (s.name == scenario) return s.rules;
    }
    return const [];
  }

  RoutingModel withRulesIn(String? scenario, List<ScenarioRule> rules) {
    if (scenario == null) return copyWith(globalRules: rules);
    return copyWith(
      scenarios: [
        for (final s in scenarios)
          if (s.name == scenario)
            Scenario(name: s.name, rules: rules, defaultDest: s.defaultDest)
          else
            s,
      ],
    );
  }

  // Names the rule at [index] so that it can be found again after other
  // edits: the rule and which of its equals it is, counted from the top.
  RuleRef ruleRef(String? scenario, int index) =>
      _refAt(rulesIn(scenario), index);

  // Where the rule at [index] stands; with [to], where it would stand moved
  // there.
  RuleSpot ruleSpot(String? scenario, int index, {int? to}) {
    final rest = List.of(rulesIn(scenario));
    var rule = rest.removeAt(index);
    if (to != null) rule = ruleMovedTo(scenario, index, to);
    return _spotIn(rest, to ?? index, rule, chain: scenario == null);
  }

  // The rule at [from] as it is once moved to [to]: dragged below an ordinary
  // rule it no longer outranks the app routes, and one for a single address
  // dragged above a rule that does outranks them too.
  ScenarioRule ruleMovedTo(String? scenario, int from, int to) {
    final rest = List.of(rulesIn(scenario));
    final rule = rest.removeAt(from);
    if (scenario != null || !isAddressRule(rule)) {
      return rule;
    }
    bool has(Iterable<ScenarioRule> rules, RuleTier tier) =>
        rules.any((r) => ruleTier(r) == tier);
    if (has(rest.take(to), RuleTier.policy)) {
      return ruleWithPriority(rule, false);
    }
    if (has(rest.skip(to), RuleTier.priority)) {
      return ruleWithPriority(rule, true);
    }
    return rule;
  }

  RoutingModel withoutRule(String? scenario, RuleRef ref) {
    final rules = List.of(rulesIn(scenario));
    final i = _find(rules, ref);
    return i == -1 ? this : withRulesIn(scenario, rules..removeAt(i));
  }

  // Adds [rule] at [spot], or last of its tier when its neighbours are gone.
  RoutingModel withRuleAt(String? scenario, RuleSpot spot, ScenarioRule rule) {
    final rules = List.of(rulesIn(scenario));
    rules.insert(_placeIn(rules, spot, rule, chain: scenario == null), rule);
    return withRulesIn(scenario, rules);
  }

  RoutingModel withRuleAdded(String? scenario, ScenarioRule rule) =>
      withRulesIn(scenario, [...rulesIn(scenario), rule]);

  // Puts [rule] at [spot] in place of the one [ref] names, if it is there.
  RoutingModel withRuleMoved(
    String? scenario,
    RuleRef ref,
    RuleSpot spot,
    ScenarioRule rule,
  ) => _moved(scenario, ref, spot, rule)?.model ?? this;

  ({RoutingModel model, int index})? _moved(
    String? scenario,
    RuleRef ref,
    RuleSpot spot,
    ScenarioRule rule,
  ) {
    final rules = List.of(rulesIn(scenario));
    final from = _find(rules, ref);
    if (from == -1) return null;
    rules.removeAt(from);
    final to = _placeIn(rules, spot, rule, chain: scenario == null);
    rules.insert(to, rule);
    return (model: withRulesIn(scenario, rules), index: to);
  }

  // Drags the rule at [from] to [to]: the change and what takes it back. It
  // lands as near as its tier lets it; null when that is where it was.
  ({RuleChange change, RuleChange undo})? ruleDrag(
    String? scenario,
    int from,
    int to,
  ) {
    final ref = ruleRef(scenario, from);
    final rule = ruleMovedTo(scenario, from, to);
    final there = ruleSpot(scenario, from, to: to);
    final back = ruleSpot(scenario, from);
    final moved = _moved(scenario, ref, there, rule)!;
    if (moved.index == from && ruleTier(rule) == ruleTier(ref.rule)) {
      return null;
    }
    final landed = moved.model.ruleRef(scenario, moved.index);
    return (
      change: (m) => m.withRuleMoved(scenario, ref, there, rule),
      undo: (m) => m.withRuleMoved(scenario, landed, back, ref.rule),
    );
  }

  // Sends the rule [ref] names to [dest].
  RoutingModel withRuleDestination(
    String? scenario,
    RuleRef ref,
    Destination dest,
  ) {
    final rules = List.of(rulesIn(scenario));
    final i = _find(rules, ref);
    if (i == -1) return this;
    rules[i] = ruleWithDestination(rules[i], dest);
    return withRulesIn(scenario, rules);
  }

  // Adds a preset's rules to the profile's chain, skipping those it has.
  // Returns the rules that were added, so they can be taken out again.
  ({RoutingModel model, List<ScenarioRule> added}) withPreset(
    RulePreset preset,
  ) {
    final next = addRulePreset(globalRules, preset);
    return (
      model: copyWith(globalRules: next),
      added: next.sublist(globalRules.length),
    );
  }

  AppAssignment? appAssignment(String packageName) {
    for (final a in apps) {
      if (a.packageName == packageName) return a;
    }
    return null;
  }

  Destination appRoute(String packageName) =>
      appAssignment(packageName)?.dest ?? appDefault;

  // Sets where an app goes.
  RoutingModel withAppRoute(String packageName, Destination dest) => copyWith(
    apps: [
      for (final a in apps)
        if (a.packageName != packageName) a,
      if (!isPlainAppRoute(dest))
        AppAssignment(packageName: packageName, dest: dest),
    ],
  );

  RoutingModel withoutAppRoute(String packageName) => copyWith(
    apps: [
      for (final a in apps)
        if (a.packageName != packageName) a,
    ],
  );

  RoutingModel withoutAppRoutes() => copyWith(apps: const []);

  // Puts back the [routes] of apps that have none now; for undoing a reset.
  RoutingModel withAppRoutesRestored(List<AppAssignment> routes) => copyWith(
    apps: [
      for (final a in routes)
        if (appAssignment(a.packageName) == null) a,
      ...apps,
    ],
  );

  // Takes a tunnel mode switch from [before] to [after] back: the mode, its
  // app routes and «everything else», except what was changed since.
  RoutingModel withModeUndone({
    required RoutingModel before,
    required RoutingModel after,
  }) {
    bool changed(String packageName) =>
        appAssignment(packageName)?.dest !=
        after.appAssignment(packageName)?.dest;
    final undone = copyWith(
      tunnelMode: before.tunnelMode,
      degenerateBoth: before.degenerateBoth,
      apps: [
        for (final a in before.apps)
          if (!changed(a.packageName)) a,
        for (final a in apps)
          if (changed(a.packageName)) a,
      ],
    );
    return fallbackTarget == after.fallbackTarget
        ? undone.withFallbackOf(before)
        : undone;
  }

  // Collapses the both-lists state to the whitelist that actually runs
  // (include minus exclude): keeps the apps that enter the VPN.
  RoutingModel withBothListsNormalized() => copyWith(
    tunnelMode: TunnelMode.whitelist,
    degenerateBoth: false,
    apps: [
      for (final a in apps)
        if (a.dest is! ToBypass) a,
    ],
  );

  // The apps sent to [scenario], in the order the profile lists them.
  List<String> appsUsing(String scenario) => [
    for (final a in apps)
      if (a.dest case ToScenario(:final name) when name == scenario)
        a.packageName,
  ];

  // How many rules send traffic to [scenario], in the chain and in scenarios.
  int rulesUsing(String scenario) {
    bool hit(ScenarioRule r) => switch (ruleDestination(r)) {
      ToScenario(:final name) => name == scenario,
      _ => false,
    };
    return globalRules.where(hit).length +
        scenarios.fold(0, (n, s) => n + s.rules.where(hit).length);
  }

  // Where list [id] is used: in the profile's chain and in which scenarios.
  ({bool chain, List<String> scenarios}) listUsers(String id) {
    // A list rule sent to a group of the profile is kept raw; it counts too.
    bool hit(ScenarioRule r) => switch (readableRule(r)) {
      ListRule(:final listId) => listId == id,
      _ => false,
    };
    return (
      chain: globalRules.any(hit),
      scenarios: [
        for (final s in scenarios)
          if (s.rules.any(hit)) s.name,
      ],
    );
  }

  // Adds an empty scenario that sends what it does not match through the
  // VPN. The name becomes a key, so it is made unique.
  ({RoutingModel model, String name}) withNewScenario(String typed) {
    final name = uniqueRoutingName(routingSlug(typed), {
      for (final s in scenarios) s.name,
    });
    return (
      model: copyWith(
        scenarios: [
          ...scenarios,
          Scenario(name: name, rules: const [], defaultDest: toVpn),
        ],
      ),
      name: name,
    );
  }

  ({RoutingModel model, String name}) withScenarioRenamed(
    String from,
    String typed,
  ) {
    final name = uniqueRoutingName(routingSlug(typed), {
      for (final s in scenarios)
        if (s.name != from) s.name,
    });
    return (model: renameScenario(from, name), name: name);
  }

  // «Everything else» as another model of the profile has it: a destination,
  // a MATCH that names a group, or none at all; for undoing [withFallback].
  // «Через VPN» comes back as the very group it went to: taking the MATCH
  // away may have moved the exit (`exitGroupOf`), and the other rules keep
  // the groups they name now.
  RoutingModel withFallbackOf(RoutingModel other) {
    final moved = other.defaultRoute is ToVpn && other.exitGroup != exitGroup;
    return RoutingModel(
      exitGroup: exitGroup,
      lists: lists,
      scenarios: scenarios,
      apps: apps,
      globalRules: globalRules,
      defaultRoute: moved ? null : other.defaultRoute,
      terminalRaw: moved
          ? TypedRule(
              action: RuleAction.MATCH,
              value: '',
              target: other.exitGroup,
            )
          : other.terminalRaw,
      afterMatch: afterMatch,
      servers: servers,
      groups: groups,
      tunnelMode: tunnelMode,
      degenerateBoth: degenerateBoth,
    );
  }

  // Sets what a scenario does with traffic none of its rules matched; null
  // hands it back to the main rules.
  RoutingModel withScenarioDefault(String scenario, Destination? dest) =>
      copyWith(
        scenarios: [
          for (final s in scenarios)
            if (s.name == scenario)
              Scenario(name: s.name, rules: s.rules, defaultDest: dest)
            else
              s,
        ],
      );

  // Removes a scenario no app and no rule sends traffic to; one in use is
  // left as it is, since dropping it would silently reroute that traffic.
  RoutingModel withoutScenario(String scenario) {
    if (appsUsing(scenario).isNotEmpty || rulesUsing(scenario) > 0) {
      return this;
    }
    return copyWith(
      scenarios: [
        for (final s in scenarios)
          if (s.name != scenario) s,
      ],
    );
  }
}

// A rule and which of the rules equal to it, so one of two identical rules
// can be told from the other: what stands between them may conflict.
typedef RuleRef = ({ScenarioRule rule, int nth});

typedef RuleChange = RoutingModel Function(RoutingModel);

// A place between rules, by the rule before it and the rule after it. Only
// neighbours the file keeps in this order count: it writes the chain's rules
// by [RuleTier], whatever stands around them on the screen.
typedef RuleSpot = ({RuleRef? after, RuleRef? before});

RuleRef _refAt(List<ScenarioRule> rules, int index) => (
  rule: rules[index],
  nth: rules.take(index).where((r) => r == rules[index]).length,
);

int _find(List<ScenarioRule> rules, RuleRef ref) {
  var nth = ref.nth;
  for (var i = 0; i < rules.length; i++) {
    if (rules[i] == ref.rule && nth-- == 0) return i;
  }
  return -1;
}

// The place at [index] of [rest] for [rule], which is not among them.
RuleSpot _spotIn(
  List<ScenarioRule> rest,
  int index,
  ScenarioRule rule, {
  required bool chain,
}) {
  bool counts(ScenarioRule r) => !chain || ruleTier(r) == ruleTier(rule);
  RuleRef? after, before;
  for (var i = index - 1; i >= 0 && after == null; i--) {
    if (counts(rest[i])) after = _refAt(rest, i);
  }
  for (var i = index; i < rest.length && before == null; i++) {
    if (counts(rest[i])) before = _refAt(rest, i);
  }
  return (after: after, before: before);
}

// The index in [rules] a new [rule] at [spot] gets.
int _placeIn(
  List<ScenarioRule> rules,
  RuleSpot spot,
  ScenarioRule rule, {
  required bool chain,
}) =>
    _resolve(spot, rules) ??
    (chain ? _tierEnd(rules, ruleTier(rule)) : rules.length);

int? _resolve(RuleSpot spot, List<ScenarioRule> rules) {
  if (spot.after case final ref?) {
    final i = _find(rules, ref);
    if (i != -1) return i + 1;
  }
  if (spot.before case final ref?) {
    final i = _find(rules, ref);
    if (i != -1) return i;
  }
  return null;
}

// Where the file would put the last rule of [tier].
int _tierEnd(List<ScenarioRule> rules, RuleTier tier) {
  final later = rules.indexWhere((r) => ruleTier(r).index > tier.index);
  return later == -1 ? rules.length : later;
}

// Appends -2, -3, ... until the name is free. Sub-rule, group and server names
// key a map on write, so a collision would silently drop the earlier entry.
String uniqueRoutingName(String base, Set<String> taken) {
  var unique = base;
  var n = 2;
  while (taken.contains(unique)) {
    unique = '$base-${n++}';
  }
  return unique;
}

// A key for a list or scenario from its typed name. Letters and digits of any
// script stay (mihomo provider and sub-rule keys accept them), so a Cyrillic
// name stays readable.
String routingSlug(String name) {
  final base = name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return base.isEmpty ? 'list-${name.hashCode.abs()}' : base;
}
