import 'package:flint/common/error_text.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';

/// Where site and country lists come from: the lists MetaCubeX builds daily
/// from the community's domain and address data, one small binary file per
/// list. The same catalogue as the desktop app.
const ruleListCatalogue =
    'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/';

/// Rules with lists of the catalogue added, and the providers they name.
typedef OnDemandLists = ({
  List<String> rules,
  Map<String, Map<String, Object?>> providers,
});

// Targets of the core itself: not a group to download through.
const _notAnExit = {'DIRECT', 'REJECT', 'REJECT-DROP', 'PASS', 'COMPATIBLE'};

/// Puts before each plain `GEOSITE` and `GEOIP` rule of [rules] a `RULE-SET`
/// rule over a list the core downloads, a few kilobytes each, through
/// [exit], the profile's exit group. A `GEOIP` list gets `no-resolve`: an
/// address rule must not cost a DNS lookup of every name.
///
/// The original rule stays right after its list, with the same target: a
/// list that is empty (not downloaded yet, missing from the catalogue, the
/// exit down) matches nothing, and the database rule still holds, so a
/// `GEOSITE,category-ads-all,REJECT` never falls through to `MATCH`.
///
/// Left as written: `GEOIP,LAN`, which the core answers without a
/// database; rules inside `AND`/`OR`/`NOT` and `SUB-RULE`; and every rule
/// when there is no exit group to download through, as a list is never
/// fetched past the user's own servers. Note the core puts the groups'
/// picks back only after the providers loaded, so a first download may go
/// through the exit's first server rather than the one picked.
///
/// A list never takes a name of [taken], the profile's own providers.
OnDemandLists onDemandLists(
  Iterable<String> rules, {
  required String? exit,
  Iterable<Object?> taken = const [],
}) {
  if (exit == null || _notAnExit.contains(exit.toUpperCase())) {
    return (rules: [...rules], providers: const {});
  }
  final reserved = {for (final name in taken) '$name'};
  final names = <String, String>{};
  final out = <String>[];
  final providers = <String, Map<String, Object?>>{};
  for (final rule in rules) {
    final (:fields, :src, :noResolve) = splitRuleLine(rule);
    final action = fields.isEmpty ? null : ruleActionOf(fields.first);
    final list = fields.length == 3 ? fields[1].toLowerCase() : '';
    final geoip = action == RuleAction.GEOIP;
    if ((action == RuleAction.GEOSITE || geoip) &&
        list.isNotEmpty &&
        !(geoip && list == 'lan')) {
      final kind = geoip ? 'geoip' : 'geosite';
      final name = names.putIfAbsent('$kind/$list', () {
        var name = '$kind-$list';
        while (reserved.contains(name)) {
          name = '$name-flint';
        }
        reserved.add(name);
        providers[name] = {
          'type': 'http',
          'behavior': geoip ? 'ipcidr' : 'domain',
          'format': 'mrs',
          'url': '$ruleListCatalogue$kind/$list.mrs',
          'interval': 86400,
          'proxy': exit,
        };
        return name;
      });
      out.add(
        [
          'RULE-SET',
          name,
          fields[2],
          if (geoip || noResolve) 'no-resolve',
          if (src) 'src',
        ].join(','),
      );
    }
    out.add(rule);
  }
  return (rules: out, providers: providers);
}

final _ownList = RegExp(r'^(geosite|geoip)-[^\s,]+$');

/// Whether [provider] is a name [onDemandLists] gives (a provider of the
/// profile's own may look the same).
bool isOnDemandListName(String provider) => _ownList.hasMatch(provider);

final _listFailure = RegExp(
  r'^(?:initial rule provider (?:geosite|geoip)-\S+ error: '
  r'|\[Provider\] (?:geosite|geoip)-\S+ pull error: )',
);

/// Whether a core log line is a list failing to download. The lists are
/// checked after each connect (CoreManager), which says what failed once;
/// a failed daily refresh keeps the last copy. Either way the line is no
/// news to show.
bool isRuleListFailure(String payload) => _listFailure.hasMatch(payload.trim());

/// Whether a download error is the catalogue saying it has no such list.
bool isMissingList(String error) => error.trimLeft().startsWith('404');

/// A rule provider as the core reports it.
typedef CoreRuleProvider = ({String name, String vehicleType, int count});

/// A list that is still empty after one more download, and why.
typedef EmptyList = ({String name, String error});

/// Asks the core once more for each list of [onDemandLists] that is empty
/// (its first download failed: often the exit was not up yet, and the core
/// itself would wait a day) and returns those still empty. Read from the
/// core, not from its log, which only runs while the app shows logs.
Future<List<EmptyList>> retryEmptyLists(
  Iterable<CoreRuleProvider> providers,
  Future<String> Function(String name) update,
) async {
  final left = <EmptyList>[];
  for (final p in providers) {
    if (p.vehicleType != 'HTTP' || p.count > 0 || !isOnDemandListName(p.name)) {
      continue;
    }
    String error;
    try {
      error = await update(p.name);
    } catch (e) {
      error = errorText(e);
    }
    if (error.isNotEmpty) left.add((name: p.name, error: error));
  }
  return left;
}
