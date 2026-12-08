import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';

// Where the editor shows a line of the profile's `rules:`.
sealed class RulePlace {
  const RulePlace();
}

// Among the rules, at [index] of the model's global rules.
final class ChainPlace extends RulePlace {
  final int index;

  const ChainPlace(this.index);

  @override
  bool operator ==(Object other) => other is ChainPlace && other.index == index;

  @override
  int get hashCode => index.hashCode;
}

// The route of an app.
final class AppPlace extends RulePlace {
  final String packageName;

  const AppPlace(this.packageName);

  @override
  bool operator ==(Object other) =>
      other is AppPlace && other.packageName == packageName;

  @override
  int get hashCode => packageName.hashCode;
}

// «Everything else», the MATCH at the end.
final class FallbackPlace extends RulePlace {
  const FallbackPlace();
}

// The place of rule [number], counted from 1 in the file; null when the file
// has no such rule.
RulePlace? rulePlaceOf(String yaml, int number) {
  final rules = ProfileRulesDocument(yaml).rules;
  if (number < 1 || number > rules.length) return null;
  final rule = rules[number - 1];
  final match = rules.indexWhere(isMatchRule);
  if (isMatchRule(rule)) return const FallbackPlace();
  // Below the MATCH nothing is shown, as nothing gets there.
  if (match != -1 && number - 1 > match) return null;
  if (_appOf(rule) case final app?) return AppPlace(app);
  return ChainPlace(
    rules.take(number - 1).where((r) => _appOf(r) == null).length,
  );
}

String? _appOf(RoutingRule r) => switch (r) {
  AppToSubRuleRoute(:final packageName) => packageName,
  TypedRule(action: RuleAction.PROCESS_NAME, :final value) => value,
  _ => null,
};
