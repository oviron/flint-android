import 'dart:async';

import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';

/// Bounded, dedupe-on-flight cache for connection-flag country lookups: a
/// rebuild must never re-hit the core for an IP it already resolved (or is
/// already resolving). FIFO eviction once [maxEntries] is reached.
///
/// Only the core's answers are kept, "no country" included; a lookup that
/// failed (the core not up, a database it cannot read) is not, so the next
/// ask tries again. The app builds one per run of the core
/// (`countryCodeCacheProvider`), as a restarted core may read another
/// database.
class CountryCodeCache {
  CountryCodeCache({required this.fetch, this.maxEntries = 500});

  final Future<IpInfo?> Function(String ip) fetch;
  final int maxEntries;

  final _entries = <String, IpInfo?>{};
  final _inFlight = <String, Future<IpInfo?>>{};

  bool containsKey(String ip) => _entries.containsKey(ip);

  IpInfo? peek(String ip) => _entries[ip];

  Future<IpInfo?> resolve(String ip) {
    if (_entries.containsKey(ip)) return Future.value(_entries[ip]);
    final pending = _inFlight[ip];
    if (pending != null) return pending;
    final lookup = _lookup(ip);
    _inFlight[ip] = lookup;
    // Never fails: _lookup catches. Runs after the line above even when the
    // lookup is already done.
    lookup.whenComplete(() => _inFlight.remove(ip)).ignore();
    return lookup;
  }

  Future<IpInfo?> _lookup(String ip) async {
    try {
      final info = await fetch(ip);
      _store(ip, info);
      return info;
    } catch (e) {
      // Without the address: it is the person's own traffic.
      commonPrint.log(
        'country lookup failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  void _store(String ip, IpInfo? info) {
    if (!_entries.containsKey(ip) && _entries.length >= maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    _entries[ip] = info;
  }
}
