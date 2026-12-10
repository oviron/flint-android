import 'package:collection/collection.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';

typedef RoutingChange = RoutingModel? Function(RoutingModel);

// A profile's file on both sides of an edit, to go back.
typedef FileChange = ({String before, String after});

/// The profile's file [now] with [change] taken back, the one undo of every
/// edit: exactly the file before it while nothing else changed it since.
/// After another edit [undo] is made on the file as it is, as an edit
/// ([patchModel]), and the rules and the scenarios that edit left alone come
/// back line for line. Null when there is nothing to take back, or when the
/// file changed since and there is no [undo].
String? undoneFile(String now, FileChange change, RoutingChange? undo) {
  if (now == change.after) return change.before;
  if (undo == null) return null;
  var text = patchModel(now, undo);
  if (text == null) return null;
  final before = ProfileRulesDocument(change.before);
  final after = ProfileRulesDocument(change.after);
  final current = ProfileRulesDocument(now);
  const lines = ListEquality<String>();
  if (lines.equals(current.ruleLines, after.ruleLines) &&
      !lines.equals(ProfileRulesDocument(text).ruleLines, before.ruleLines)) {
    text = ProfileRulesDocument(text).withRuleLines(before.ruleLines);
  }
  const scenarios = MapEquality<String, List<RoutingRule>>(
    values: ListEquality(),
  );
  final undone = ProfileRulesDocument(text).subRules;
  if (scenarios.equals(current.subRules, after.subRules) &&
      !scenarios.equals(undone, before.subRules)) {
    text = ProfileRulesDocument(text).withSubRules(before.subRules);
  }
  return text;
}
