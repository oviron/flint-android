import 'package:collection/collection.dart';
import 'package:flint/enum/enum.dart';

// A single mihomo `rules:` entry: [TypedRule] when it parses into typed
// fields, else [PassthroughRule] (logical/nested/odd grammar kept verbatim).
//
// Fields are read as the core reads them: the spaces around each are dropped
// and the type may be in any case. A rule spelled so and not edited is written
// back as its line was.
sealed class RoutingRule {
  // The line the rule was read from, when it is not spelled plainly; null for
  // one made or edited here.
  final String? source;

  const RoutingRule({this.source});

  // The comma-joined form.
  String get canonical;

  String serialize() => source ?? canonical;

  static RoutingRule parse(String line) => _parse(line);
}

final class TypedRule extends RoutingRule {
  final RuleAction action;
  final String value; // empty for MATCH (it carries only a target)
  final String target;
  final bool noResolve;
  final bool src;

  const TypedRule({
    required this.action,
    required this.value,
    required this.target,
    this.noResolve = false,
    this.src = false,
    super.source,
  });

  bool get isAppRouting => const {
    RuleAction.PROCESS_NAME,
    RuleAction.PROCESS_NAME_REGEX,
    RuleAction.PROCESS_NAME_WILDCARD,
    RuleAction.PROCESS_PATH,
    RuleAction.PROCESS_PATH_REGEX,
    RuleAction.PROCESS_PATH_WILDCARD,
    RuleAction.UID,
  }.contains(action);

  TypedRule copyWith({
    RuleAction? action,
    String? value,
    String? target,
    bool? noResolve,
    bool? src,
  }) => TypedRule(
    action: action ?? this.action,
    value: value ?? this.value,
    target: target ?? this.target,
    noResolve: noResolve ?? this.noResolve,
    src: src ?? this.src,
  );

  @override
  String get canonical => [
    action.value,
    if (action != RuleAction.MATCH) value,
    target,
    if (src) 'src',
    if (noResolve) 'no-resolve',
  ].join(',');

  @override
  bool operator ==(Object other) =>
      other is TypedRule &&
      other.action == action &&
      other.value == value &&
      other.target == target &&
      other.noResolve == noResolve &&
      other.src == src;

  @override
  int get hashCode => Object.hash(action, value, target, noResolve, src);
}

final class PassthroughRule extends RoutingRule {
  final String raw;

  const PassthroughRule(this.raw);

  @override
  String get canonical => raw;

  @override
  bool operator ==(Object other) =>
      other is PassthroughRule && other.raw == raw;

  @override
  int get hashCode => raw.hashCode;
}

// The single-clause `SUB-RULE,(PROCESS-NAME,<pkg>),<name>` shape. Modeled apart
// from [TypedRule] because a plain PROCESS-NAME rule cannot target a sub-rule;
// multi-clause SUB-RULEs (AND/OR payloads) stay [PassthroughRule].
final class AppToSubRuleRoute extends RoutingRule {
  final String packageName;
  final String subRuleName;

  const AppToSubRuleRoute({
    required this.packageName,
    required this.subRuleName,
    super.source,
  });

  @override
  String get canonical => 'SUB-RULE,(PROCESS-NAME,$packageName),$subRuleName';

  @override
  bool operator ==(Object other) =>
      other is AppToSubRuleRoute &&
      other.packageName == packageName &&
      other.subRuleName == subRuleName;

  @override
  int get hashCode => Object.hash(packageName, subRuleName);
}

// The app a line of `rules:` routes as the editor has it, on «Приложения»: a
// PROCESS-NAME rule or one sent to a scenario; null for any other line, which
// the editor shows among the rules.
String? appRoutePackage(RoutingRule r) => switch (r) {
  AppToSubRuleRoute(:final packageName) => packageName,
  TypedRule(action: RuleAction.PROCESS_NAME, :final value) => value,
  _ => null,
};

// Whether [r] matches by the app the traffic comes from, in any form (a
// process name or path, a pattern of one, a UID). Wider than
// [appRoutePackage]: the editor models only routes by package name.
bool matchesByApp(RoutingRule r) =>
    r is AppToSubRuleRoute || (r is TypedRule && r.isAppRouting);

// A `SUB-RULE,(<TYPE>,<params>),<name>` with a single flat non-logical clause
// that is not PROCESS-NAME (those are [AppToSubRuleRoute]); round-trips
// byte-for-byte. Multi-clause or logical payloads stay [PassthroughRule].
final class SubRuleRoute extends RoutingRule {
  final RuleAction action;
  final String
  params; // everything after the type, e.g. "ya.ru" or "CN,no-resolve"
  final String subRuleName;

