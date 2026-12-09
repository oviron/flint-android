import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_codec.dart';

/// Where site and country lists come from: the lists MetaCubeX builds daily
/// from the community's domain and address data, one small binary file per
/// list. The same catalogue as the desktop app.
const ruleListCatalogue =
    'https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/';

/// Rules turned into rule sets of the catalogue, and the providers they name.
typedef OnDemandLists = ({
  List<String> rules,
  Map<String, Map<String, Object?>> providers,
});

/// Turns the `GEOSITE` and `GEOIP` rules among [rules] into `RULE-SET` rules
/// over lists the core downloads one by one, a few kilobytes each, through
/// [proxy], instead of reading the whole databases. A `GEOIP` rule gets
/// `no-resolve`: an address rule must not cost a DNS lookup of every name.
/// `GEOIP,LAN` stays: the core answers it without a database. A name of
/// [taken] is not reused for another list.
OnDemandLists onDemandLists(
  Iterable<String> rules, {
  required String proxy,
  Map<Object?, Object?> taken = const {},
}) {
  final out = <String>[];
  final providers = <String, Map<String, Object?>>{};
  for (final rule in rules) {
    final (:fields, :src, :noResolve) = splitRuleLine(rule);
    final action = fields.isEmpty ? null : ruleActionOf(fields.first);
    final list = fields.length == 3 ? fields[1].toLowerCase() : '';
    final geoip = action == RuleAction.GEOIP;
    if ((action != RuleAction.GEOSITE && !geoip) ||
        list.isEmpty ||
        (geoip && list == 'lan')) {
      out.add(rule);
      continue;
    }
    final kind = geoip ? 'geoip' : 'geosite';
    final url = '$ruleListCatalogue$kind/$list.mrs';
    var name = '$kind-$list';
    // A provider of the profile's own under that name keeps it.
    bool ownTaken(String name) => switch (taken[name]) {
      null => false,
      final Map<Object?, Object?> own => own['url'] != url,
      _ => true,
    };
    while (ownTaken(name)) {
      name = '$name-flint';
    }
    providers[name] = {
      'type': 'http',
      'behavior': geoip ? 'ipcidr' : 'domain',
      'format': 'mrs',
      'url': url,
      'interval': 86400,
      // Fetched through the exit: the catalogue's host is not reachable
      // from every network.
      'proxy': proxy,
    };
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
  return (rules: out, providers: providers);
}

/// What the core said about a list of [onDemandLists] that did not load:
/// the [provider] it named, the [list] as the user's rule names it.
typedef RuleListFailure = ({
  String provider,
  String list,
  String error,
  bool missing,
});

final _initialFailure = RegExp(
  r'^initial rule provider (((?:geosite|geoip)-\S+?)(?:-flint)*) error: (.+)$',
);
final _pullFailure = RegExp(
  r'^\[Provider\] (?:geosite|geoip)-\S+ pull error: ',
);

/// The list a core log line says could not be loaded, and why; [missing]
/// when the catalogue has no such list. Null for any other line.
RuleListFailure? ruleListFailure(String payload) {
  final match = _initialFailure.firstMatch(payload.trim());
  if (match == null) return null;
  final error = match[3]!;
  return (
    provider: match[1]!,
    list: match[2]!,
    error: error,
    missing: error.startsWith('404 '),
  );
}

/// Whether a core log line is a list failing to refresh: its last copy is
/// still in use, so it is no news to show.
bool isRuleListRefreshFailure(String payload) =>
    _pullFailure.hasMatch(payload.trim());

/// Asks the core again for a list whose first download failed: the core
/// itself would wait a day, and the exit is often only a moment from up.
/// A few tries, further apart each time, until one loads or the catalogue
/// turns out not to have it.
class RuleListRetry {
  /// Downloads one list; an empty answer when it loaded, else why not.
  final Future<String> Function(String provider) update;
  final List<Duration> delays;
  final _timers = <String, Timer>{};

  RuleListRetry(
    this.update, {
    this.delays = const [
      Duration(seconds: 30),
      Duration(minutes: 2),
      Duration(minutes: 10),
    ],
  });

  /// [provider] did not load; a retry already under way goes on.
  void failed(String provider) {
    if (!_timers.containsKey(provider)) _schedule(provider, 0);
  }

  void _schedule(String provider, int attempt) {
    if (attempt >= delays.length) {
      _timers.remove(provider);
      return;
    }
    _timers[provider] = Timer(delays[attempt], () async {
      String error;
      try {
        error = await update(provider);
      } catch (e) {
        error = '$e';
      }
      if (!_timers.containsKey(provider)) return;
      if (error.isEmpty || error.startsWith('404 ')) {
        _timers.remove(provider);
      } else {
        _schedule(provider, attempt + 1);
      }
    });
  }

  void cancel() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
