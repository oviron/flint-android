import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';

// What the «new rule» sheet holds before it is saved.
final class RuleDraft {
  final RuleSource source;

  // The rule type for an address, IP or app; null when the input is not
  // understood.
  final RuleAction? type;
  final String input;

  // The list for [RuleSource.list].
  final String? listId;

  // The operator and conditions for [RuleSource.composite].
  final RuleAction op;
  final List<LogicalClause> clauses;

  // «More precise»: a destination port and a network (`TCP` or `UDP`) the
  // address or IP must also match. Empty and null mean any.
  final String port;
  final String? network;

  // For IP types: match on the IP only, without looking up the domain.
  final bool noResolve;
  final Destination dest;

  const RuleDraft({
    required this.source,
    this.type,
    this.input = '',
    this.listId,
    this.op = RuleAction.AND,
    this.clauses = const [],
    this.port = '',
    this.network,
    this.noResolve = true,
    this.dest = toVpn,
  });

  // A rule with conditions joined by an operator cannot send traffic to a
  // scenario: mihomo has no sub-rule form for it.
  bool get isLogic =>
      source == RuleSource.composite ||
      (_refinable && (port.trim().isNotEmpty || network != null));

  bool get _refinable =>
      (source == RuleSource.address || source == RuleSource.ip) &&
      ruleTypeRefinable(type);
}

// The condition [input] makes for a composite rule, typed as [type] or as
// [classifyRuleInput] understands it; null when it fits neither.
LogicalClause? ruleClause(
  String input, {
  RuleAction? type,
  Set<String> installedPackages = const {},
}) {
  final t =
      type ??
      classifyRuleInput(input, installedPackages: installedPackages).type;
  if (t == null) return null;
  final value = normalizeRuleValue(t, input);
  if (value == null) return null;
  return LogicalClause(action: t, params: value);
}

// The rule row [d] describes, or null while it is incomplete or a part does
// not fit its type. Apps are rows too: [withRuleDraft] decides where they go.
ScenarioRule? ruleDraftRow(RuleDraft d) {
  if (d.isLogic && d.dest is ToScenario) return null;
  switch (d.source) {
    case RuleSource.list:
      final id = d.listId;
      return id == null ? null : ListRule(listId: id, dest: d.dest);
    case RuleSource.composite:
      final clauses = d.clauses;
      if (clauses.isEmpty) return null;
      if (d.op == RuleAction.NOT && clauses.length != 1) return null;
      return LogicRule(op: d.op, clauses: clauses, dest: d.dest);
    case RuleSource.address || RuleSource.ip || RuleSource.app:
      final type = d.type;
      if (type == null) return null;
      if (!d.isLogic) {
        return buildRuleRow(
          type,
          d.input,
          d.dest,
          noResolve: ipMatchTypes.contains(type) ? d.noResolve : null,
        );
      }
      final value = normalizeRuleValue(type, d.input);
      if (value == null) return null;
      final port = d.port.trim();
      final ports = port.isEmpty
          ? null
          : normalizeRuleValue(RuleAction.DST_PORT, port);
      if (port.isNotEmpty && ports == null) return null;
      return LogicRule(
        op: RuleAction.AND,
        clauses: [
          LogicalClause(
            action: type,
            params: ipMatchTypes.contains(type) && d.noResolve
                ? '$value,no-resolve'
                : value,
          ),
          if (ports != null)
            LogicalClause(action: RuleAction.DST_PORT, params: ports),
          if (d.network case final net?)
            LogicalClause(action: RuleAction.NETWORK, params: net),
        ],
        dest: d.dest,
      );
  }
}

// [model] with the draft saved at the end of the rules of [scenario] (null is
// the profile's own chain), above «everything else». An app saved to the
// chain becomes the app's route instead, as the model keeps one per app.
// Null when the draft is not complete.
RoutingModel? withRuleDraft(
  RoutingModel model,
  RuleDraft d, {
  String? scenario,
}) {
  if (scenario == null &&
      d.source == RuleSource.app &&
      d.type == RuleAction.PROCESS_NAME) {
    return model.withNewRule(RuleAction.PROCESS_NAME, d.input, d.dest);
  }
  final row = ruleDraftRow(d);
  if (row == null) return null;
  return model.withRuleAdded(scenario, row);
}