  const SubRuleRoute({
    required this.action,
    required this.params,
    required this.subRuleName,
    super.source,
  });

  String get _clause =>
      params.isEmpty ? action.value : '${action.value},$params';

  @override
  String get canonical => 'SUB-RULE,($_clause),$subRuleName';

  @override
  bool operator ==(Object other) =>
      other is SubRuleRoute &&
      other.action == action &&
      other.params == params &&
      other.subRuleName == subRuleName;

  @override
  int get hashCode => Object.hash(action, params, subRuleName);
}

// One clause inside a [LogicalRule]: a non-logical condition type plus its raw
// remaining params, kept verbatim so an unedited clause re-serializes exactly.
final class LogicalClause {
  final RuleAction action;
  final String
  params; // everything after the type, e.g. "a.com" or "CN,no-resolve"

  const LogicalClause({required this.action, required this.params});

  String serialize() =>
      params.isEmpty ? action.value : '${action.value},$params';

  @override
  bool operator ==(Object other) =>
      other is LogicalClause &&
      other.action == action &&
      other.params == params;

  @override
  int get hashCode => Object.hash(action, params);
}

// A flat-clause logical rule (`AND`/`OR`/`NOT` over parenthesized clauses),
// round-tripped byte-for-byte. A clause that is itself logical or nested keeps
// the whole rule as [PassthroughRule] (deep nesting is not modeled).
final class LogicalRule extends RoutingRule {
  final RuleAction op; // AND, OR, or NOT
  final List<LogicalClause> clauses;
  final String target;
  final bool noResolve;
  final bool src;

  const LogicalRule({
    required this.op,
    required this.clauses,
    required this.target,
    this.noResolve = false,
    this.src = false,
    super.source,
  });

  LogicalRule copyWith({
    RuleAction? op,
    List<LogicalClause>? clauses,
    String? target,
    bool? noResolve,
    bool? src,
  }) => LogicalRule(
    op: op ?? this.op,
    clauses: clauses ?? this.clauses,
    target: target ?? this.target,
    noResolve: noResolve ?? this.noResolve,
    src: src ?? this.src,
  );

  @override
  String get canonical {
    final body = clauses.map((c) => '(${c.serialize()})').join(',');
    return [
      op.value,
      '($body)',
      target,
      if (src) 'src',
      if (noResolve) 'no-resolve',
    ].join(',');
  }

  @override
  bool operator ==(Object other) =>
      other is LogicalRule &&
      other.op == op &&
      other.target == target &&
      other.noResolve == noResolve &&
      other.src == src &&
      _listEq(other.clauses, clauses);

  @override
  int get hashCode =>
      Object.hash(op, target, noResolve, src, Object.hashAll(clauses));

