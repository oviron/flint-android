import 'package:flint/enum/enum.dart';
import 'package:flint/services/routing_model.dart';

import 'provider_spec.dart';
import 'rule_codec.dart';
import 'target_validation.dart';
import 'yaml_rules_io.dart';

class ReapplyResult {
  // Identical to the input `fresh` when nothing changed.
  final String content;

  // User app-rules the fresh sub lacked, re-added at front.
  final int overlaid;

  // User app-rules the fresh sub redefined; the user's target won.
  final int conflicts;

  // Apps sent to [exit] because their scenario or group could not be kept.
  final int rerouted;
  final String exit;

  final bool changed;

  const ReapplyResult({
    required this.content,
    required this.overlaid,
    required this.conflicts,
    required this.rerouted,
    required this.exit,
    required this.changed,
  });
}

// Rule identity for carry-across-refresh; tab separator is collision-safe
// (an enum token and a package name never contain a tab).
String? _appKey(RoutingRule r) {
  if (r is TypedRule && r.isAppRouting) return '${r.action.value}\t${r.value}';
  if (r is AppToSubRuleRoute) return 'PROCESS-NAME\t${r.packageName}';
  return null;
}

// What an update of a subscription keeps of the profile on the device: the
// routes of apps, the scenarios they go to with the lists those need, and
// which apps enter the tunnel. [previous] is the profile until now, [fresh]
// the download. [original] is the download before, when it is known: what
// differs from it is what the person changed.
//
// What is kept never leaves [fresh] with a rule that leads nowhere: the core
// would refuse the profile, and the VPN would stop.
ReapplyResult reapplyAppRouting({
  required String previous,
  required String fresh,
  String? original,
}) {
  final old = ProfileRulesDocument(previous);
  final next = ProfileRulesDocument(fresh);
  final base = original == null ? null : ProfileRulesDocument(original);
  final carry = _Carry(old, next, base, fresh);

  final prior = [
    for (final r in old.rules)
      if (_appKey(r) != null) r,
  ];
  carry.scenarios([
    for (final r in prior)
      if (r is AppToSubRuleRoute) r.subRuleName,
    if (base != null)
      for (final name in old.subRules.keys)
        if (!base.subRules.containsKey(name)) name,
  ]);

  final rules = List<RoutingRule>.of(next.rules);
  final index = <String, int>{
    for (final (i, r) in rules.indexed) ?_appKey(r): i,
  };
  final prepend = <RoutingRule>[];
  var conflicts = 0;
  for (final route in prior) {
    final intent = carry.appRoute(route);
    final at = index[_appKey(intent)!];
    if (at == null) {
      prepend.add(intent);
    } else if (rules[at] != intent) {
      rules[at] = intent;
      conflicts++;
    }
  }
  rules.insertAll(0, prepend);

  final apps = _tunnelApps(old, next, base);
  final toAll = apps.include.isEmpty && next.includedPackages.isNotEmpty;
  // With all the other apps let in, a subscription meant for a few of them
  // may have nowhere to send what they do.
  final rematched = toAll && carry.rematch(rules);

  var content = fresh;
  ProfileRulesDocument doc() => ProfileRulesDocument(content);
  if (prepend.isNotEmpty || conflicts > 0 || rematched) {
    content = doc().withRules(rules);
  }
  if (carry.lists.isNotEmpty) {
    content = doc().withRuleProviders({...next.ruleProviders, ...carry.lists});
  }
  if (carry.bodies.isNotEmpty) {
    content = doc().withSubRules({...next.subRules, ...carry.bodies});
  }
  if (!_same(apps.include, next.includedPackages)) {
    content = doc().withIncludedPackages(apps.include);
  }
  if (!_same(apps.exclude, next.excludedPackages)) {
    content = doc().withExcludedPackages(apps.exclude);
  }
  return ReapplyResult(
    content: content,
    overlaid: prepend.length,
    conflicts: conflicts,
    rerouted: carry.rerouted,
    exit: carry.exit,
    changed: content != fresh,
  );
}

// Takes rules of the old profile over to the new one, making sure that what
// they refer to is there.
class _Carry {
  final ProfileRulesDocument _old;
  final ProfileRulesDocument _next;
  final ProfileRulesDocument? _base;

  // Where the new profile's rules may lead; empty when it does not tell, and
  // everything is believed.
  final Set<String> _policies;
  final bool _open;

  // The way through the VPN in the new profile.
  final String exit;

  // Scenarios and lists to add to the new profile.
  final bodies = <String, List<RoutingRule>>{};
  final lists = <String, ProviderSpec>{};

  var rerouted = 0;

  _Carry._(
    this._old,
    this._next,
    this._base,
    this._policies,
    this._open,
    this.exit,
  );

