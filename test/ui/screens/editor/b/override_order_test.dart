import 'package:flint/common/indexing.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final low = indexing.generateKeyBetween(null, null)!;
  final mid = indexing.generateKeyBetween(low, null)!;
  final high = indexing.generateKeyBetween(mid, null)!;
  // Stored highest key first.
  final rules = [
    Rule(id: 1, value: 'a', order: high),
    Rule(id: 2, value: 'b', order: mid),
    Rule(id: 3, value: 'c', order: low),
  ];

  test('a rule moved to the top gets a key above the top one', () {
    expect(orderKeyFor(rules, 2, 0)!.compareTo(high), greaterThan(0));
  });

  test('a rule moved down lands between its new neighbours', () {
    final key = orderKeyFor(rules, 0, 1)!;
    expect(key.compareTo(low), greaterThan(0));
    expect(key.compareTo(mid), lessThan(0));
  });
}
