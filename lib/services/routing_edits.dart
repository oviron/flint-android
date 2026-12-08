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

  RoutingModel withoutRuleAt(String? scenario, int index) {
    final rules = rulesIn(scenario);
    if (index < 0 || index >= rules.length) return this;
    return withRulesIn(scenario, List.of(rules)..removeAt(index));
  }

  // Puts [rule] back at [index], or as close to it as the list now allows.
  RoutingModel withRuleAt(String? scenario, int index, ScenarioRule rule) {
    final rules = rulesIn(scenario);
    return withRulesIn(
      scenario,
      List.of(rules)..insert(index.clamp(0, rules.length), rule),
    );
  }

  // Moves the rule at [from] so it ends up at [to].
  RoutingModel withRuleMoved(String? scenario, int from, int to) {
    final rules = List.of(rulesIn(scenario));
    if (from < 0 || from >= rules.length) return this;
    final rule = rules.removeAt(from);
    rules.insert(to.clamp(0, rules.length), rule);
    return withRulesIn(scenario, rules);
  }

  // Moves [rule] wherever it is now back to [index]; for undoing a move.
  RoutingModel withRuleMovedBack(String? scenario, ScenarioRule rule, int to) {
    final from = rulesIn(scenario).indexOf(rule);
    return from == -1 ? this : withRuleMoved(scenario, from, to);
  }

  // Sends the first rule equal to [rule] to [dest].
  RoutingModel withRuleDestination(
    String? scenario,
    ScenarioRule rule,
    Destination dest,
  ) {
    final rules = rulesIn(scenario);
    final i = rules.indexOf(rule);
    if (i == -1) return this;
    return withRulesIn(
      scenario,
      List.of(rules)..[i] = ruleWithDestination(rule, dest),
    );
  }

  // Removes the first rule equal to [rule]; for undoing an addition.
  RoutingModel withoutRule(String? scenario, ScenarioRule rule) {
    final i = rulesIn(scenario).indexOf(rule);
    return i == -1 ? this : withoutRuleAt(scenario, i);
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

  // Where an app with no route of its own goes in the current mode: only the
  // selected apps enter the tunnel in whitelist mode, every app otherwise.
  Destination get appDefault =>
      tunnelMode == TunnelMode.whitelist ? toBypass : toVpn;

  AppAssignment? appAssignment(String packageName) {
    for (final a in apps) {
      if (a.packageName == packageName) return a;
    }
    return null;
  }

  Destination appRoute(String packageName) =>
      appAssignment(packageName)?.dest ?? appDefault;

  // Sets where an app goes. Only routes that differ from the mode's default
  // are kept, so the list holds just what the person changed.
  RoutingModel withAppRoute(String packageName, Destination dest) => copyWith(
    apps: [
      for (final a in apps)
        if (a.packageName != packageName) a,
      if (dest != appDefault)
        AppAssignment(packageName: packageName, dest: dest),
    ],
  );

  RoutingModel withoutAppRoutes() => copyWith(apps: const []);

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
    bool hit(ScenarioRule r) => r is ListRule && r.listId == id;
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

  // «Everything else» back to a MATCH that names a group, as the profile had
  // it; for undoing [withFallback].
  RoutingModel withRawFallback(RoutingRule terminal) => RoutingModel(
    exitGroup: exitGroup,
    lists: lists,
    scenarios: scenarios,
    apps: apps,
    globalRules: globalRules,
    terminalRaw: terminal,
    servers: servers,
    groups: groups,
    tunnelMode: tunnelMode,
    degenerateBoth: degenerateBoth,
  );

  // Sets what a scenario does with traffic none of its rules matched.
  RoutingModel withScenarioDefault(String scenario, Destination dest) =>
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

// The rule-provider format a list URL points at, by its extension.
String listFormatFromUrl(String url) {
  final lower = url.toLowerCase();
  if (lower.endsWith('.mrs')) return 'mrs';
  if (lower.endsWith('.txt')) return 'text';
  return 'yaml';
}
