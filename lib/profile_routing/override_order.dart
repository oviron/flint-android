import 'package:flint/common/indexing.dart';
import 'package:flint/models/clash_config.dart';

/// The order key that moves rule [from] of [rules] (listed highest key
/// first, as stored) to [to]; null when no key fits between its new
/// neighbours.
String? orderKeyFor(List<Rule> rules, int from, int to) {
  final next = List<Rule>.of(rules);
  next.insert(to, next.removeAt(from));
  final above = to > 0 ? next[to - 1].order : null;
  final below = to < next.length - 1 ? next[to + 1].order : null;
  try {
    return indexing.generateKeyBetween(below, above);
  } catch (_) {
    return null;
  }
}
