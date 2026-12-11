part of 'routing_model.dart';

// The shapes the routing model is made of.

const _unset = Object();

sealed class Destination {
  const Destination();
}

final class ToVpn extends Destination {
  const ToVpn();
}

// Through the VPN by a policy of the profile other than its exit: a group, a
// node. Only apps and a new rule have it; a rule read with such a target
// stays raw.
final class ToGroup extends ToVpn {
  final String name;

  const ToGroup(this.name);

  @override
  bool operator ==(Object other) => other is ToGroup && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

final class ToBypass extends Destination {
  const ToBypass();
}

final class ToBlock extends Destination {
  const ToBlock();
}

final class ToScenario extends Destination {
  final String name;

  const ToScenario(this.name);

  @override
  bool operator ==(Object other) => other is ToScenario && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

const toVpn = ToVpn();
const toBypass = ToBypass();
const toBlock = ToBlock();

enum TunnelMode { whitelist, blacklist, all }

enum ListKind { url, paste, country }

class RoutingList {
  final String id;
  final String name;
  final ListKind kind;
  final String? url;
  final String? behavior;
  final String? format;
  final List<String> payload;
  final String? countryCode;

  const RoutingList({
    required this.id,
    required this.name,
    required this.kind,
    this.url,
    this.behavior,
    this.format,
    this.payload = const [],
    this.countryCode,
  });

  RoutingList copyWith({String? name, String? behavior, String? format}) =>
      RoutingList(
        id: id,
        name: name ?? this.name,
        kind: kind,
        url: url,
        behavior: behavior ?? this.behavior,
        format: format ?? this.format,
        payload: payload,
        countryCode: countryCode,
      );
}

sealed class ScenarioRule {
  // Where its list in the file had this very line when it was read: its
  // number, and its tier if it is of a kind that goes on top of the rules (see
  // [tiersInFile]). A save keeps it there even beside a twin; null for a new
  // rule. It says where the rule stands, not what it is: equality leaves it
  // out.
  final RuleOrigin? origin;

