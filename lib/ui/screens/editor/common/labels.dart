import 'package:collection/collection.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/services/country_codes.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/widgets.dart';

// How the editor names routes, rule types and rules.

RouteKind routeKindOf(Destination d) => switch (d) {
  ToVpn() => RouteKind.vpn,
  ToBypass() => RouteKind.direct,
  ToBlock() => RouteKind.block,
  ToScenario() => RouteKind.scenario,
};

// The pill for [d]; a scenario or a group is named, the rest use the pill's own words.
RoutePill routePill(Destination d, {VoidCallback? onTap}) => RoutePill(
  kind: routeKindOf(d),
  label: switch (d) {
    ToScenario(:final name) || ToGroup(:final name) => name,
    _ => null,
  },
  onTap: onTap,
);

String routeLabel(AppLocalizations l10n, Destination d) => switch (d) {
  ToGroup(:final name) => name,
  ToVpn() => l10n.routeViaVpn,
  ToBypass() => l10n.routeDirect,
  ToBlock() => l10n.edARouteBlock,
  ToScenario(:final name) => name,
};

// Where an app goes, as its pill and its sheet say it. With every app in the
// tunnel a bypass cannot leave it: the core sends it on directly from there.
// With no route of its own ([d] null) the rules decide.
String appRouteLabel(AppLocalizations l10n, RoutingModel m, Destination? d) =>
    d == null
    ? l10n.edARouteByRules
    : d is ToBypass && m.tunnelMode == TunnelMode.all
    ? l10n.edARouteDirectly
    : routeLabel(l10n, d);

String ruleTypeLabel(AppLocalizations l10n, RuleAction type) => switch (type) {
  RuleAction.DOMAIN => l10n.edATypeDomain,
  RuleAction.DOMAIN_SUFFIX => l10n.edATypeSuffix,
  RuleAction.DOMAIN_KEYWORD => l10n.edATypeKeyword,
  RuleAction.DOMAIN_WILDCARD => l10n.edATypeWildcard,
  RuleAction.DOMAIN_REGEX => l10n.edATypeRegex,
  RuleAction.GEOSITE => l10n.edATypeGeosite,
  RuleAction.IP_CIDR => l10n.edATypeIp,
  RuleAction.IP_CIDR6 => l10n.edATypeIp6,
  RuleAction.SRC_IP_CIDR => l10n.edATypeSrcIp,
  RuleAction.GEOIP => l10n.edATypeCountry,
  RuleAction.IP_ASN => l10n.edATypeAsn,
  RuleAction.DST_PORT => l10n.edATypePort,
  RuleAction.SRC_PORT => l10n.edATypeSrcPort,
  RuleAction.PROCESS_NAME => l10n.edATypeApp,
  RuleAction.RULE_SET => l10n.edATypeList,
  RuleAction.NETWORK => l10n.edATypeNetwork,
  RuleAction.IP_SUFFIX => l10n.edATypeIpSuffix,
  RuleAction.SRC_IP_SUFFIX => l10n.edATypeSrcIpSuffix,
  RuleAction.SRC_IP_ASN => l10n.edATypeSrcAsn,
  RuleAction.SRC_GEOIP => l10n.edATypeSrcCountry,
  RuleAction.PROCESS_NAME_WILDCARD => l10n.edATypeAppWildcard,
  RuleAction.PROCESS_NAME_REGEX => l10n.edATypeAppRegex,
  RuleAction.PROCESS_PATH => l10n.edATypeAppPath,
  RuleAction.PROCESS_PATH_WILDCARD => l10n.edATypeAppPathWildcard,
  RuleAction.PROCESS_PATH_REGEX => l10n.edATypeAppPathRegex,
  RuleAction.UID => l10n.edATypeUid,
  RuleAction.AND || RuleAction.OR || RuleAction.NOT => logicOpLabel(l10n, type),
  _ => type.value,
};

String ruleSourceLabel(AppLocalizations l10n, RuleSource s) => switch (s) {
  RuleSource.address => l10n.edASrcAddress,
  RuleSource.ip => 'IP',
  RuleSource.list => l10n.edASrcList,
  RuleSource.app => l10n.edATypeApp,
  RuleSource.composite => l10n.edATypeComposite,
};

