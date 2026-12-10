import 'package:flint/common/indexing.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/clash_config.dart';

/// An order key to store for a rule.
typedef OrderUpdate = ({int id, String order});

/// The keys that make [desired] (top to bottom) the stored order of a
/// profile's override rules, where the rule at [at] has just been put
/// there. The store lists the highest key first and rules without a key
/// last, so one key between keyed neighbours in order is enough; otherwise
/// (a neighbour without a key, two with the same key) every rule gets a
/// fresh key in the desired order.
List<OrderUpdate> placeUpdates(List<Rule> desired, int at) {
  final n = desired.length;
  final above = at > 0 ? desired[at - 1].order : null;
  final below = at < n - 1 ? desired[at + 1].order : null;
  final keyedNeighbours =
      (at == 0 || above != null) && (at == n - 1 || below != null);
  final inOrder = below == null || above == null || below.compareTo(above) < 0;
  if (keyedNeighbours && inOrder) {
    final key = indexing.generateKeyBetween(below, above);
    if (key != null) return [(id: desired[at].id, order: key)];
  }
  final keys = indexing.generateNKeysBetween(null, null, n);
  return [
    for (var i = 0; i < n; i++)
      if (desired[i].order != keys[n - 1 - i])
        (id: desired[i].id, order: keys[n - 1 - i]!),
  ];
}

/// Stores [rule] among the profile's override rules at [index] (0 = checked
/// first), in one transaction. Writing a rule clears its key, so an edited
/// rule is put back at its place the same way.
Future<void> putProfileRuleAt(
  RulesDao dao,
  int profileId,
  Rule rule,
  int index,
) => dao.transaction(() async {
  final others = [
    for (final r in await dao.allProfileAddedRules(profileId).get())
      if (r.id != rule.id) r,
  ];
  await dao.putProfileAddedRule(profileId, rule);
  final at = index.clamp(0, others.length);
  final desired = [...others]..insert(at, rule.copyWith(order: null));
  await _write(dao, profileId, placeUpdates(desired, at));
});

/// Moves rule [ruleId] to [index] of the profile's override rules.
Future<void> moveProfileRule(
  RulesDao dao,
  int profileId,
  int ruleId,
  int index,
) => dao.transaction(() async {
  final rules = await dao.allProfileAddedRules(profileId).get();
  final from = rules.indexWhere((r) => r.id == ruleId);
  if (from == -1) return;
  final to = index.clamp(0, rules.length - 1);
  if (from == to) return;
  final desired = List.of(rules);
  desired.insert(to, desired.removeAt(from));
  await _write(dao, profileId, placeUpdates(desired, to));
});

Future<void> _write(
  RulesDao dao,
  int profileId,
  List<OrderUpdate> updates,
) async {
  for (final u in updates) {
    await dao.orderProfileAddedRule(profileId, ruleId: u.id, order: u.order);
  }
}