  factory _Carry(
    ProfileRulesDocument old,
    ProfileRulesDocument next,
    ProfileRulesDocument? base,
    String fresh,
  ) {
    final groups = {for (final g in next.proxyGroups) g.name};
    final policies = {...groups, ...next.proxyNames};
    final exit = RoutingModel.fromYaml(fresh).exitGroup;
    return _Carry._(
      old,
      next,
      base,
      policies,
      // A subscription split by its remarks brings groups of its own.
      policies.isEmpty || next.proxyProviders.values.any(splitsByRemark),
      policies.isEmpty || policies.contains(exit) ? exit : 'GLOBAL',
    );
  }

  bool _leads(String target) =>
      _open || isBuiltinTarget(target) || _policies.contains(target);

  bool _defined(String scenario) =>
      _next.subRules.containsKey(scenario) || bodies.containsKey(scenario);

  // The subscription has a scenario by the name of one made on the device,
  // and it is another one.
  bool _taken(String scenario) {
    final ours = _old.subRules[scenario];
    final theirs = _next.subRules[scenario];
    return ours != null &&
        theirs != null &&
        _base != null &&
        !_base.subRules.containsKey(scenario) &&
        !_same(serializeRoutingRules(ours), serializeRoutingRules(theirs));
  }

  // Brings [names] and the scenarios they go on to over, as far as the new
  // profile does not have them.
  void scenarios(Iterable<String> names) {
    for (final name in names) {
      final body = _old.subRules[name];
      if (body == null || _defined(name)) continue;
      // Before its rules, which may lead back.
      bodies[name] = const [];
      bodies[name] = [for (final r in body) ?_rule(r)];
    }
  }

  // A rule of a scenario as it can be in the new profile; null when it cannot.
  RoutingRule? _rule(RoutingRule r) {
    for (final list in listsOfRule(r)) {
      if (_next.ruleProviders.containsKey(list)) continue;
      final spec = _old.ruleProviders[list];
      if (spec == null) return null;
      lists[list] = spec;
    }
    if (subRuleOf(r) case final name?) {
      scenarios([name]);
      return _defined(name) ? r : null;
    }
    final target = policyTargetOf(r);
    if (target == null || _leads(target)) return r;
    return switch (r) {
      TypedRule() => r.copyWith(target: exit),
      LogicalRule() => r.copyWith(target: exit),
      _ => null,
    };
  }

  // An app's route as it can be in the new profile: where it led, or through
  // the VPN when that is gone.
  RoutingRule appRoute(RoutingRule r) {
    switch (r) {
      case AppToSubRuleRoute(:final packageName, :final subRuleName):
        if (_taken(subRuleName) || (!_defined(subRuleName) && !_open)) {
          rerouted++;
          return TypedRule(
            action: RuleAction.PROCESS_NAME,
            value: packageName,
            target: exit,
          );
        }
      case TypedRule(:final target) when !_leads(target):
        rerouted++;
        return r.copyWith(target: exit);
      default:
    }
    return r;
  }

  // Has [rules] end where the old profile's did; false when they do already.
  bool rematch(List<RoutingRule> rules) {
    if (_policies.isEmpty) return false;
    final before = _old.rules.where(isMatchRule).firstOrNull;
    final target = before == null ? null : policyTargetOf(before);
    final match = TypedRule(
      action: RuleAction.MATCH,
      value: '',
      target: target != null && _leads(target) ? target : exit,
    );
    final at = rules.indexWhere(isMatchRule);
    if (at == -1) {
      rules.add(match);
    } else if (rules[at] == match) {
      return false;
    } else {
      rules[at] = match;
    }
    return true;
  }
}

// Which apps enter the tunnel after an update. The person's word is final on
// the mode, and on every app they moved in or out; the subscription's on the
// rest, when its last download tells which that is.
({List<String> include, List<String> exclude}) _tunnelApps(
  ProfileRulesDocument old,
  ProfileRulesDocument next,
  ProfileRulesDocument? base,
) {
  final ours = (include: old.includedPackages, exclude: old.excludedPackages);
  if (base == null) return ours;
  final theirs = (
    include: next.includedPackages,
    exclude: next.excludedPackages,
  );
  final before = (
    include: base.includedPackages,
    exclude: base.excludedPackages,
  );
  if (_same(ours.include, before.include) &&
      _same(ours.exclude, before.exclude)) {
    return theirs;
  }
  bool sameMode(
    ({List<String> include, List<String> exclude}) a,
    ({List<String> include, List<String> exclude}) b,
  ) =>
      a.include.isEmpty == b.include.isEmpty &&
      a.exclude.isEmpty == b.exclude.isEmpty;
  if (!sameMode(ours, before) || !sameMode(theirs, before)) return ours;
  List<String> merge(
    List<String> ours,
    List<String> theirs,
    List<String> base,
  ) {
    final merged = [
      for (final p in theirs)
        if (ours.contains(p) || !base.contains(p)) p,
      for (final p in ours)
        if (!theirs.contains(p) && !base.contains(p)) p,
    ];
    // An empty list is no list: it would let every app in.
    return merged.isEmpty ? ours : merged;
  }

  return (
    include: merge(ours.include, theirs.include, before.include),
    exclude: merge(ours.exclude, theirs.exclude, before.exclude),
  );
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
