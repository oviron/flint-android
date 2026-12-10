import 'dart:convert';
import 'dart:io';

import 'package:flint/common/file.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/routing_model.dart';

import 'model_edits.dart';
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
  if (!matchesByApp(r)) return null;
  return switch (r) {
    AppToSubRuleRoute(:final packageName) => 'PROCESS-NAME\t$packageName',
    TypedRule(:final action, :final value) => '${action.value}\t$value',
    _ => null,
  };
}

Set<String> _appKeys(List<RoutingRule> rules) => {
  for (final r in rules) ?_appKey(r),
};

// The apps left to the rules on purpose, after a profile was edited from
// [before] to [after]: their routes were taken away and not given back. An
// update brings no route to them.
Set<String> releasedApps(
  Set<String> released, {
  required String before,
  required String after,
}) {
  final now = _appKeys(liveRules(ProfileRulesDocument(after).rules));
  return {
    ...released,
    ..._appKeys(liveRules(ProfileRulesDocument(before).rules)),
  }.difference(now);
}

// The [releasedApps] kept in [file]; one that cannot be read holds none, so
// an update may bring routes back to those apps: logged, not hidden.
Future<Set<String>> decodeReleasedApps(File file) async {
  try {
    if (!await file.exists()) return const {};
    return {...(jsonDecode(await file.readAsString()) as List).cast<String>()};
  } on FormatException catch (e) {
    commonPrint.log('released apps unreadable: ${e.message}');
    return const {};
  } on TypeError catch (e) {
    commonPrint.log('released apps unreadable: $e');
    return const {};
  }
}

// Keeps in [file] which apps are left to the rules after an edit.
Future<void> recordReleasedApps(
  File file, {
  required String before,
  required String after,
}) async {
  final known = await decodeReleasedApps(file);
  final next = releasedApps(known, before: before, after: after);
  if (next.length == known.length && next.containsAll(known)) return;
  await file.safeWriteAsStringAtomic(jsonEncode(next.toList()));
}

// What an update of a subscription keeps of the profile on the device: the
// routes of apps, the scenarios they go to with the lists those need, and
// which apps enter the tunnel. [previous] is the profile until now, [fresh]
// the download. [original] is the download before, when it is known: what
// differs from it is what the person changed. [released] are the apps they
// left to the rules, see [releasedApps].
//
// What is kept never leaves [fresh] with a rule that leads nowhere: the core
// would refuse the profile, and the VPN would stop.
ReapplyResult reapplyAppRouting({
  required String previous,
  required String fresh,
  String? original,
  Set<String> released = const {},
}) {
  final old = ProfileRulesDocument(previous);
  final next = ProfileRulesDocument(fresh);
  final base = original == null ? null : ProfileRulesDocument(original);
  final carry = _Carry(old, next, base, fresh);

  // A line below the MATCH is not an app's route, only what its UDP may come
  // to: the profile keeps its own.
  final oldRules = liveRules(old.rules);
  final baseRules = base == null ? null : liveRules(base.rules);
  final prior = [
    for (final r in oldRules)
      if (_appKey(r) != null) r,
  ];
  carry.scenarios([
    for (final r in prior)
      if (r is AppToSubRuleRoute) r.subRuleName,
    if (base != null)
      for (final name in old.subRules.keys)
        if (!base.subRules.containsKey(name)) name,
  ]);

  // Taken away here, or in the YAML since the last download.
  final gone = {
    ...released,
    if (baseRules != null) ..._appKeys(baseRules),
  }.difference(_appKeys(oldRules));
  final nextRules = liveRules(next.rules);
  final rules = [
    for (final r in nextRules)
      if (!gone.contains(_appKey(r))) r,
  ];
  final dropped = rules.length < nextRules.length;
  final index = <String, int>{
    for (final (i, r) in rules.indexed) ?_appKey(r): i,
  };
  // The person's routes go where the editor keeps them, above the rules of
  // the subscription they would otherwise lose to: a blocked app stays
  // blocked for a domain the subscription sends elsewhere.
  final placed = <RoutingRule>[];
  var overlaid = 0;
  var conflicts = 0;
  for (final route in prior) {
    final intent = carry.appRoute(route);
    final at = index[_appKey(intent)!];
    if (at == null) {
      overlaid++;
    } else if (rules[at] != intent) {
      conflicts++;
    } else if (baseRules == null || baseRules.contains(route)) {
      continue;
    }
    placed.add(intent);
  }
  if (placed.isNotEmpty) {
    final keys = _appKeys(placed);
    rules.removeWhere((r) => keys.contains(_appKey(r)));
    _placeApps(rules, placed);
  }
  rules.addAll(next.rules.skip(nextRules.length));

  final apps = _tunnelApps(old, next, base);
  final toAll = apps.include.isEmpty && next.includedPackages.isNotEmpty;
  // With all the other apps let in, a subscription meant for a few of them
  // may have nowhere to send what they do.
  final rematched = toAll && carry.rematch(rules);

  var content = fresh;
  ProfileRulesDocument doc() => ProfileRulesDocument(content);
  if (placed.isNotEmpty || dropped || rematched) {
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
    overlaid: overlaid,
    conflicts: conflicts,
    rerouted: carry.rerouted,
    exit: carry.exit,
    changed: content != fresh,
  );
}

// Puts [apps] where the editor keeps app routes: below the safety rules, which
// it keeps first, and the rules for one address on top of the others.
void _placeApps(List<RoutingRule> live, List<RoutingRule> apps) {
  // A safety line below a rule that may take its addresses, or below an app
  // route, keeps its place.
  final tiers = tiersInFile(live, live);
  final lifted = {
    for (final (i, r) in live.indexed)
      if (isSafetyLine(r) && tiers[i] == RuleTier.safety) i,
  };
  final safety = [
    for (final (i, r) in live.indexed)
      if (lifted.contains(i)) r,
  ];
  final rest = [
    for (final (i, r) in live.indexed)
      if (!lifted.contains(i)) r,
  ];
  final placed = [
    ...safety,
    ...rest.takeWhile(isAddressLine),
    ...apps,
    ...rest.skipWhile(isAddressLine),
  ];
  live.replaceRange(0, live.length, placed);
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
  final _listNames = <String, String?>{};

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

  // The name in the new profile of a list of the old one. A list there by the
  // same name may be quite another: then ours gets a name of its own.
  String? _list(String name) => _listNames.putIfAbsent(name, () {
    final ours = _old.ruleProviders[name];
    if (ours == null) return null;
    final theirs = _next.ruleProviders[name];
    if (theirs != null && sameRuleList(ours, theirs)) return name;
    final free = uniqueName(name, {
      ..._next.ruleProviders.keys,
      ..._old.ruleProviders.keys.where((other) => other != name),
      ...lists.keys,
    });
    lists[free] = ours;
    return free;
  });

  // A rule of a scenario as it can be in the new profile; null when it cannot.
  RoutingRule? _rule(RoutingRule r) {
    for (final list in listsOfRule(r).toSet()) {
      final name = _list(list);
      if (name == null) return null;
      if (name != list) r = ruleWithList(r, list, name);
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