  static bool _listEq(List<LogicalClause> a, List<LogicalClause> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

List<RoutingRule> parseRoutingRules(List<String> lines) =>
    lines.map(RoutingRule.parse).toList();

List<String> serializeRoutingRules(List<RoutingRule> rules) =>
    rules.map((r) => r.serialize()).toList();

const _logical = {
  RuleAction.AND,
  RuleAction.OR,
  RuleAction.NOT,
  RuleAction.SUB_RULE,
};
const _flags = {'src', 'no-resolve'};

RuleAction? _actionOf(String value) {
  final type = value.toUpperCase();
  for (final a in RuleAction.values) {
    if (a.value == type) return a;
  }
  return null;
}

const _regexActions = {
  RuleAction.DOMAIN_REGEX,
  RuleAction.PROCESS_NAME_REGEX,
  RuleAction.PROCESS_PATH_REGEX,
};

/// A rule line split as the core splits it: its fields without the spaces
/// around them (commas inside brackets stay in their field), and the
/// trailing `src` / `no-resolve` options taken off. The one reading of a
/// rule line every parser here builds on.
({List<String> fields, bool src, bool noResolve}) splitRuleLine(String line) {
  // A regex may hold commas (`{1,3}`) and brackets (`[(]`): as the core
  // reads it, the target is the last field and the regex all between.
  if (_regexActions.contains(_actionOf(_trim(line.split(',').first)))) {
    final parts = [for (final p in line.split(',')) _trim(p)];
    return (
      fields: parts.length < 3
          ? parts
          : [
              parts.first,
              parts.sublist(1, parts.length - 1).join(','),
              parts.last,
            ],
      src: false,
      noResolve: false,
    );
  }
  final fields = _splitTopLevel(line);
  // The options come after the fields every rule has (the type, the value
  // and the target; MATCH has no value), so a target named `src` stays one.
  final mandatory =
      fields.isNotEmpty && _actionOf(fields.first) == RuleAction.MATCH ? 2 : 3;
  var end = fields.length;
  var src = false;
  var noResolve = false;
  while (end > mandatory && _flags.contains(fields[end - 1])) {
    if (fields[end - 1] == 'src') src = true;
    if (fields[end - 1] == 'no-resolve') noResolve = true;
    end--;
  }
  return (fields: fields.sublist(0, end), src: src, noResolve: noResolve);
}

/// The rule type a line's first field names, in any letter case, or null.
RuleAction? ruleActionOf(String value) => _actionOf(value);

RoutingRule _parse(String line) {
  final (fields: core, :src, :noResolve) = splitRuleLine(line);

  final action = core.isEmpty ? null : _actionOf(core.first);
  final plain = !_spaced.hasMatch(line) && core.firstOrNull == action?.value;
  final source = plain ? null : line;
  if (action == RuleAction.SUB_RULE && !src && !noResolve) {
    return _parseSubRule(core, source) ?? PassthroughRule(line);
  }
  if (action == RuleAction.AND ||
      action == RuleAction.OR ||
      action == RuleAction.NOT) {
    return _parseLogical(
          action!,
          core,
          src: src,
          noResolve: noResolve,
          source: source,
        ) ??
        PassthroughRule(line);
  }
  if (action == null || _logical.contains(action)) {
    return PassthroughRule(line);
  }
  // Split by [splitRuleLine] into the type, the regex and the target.
  if (_regexActions.contains(action)) {
    if (core.length != 3) return PassthroughRule(line);
    return TypedRule(
      action: action,
      value: core[1],
      target: core[2],
      source: source,
    );
  }
  // MATCH names only its target, which may hold brackets: `Work (EU)`.
  if (action == RuleAction.MATCH) {
    // The core looks no further than the target.
    if (core.length < 2) return PassthroughRule(line);
    return TypedRule(
      action: action,
      value: '',
      target: core[1],
      src: src,
      noResolve: noResolve,
      source: core.length > 2 ? line : source,
    );
  }

  if (core.length != 3) return PassthroughRule(line);
  // Defensive: a paren in the value means a nested form we do not model; the
  // target is a name, which may hold brackets (`Work (EU)`).
  if (core[1].contains('(') || core[1].contains(')')) {
    return PassthroughRule(line);
  }
  return TypedRule(
    action: action,
    value: core[1],
    target: core[2],
    src: src,
    noResolve: noResolve,
    source: source,
  );
}

// The policy target (a proxy/group/DIRECT/REJECT) a rule routes to, or null when
// it routes to a sub-rule scenario. Reaches into a PassthroughRule (an unmodeled
// grammar) so a reference to a soon-to-be-deleted proxy/group is still detected.
String? policyTargetOf(RoutingRule r) => switch (r) {
  TypedRule(:final target) => target,
  LogicalRule(:final target) => target,
  PassthroughRule(:final raw) => _passthroughTarget(raw),
  _ => null,
};

// The scenario a rule goes on to; null when it ends in a policy.
String? subRuleOf(RoutingRule r) => switch (r) {
  AppToSubRuleRoute(:final subRuleName) => subRuleName,
  SubRuleRoute(:final subRuleName) => subRuleName,
  PassthroughRule(:final raw) => () {
    final fields = _splitTopLevel(raw);
    return fields.length > 1 && _actionOf(fields.first) == RuleAction.SUB_RULE
        ? fields.last
        : null;
  }(),
  _ => null,
};

// The lists a rule looks into, also deep inside a condition.
Iterable<String> listsOfRule(RoutingRule r) => [
  for (final m in _ruleSet.allMatches(r.canonical)) m.group(1)!,
];

// [r] looking into the list [to] where it did into [from].
RoutingRule ruleWithList(RoutingRule r, String from, String to) =>
    RoutingRule.parse(
      r.canonical.replaceAllMapped(_ruleSet, (m) {
        final text = m.group(0)!;
        return m.group(1) == from
            ? '${text.substring(0, text.length - from.length)}$to'
            : text;
      }),
    );

final _ruleSet = RegExp(
  r'(?:^|\() *RULE-SET *, *([^,()]*[^,() ])',
  caseSensitive: false,
);

// Where the core finds the target: last for types whose value may hold commas,
// third otherwise.
String? _passthroughTarget(String line) {
  final fields = _splitTopLevel(line);
  if (fields.length < 2) return null;
  switch (_actionOf(fields.first)) {
    case RuleAction.SUB_RULE:
      return null;
    case RuleAction.MATCH:
      return fields[1];
    case RuleAction.AND ||
        RuleAction.OR ||
        RuleAction.NOT ||
        RuleAction.DOMAIN_REGEX ||
        RuleAction.PROCESS_NAME_REGEX ||
        RuleAction.PROCESS_PATH_REGEX:
      return _lastNonFlag(fields);
    case null:
      // A type this build does not know; its target comes before any flags.
      return _lastNonFlag(fields);
    default:
      return fields.length < 3 ? null : fields[2];
  }
}

// `SUB-RULE,(<TYPE>,<params>),<name>` with a single flat non-logical clause: a
// PROCESS-NAME clause is [AppToSubRuleRoute], any other matcher a [SubRuleRoute].
// Multi-clause/logical/empty payloads return null (stay Passthrough).
RoutingRule? _parseSubRule(List<String> core, String? source) {
  if (core.length != 3) return null;
  final name = core[2];
  if (name.isEmpty) return null;
  final clause = core[1];
  if (!clause.startsWith('(') || !clause.endsWith(')')) return null;
  final inner = clause.substring(1, clause.length - 1);
  if (inner.contains('(') || inner.contains(')')) return null;
  final fields = _splitTopLevel(inner);
  final action = fields.isEmpty ? null : _actionOf(fields.first);
  if (action == null || _logical.contains(action)) return null;
  final params = fields.sublist(1).join(',');
  if (params.isEmpty) return null;
  if (action == RuleAction.PROCESS_NAME) {
    return AppToSubRuleRoute(
      packageName: params,
      subRuleName: name,
      source: source,
    );
  }
  return SubRuleRoute(
    action: action,
    params: params,
    subRuleName: name,
    source: source,
  );
}

// Recognizes `AND`/`OR`/`NOT,(<clauses>),<target>` with flat `(TYPE,params)`
// clauses. Returns null (-> Passthrough) on nested logical clauses, a NOT with
// other than one clause, or any malformed shape, so odd grammar is never reshaped.
LogicalRule? _parseLogical(
  RuleAction op,
  List<String> core, {
  required bool src,
  required bool noResolve,
  required String? source,
}) {
  if (core.length != 3) return null;
  final payload = core[1];
  if (!payload.startsWith('(') || !payload.endsWith(')')) return null;
  final target = core[2];
  if (target.isEmpty) return null;
  final parts = _splitTopLevel(payload.substring(1, payload.length - 1));
  if (parts.isEmpty) return null;
  if (op == RuleAction.NOT && parts.length != 1) return null;
  final clauses = <LogicalClause>[];
  for (final part in parts) {
    if (!part.startsWith('(') || !part.endsWith(')')) return null;
    final clause = _parseClause(part.substring(1, part.length - 1));
    if (clause == null) return null;
    clauses.add(clause);
  }
  return LogicalRule(
    op: op,
    clauses: clauses,
    target: target,
    src: src,
    noResolve: noResolve,
    source: source,
  );
}

// One flat clause body, e.g. `DOMAIN,a.com` or `GEOIP,CN,no-resolve`. Nested
// parens or a logical type yield null so the parent rule stays Passthrough.
LogicalClause? _parseClause(String body) {
  if (body.contains('(') || body.contains(')')) return null;
  final fields = _splitTopLevel(body);
  final action = fields.isEmpty ? null : _actionOf(fields.first);
  if (action == null || _logical.contains(action)) return null;
  return LogicalClause(action: action, params: fields.sublist(1).join(','));
}

// Split on commas at paren-depth 0 only, without the spaces around each field,
// as the core does. Nested `(...)` in AND/OR/NOT/SUB-RULE
// stays in one field, which then routes to PassthroughRule.
List<String> _splitTopLevel(String line) {
  final out = <String>[];
  final buf = StringBuffer();
  var depth = 0;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '(') {
      depth++;
    } else if (ch == ')') {
      if (depth > 0) depth--;
    }
    if (ch == ',' && depth == 0) {
      out.add(_trim(buf.toString()));
      buf.clear();
    } else {
      buf.write(ch);
    }
  }
  out.add(_trim(buf.toString()));
  return out;
}

// Spaces only: the core leaves a tab in.
String _trim(String field) => field.replaceAll(_spaces, '');

final _spaces = RegExp(r'^ +| +$');

// A space beside a comma, a bracket or the end of the line.
final _spaced = RegExp(r'^ | $|[,(] | [,)]');

// The target: the last field that is not an option, the options coming
// only after the type, the value and the target, so a target named `src`
// stays one. Null for a line of options alone.
String? _lastNonFlag(List<String> fields) {
  var end = fields.length;
  while (end > 3 && _flags.contains(fields[end - 1])) {
    end--;
  }
  return end >= 3
      ? fields[end - 1]
      : fields.take(end).lastWhereOrNull((f) => !_flags.contains(f));
}
