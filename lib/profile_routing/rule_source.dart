import 'package:flint/enum/enum.dart';

// What a new rule matches on, as the «new rule» sheet offers it: an address
// (domain or geo category), an IP (range, country, operator or port), a list
// of the profile, an app, or several conditions at once.
enum RuleSource { address, ip, list, app, composite }

// The rule types each source holds, the usual one first.
const ruleSourceTypes = <RuleSource, List<RuleAction>>{
  RuleSource.address: [
    RuleAction.DOMAIN_SUFFIX,
    RuleAction.DOMAIN,
    RuleAction.DOMAIN_KEYWORD,
    RuleAction.DOMAIN_WILDCARD,
    RuleAction.DOMAIN_REGEX,
    RuleAction.GEOSITE,
  ],
  RuleSource.ip: [
    RuleAction.IP_CIDR,
    RuleAction.IP_CIDR6,
    RuleAction.SRC_IP_CIDR,
    RuleAction.GEOIP,
    RuleAction.IP_ASN,
    RuleAction.DST_PORT,
    RuleAction.SRC_PORT,
  ],
  RuleSource.list: [RuleAction.RULE_SET],
  RuleSource.app: [RuleAction.PROCESS_NAME],
  RuleSource.composite: [],
};

// Types no plain input suggests: they are only ever picked by hand.
const _handPickedTypes = <RuleSource, List<RuleAction>>{
  RuleSource.ip: [
    RuleAction.IP_SUFFIX,
    RuleAction.SRC_IP_SUFFIX,
    RuleAction.SRC_IP_ASN,
    RuleAction.SRC_GEOIP,
    RuleAction.NETWORK,
  ],
  RuleSource.app: [
    RuleAction.PROCESS_NAME_WILDCARD,
    RuleAction.PROCESS_NAME_REGEX,
    RuleAction.PROCESS_PATH,
    RuleAction.PROCESS_PATH_WILDCARD,
    RuleAction.PROCESS_PATH_REGEX,
    RuleAction.UID,
  ],
};

// Every type a rule may be given by hand, by source.
List<RuleAction> allRuleTypes(RuleSource source) => [
  ...ruleSourceTypes[source]!,
  ...?_handPickedTypes[source],
];

// The source a rule type belongs to; types the sheet does not offer count as
// an address.
RuleSource ruleSourceOf(RuleAction type) {
  for (final source in RuleSource.values) {
    if (allRuleTypes(source).contains(type)) return source;
  }
  return RuleSource.address;
}

// The ways to compare a domain, offered under «More precise»: with
// subdomains, the domain only, a word in it, a regex.
const domainMatchTypes = [
  RuleAction.DOMAIN_SUFFIX,
  RuleAction.DOMAIN,
  RuleAction.DOMAIN_KEYWORD,
  RuleAction.DOMAIN_REGEX,
];

// Types matched on an IP, where `no-resolve` decides whether a domain is
// looked up first.
const ipMatchTypes = {
  RuleAction.IP_CIDR,
  RuleAction.IP_CIDR6,
  RuleAction.IP_SUFFIX,
  RuleAction.GEOIP,
  RuleAction.IP_ASN,
};

// Whether a port and a network can narrow a rule of [type]: not one that is
// itself about a port or the network.
bool ruleTypeRefinable(RuleAction? type) => !const {
  RuleAction.DST_PORT,
  RuleAction.SRC_PORT,
  RuleAction.NETWORK,
}.contains(type);