String logicOpLabel(AppLocalizations l10n, RuleAction op) => switch (op) {
  RuleAction.OR => l10n.edAOpOr,
  RuleAction.NOT => l10n.edAOpNot,
  _ => l10n.edAOpAnd,
};

// Lets a long domain wrap at its dots instead of mid-label.
String breakAtDots(String value) => value.replaceAll('.', '.$wrapMark');

const wrapMark = '\u200B';

/// The flag and the name of a country the editor offers; any other goes by
/// its code.
String countryLabel(AppLocalizations l10n, String code) {
  final upper = code.toUpperCase();
  final name = switch (upper) {
    'RU' => l10n.edACountryRU,
    'US' => l10n.edACountryUS,
    'DE' => l10n.edACountryDE,
    'NL' => l10n.edACountryNL,
    'GB' => l10n.edACountryGB,
    'FR' => l10n.edACountryFR,
    'FI' => l10n.edACountryFI,
    'SE' => l10n.edACountrySE,
    'TR' => l10n.edACountryTR,
    'JP' => l10n.edACountryJP,
    'SG' => l10n.edACountrySG,
    _ => null,
  };
  final flag = routingCountries.firstWhereOrNull((c) => c.code == upper)?.flag;
  return name == null || flag == null ? code : '$flag $name';
}

String clauseLabel(AppLocalizations l10n, LogicalClause c) =>
    '${ruleTypeLabel(l10n, c.action)}: ${_clauseValue(c)}';

// A condition's value without the DNS flag written after it.
String _clauseValue(LogicalClause c) => c.params.split(',no-resolve').first;

// What a rule matches, as its row title.
String ruleTitle(AppLocalizations l10n, ScenarioRule r, RoutingModel model) =>
    switch (r) {
      ListRule(:final listId) => _listName(model, listId),
      CountryRule(:final countryCode) => countryLabel(l10n, countryCode),
      MatchRule(:final value) => breakAtDots(value),
      LogicRule(:final clauses) =>
        clauses.map((c) => breakAtDots(_clauseValue(c))).join(' · '),
      // A rule to a group: its row shows the group on its own.
      RawScenarioRule(:final raw) => switch (readableRule(r)) {
        RawScenarioRule() => raw.serialize(),
        final row => ruleTitle(l10n, row, model),
      },
    };

// The rule's type in words, as its row subtitle.
String ruleSubtitle(AppLocalizations l10n, ScenarioRule r) => switch (r) {
  ListRule() => l10n.edATypeList,
  CountryRule() => l10n.edATypeCountry,
  MatchRule(:final action) => ruleTypeLabel(l10n, action),
  LogicRule(:final op) =>
    '${l10n.edATypeComposite} · ${logicOpLabel(l10n, op)}',
  RawScenarioRule() => switch (readableRule(r)) {
    RawScenarioRule() => l10n.edATypeOther,
    final row => ruleSubtitle(l10n, row),
  },
};

String _listName(RoutingModel model, String id) {
  for (final l in model.lists) {
    if (l.id == id) return l.name;
  }
  return id;
}

// «A and B», or «A, B and 3 more» past [max] names.
String namesSummary(AppLocalizations l10n, List<String> names, {int max = 2}) {
  if (names.length <= 1) return names.join();
  if (names.length == 2) {
    return l10n.edANamesTwo(names[0], names[1]);
  }
  if (names.length <= max) {
    return l10n.edANamesTwo(
      names.sublist(0, names.length - 1).join(', '),
      names.last,
    );
  }
  return l10n.edANamesMore(names.take(max).join(', '), names.length - max);
}

// An app's name, or its package when the phone does not list it.
String appTitle(Map<String, String> labels, String packageName) =>
    labels[packageName] ?? packageName;

String tunnelModeLabel(AppLocalizations l10n, TunnelMode mode) =>
    switch (mode) {
      TunnelMode.all => l10n.edAModeAll,
      TunnelMode.whitelist => l10n.edAModeSelected,
      TunnelMode.blacklist => l10n.edAModeExcept,
    };