  const ScenarioRule({this.origin});
}

typedef RuleOrigin = ({int line, RuleTier? tier});

final class ListRule extends ScenarioRule {
  final String listId;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const ListRule({
    required this.listId,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is ListRule &&
      other.listId == listId &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(listId, dest, noResolve, src);
}

final class CountryRule extends ScenarioRule {
  final String countryCode;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const CountryRule({
    required this.countryCode,
    required this.dest,
    this.noResolve = true,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is CountryRule &&
      other.countryCode == countryCode &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(countryCode, dest, noResolve, src);
}

final class MatchRule extends ScenarioRule {
  final RuleAction action;
  final String value;
  final Destination dest;
  final bool noResolve;
  final bool src;

  // A rule for one address the file keeps above the app routes, so it holds
  // for an app with a route of its own too (Diagnostics writes them there).
  // It says where the rule stands, not what it is: equality leaves it out.
  final bool priority;

  const MatchRule({
    required this.action,
    required this.value,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    this.priority = false,
    super.origin,
  });

  MatchRule withPriority(bool priority) => MatchRule(
    action: action,
    value: value,
    dest: dest,
    noResolve: noResolve,
    src: src,
    priority: priority,
    origin: origin,
  );

  @override
  bool operator ==(Object other) =>
      other is MatchRule &&
      other.action == action &&
      other.value == value &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(action, value, dest, noResolve, src);
}

final class LogicRule extends ScenarioRule {
  final RuleAction op;
  final List<LogicalClause> clauses;
  final Destination dest;
  final bool noResolve;
  final bool src;

  const LogicRule({
    required this.op,
    required this.clauses,
    required this.dest,
    this.noResolve = false,
    this.src = false,
    super.origin,
  });

  @override
  bool operator ==(Object other) =>
      other is LogicRule &&
      other.op == op &&
      other.dest == dest &&
      other.noResolve == noResolve &&
      other.src == src &&
      _clausesEq(other.clauses, clauses);

  @override
  int get hashCode =>
      Object.hash(op, dest, noResolve, src, Object.hashAll(clauses));

  static bool _clausesEq(List<LogicalClause> a, List<LogicalClause> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

final class RawScenarioRule extends ScenarioRule {
  final RoutingRule raw;

  // As [MatchRule.priority], for one address sent to a group.
  final bool priority;

  const RawScenarioRule(this.raw, {this.priority = false, super.origin});

  @override
  bool operator ==(Object other) =>
      other is RawScenarioRule && other.raw == raw;

  @override
  int get hashCode => raw.hashCode;
}

class Scenario {
  final String name;
  final List<ScenarioRule> rules;
  final Destination? defaultDest;

  const Scenario({required this.name, required this.rules, this.defaultDest});

  // By value, as the model is compared after reading it again from the file.
  @override
  bool operator ==(Object other) =>
      other is Scenario &&
      other.name == name &&
      other.defaultDest == defaultDest &&
      const ListEquality<ScenarioRule>().equals(other.rules, rules);

  @override
  int get hashCode => Object.hash(
    name,
    defaultDest,
    const ListEquality<ScenarioRule>().hash(rules),
  );
}

class AppAssignment {
  final String packageName;
  final Destination dest;

  const AppAssignment({required this.packageName, required this.dest});

  @override
  bool operator ==(Object other) =>
      other is AppAssignment &&
      other.packageName == packageName &&
      other.dest == dest;

  @override
  int get hashCode => Object.hash(packageName, dest);
}

sealed class ServerSource {
  final String name;

  const ServerSource(this.name);

  const factory ServerSource.node({
    required String name,
    required Map<String, dynamic> proxy,
  }) = NodeSource;

  const factory ServerSource.subscription({
    required String name,
    required String? url,
    Map<String, dynamic>? xray,
  }) = SubscriptionSource;
}

final class NodeSource extends ServerSource {
  final Map<String, dynamic> proxy;

  const NodeSource({required String name, required this.proxy}) : super(name);
}

final class SubscriptionSource extends ServerSource {
  final String? url;

  final Map<String, dynamic>? xray;

  const SubscriptionSource({required String name, required this.url, this.xray})
    : super(name);
}

// Maps to clash types: autoFastest -> url-test, failover -> fallback, manual -> select.
enum GroupBehavior { autoFastest, failover, manual }

sealed class ServerGroup {
  const ServerGroup();

  String get name;
}

final class SmartGroup extends ServerGroup {
  @override
  final String name;
  final GroupBehavior behavior;
  final List<String> members;

  final List<String> use;
  final String? filter;
  final int? interval;
  final bool? lazy;

  final String? url;
  final bool hidden;
  final int? tolerance;

  final Map<String, dynamic> extra;

  const SmartGroup({
    required this.name,
    required this.behavior,
    this.members = const [],
    this.use = const [],
    this.filter,
    this.interval,
    this.lazy,
    this.url,
    this.hidden = false,
    this.tolerance,
    this.extra = const {},
  });

  SmartGroup copyWith({
    String? name,
    GroupBehavior? behavior,
    List<String>? members,
    List<String>? use,
    Object? filter = _unset,
    Object? interval = _unset,
    bool? lazy,
    Object? url = _unset,
    bool? hidden,
    Object? tolerance = _unset,
    Map<String, dynamic>? extra,
  }) => SmartGroup(
    name: name ?? this.name,
    behavior: behavior ?? this.behavior,
    members: members ?? this.members,
    use: use ?? this.use,
    filter: identical(filter, _unset) ? this.filter : filter as String?,
    interval: identical(interval, _unset) ? this.interval : interval as int?,
    lazy: lazy ?? this.lazy,
    url: identical(url, _unset) ? this.url : url as String?,
    hidden: hidden ?? this.hidden,
    tolerance: identical(tolerance, _unset)
        ? this.tolerance
        : tolerance as int?,
    extra: extra ?? this.extra,
  );
}

final class RawGroup extends ServerGroup {
  final GroupSpec spec;

  const RawGroup(this.spec);

  @override
  String get name => spec.name;
}
