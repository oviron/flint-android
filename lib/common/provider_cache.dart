import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flint/common/file.dart';
import 'package:path/path.dart';

const _providerTypes = {
  'proxy-providers': 'proxies',
  'rule-providers': 'rules',
};
const _sidecar = '.remarks.json';

/// What an http provider's cached file is keyed by: the request, and for a
/// subscription the app converts (`xray`), the conversion and the provider's
/// name, which its nodes carry.
String providerCacheKey(
  String name,
  Map<Object?, Object?> provider, {
  required Object? userAgent,
}) {
  final xray = provider['xray'];
  return json.encode([
    provider['url'],
    provider['header'],
    userAgent,
    // mihomo stores a body cut at the limit; 0 is no limit.
    if (provider['size-limit'] case final limit? when '$limit' != '0') '$limit',
    if (xray != null) ...[xray, name],
  ]);
}

/// Where the http provider of [key] ([providerCacheKey]) is cached. Every
/// profile shares the cache.
String providerCachePath(String providersPath, String type, String key) =>
    join(providersPath, type, _sha256Hex(key));

/// An http provider in the cache: its [type] folder and its key
/// ([providerCacheKey]).
typedef CachedProvider = ({String type, String key});

// The caches found with no file under an MD5 name left.
final _legacyGone = <String>{};

/// The cache named its files by the MD5 of their key before it took the
/// SHA-256. Moves what [providers] still have under the old names, the
/// body and the remark groups each on its own, so a move cut short is
/// finished by the next call; a file fetched since under the new name stays,
/// and the old one goes. Once no file of the cache has an old name, a call
/// does nothing.
Future<void> moveLegacyProviderCache(
  String providersPath,
  Iterable<CachedProvider> providers,
) => _serial(() async {
  if (_legacyGone.contains(providersPath)) return;
  for (final (:type, :key) in providers) {
    final from = join(providersPath, type, _md5Hex(key));
    final to = providerCachePath(providersPath, type, key);
    for (final suffix in ['', _sidecar]) {
      await _moveUnlessThere(File('$from$suffix'), '$to$suffix');
    }
  }
  if (!await _hasLegacyFiles(providersPath)) _legacyGone.add(providersPath);
});

Future<void> _moveUnlessThere(File from, String to) async {
  if (!await from.exists()) return;
  if (await File(to).exists()) {
    await from.delete();
    return;
  }
  await from.rename(to);
}

final _legacyFile = RegExp(r'^[0-9a-f]{32}(\.remarks\.json)?$');

Future<bool> _hasLegacyFiles(String providersPath) async {
  for (final type in _providerTypes.values) {
    final dir = Directory(join(providersPath, type));
    if (!await dir.exists()) continue;
    await for (final file in dir.list()) {
      if (_legacyFile.hasMatch(basename(file.path))) return true;
    }
  }
  return false;
}

String _sha256Hex(String input) =>
    sha256.convert(utf8.encode(input)).toString();

String _md5Hex(String input) => md5.convert(utf8.encode(input)).toString();

// Index edits and the sweep run one at a time: two profiles applied at once
// would each sweep by an index missing the other's files.
Future<void> _lock = Future.value();

Future<T> _serial<T>(Future<T> Function() task) {
  final run = _lock.then((_) => task());
  _lock = run.then((_) {}, onError: (_) {});
  return run;
}

// Files of configs still on their way to the core: a sweep meanwhile keeps them.
final _held = <String, int>{};

void _hold(Iterable<String> paths) {
  for (final path in paths) {
    _held[path] = (_held[path] ?? 0) + 1;
  }
}

void _unhold(Iterable<String> paths) {
  for (final path in paths) {
    final left = (_held[path] ?? 1) - 1;
    left > 0 ? _held[path] = left : _held.remove(path);
  }
}

/// Before a built [config] of [profileId] reaches the core: records the files
/// it uses next to those it used before. Call the result once the config is
/// applied or given up, to end the hold that keeps its files from any sweep.
Future<void Function()> reserveProviderCache(
  String providersPath,
  int profileId,
  Map<String, dynamic> config,
) => _serial(() async {
  final used = _used(providersPath, config);
  _hold(used);
  final index = await _readIndex(providersPath);
  index['$profileId'] = {...?index['$profileId'], ...used}.toList();
  await _writeIndex(providersPath, index);
  var done = false;
  return () {
    if (done) return;
    done = true;
    _unhold(used);
  };
});

/// Once the core applied [config] of [profileId]: records only the files it
/// uses and drops those no profile in [liveIds] uses.
Future<void> claimProviderCache(
  String providersPath,
  int profileId,
  Map<String, dynamic> config,
  Iterable<int> liveIds,
) => _serial(() async {
  final index = await _readIndex(providersPath);
  index['$profileId'] = _used(providersPath, config);
  await _sweep(providersPath, index, liveIds);
});

/// The cache files a profile runs with, kept while a change to it may still
/// be taken back.
class ProviderCacheHold {
  final String _providersPath;
  final List<String> _paths;
  final Map<String, List<int>> _nodes;
  var _released = false;

  ProviderCacheHold._(this._providersPath, this._paths, this._nodes);

  /// Puts back the servers as they were: a config tried meanwhile may have
  /// the same subscription with other ones.
  Future<void> restore() => _serial(() async {
    for (final MapEntry(key: path, value: bytes) in _nodes.entries) {
      final file = File(join(_providersPath, path));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    }
  });

  /// Lets the next sweep take what is no longer used.
  void release() {
    if (_released) return;
    _released = true;
    _unhold(_paths);
  }
}

/// Keeps what [profileId] runs with from any sweep until it is released.
Future<ProviderCacheHold> holdProviderCache(
  String providersPath,
  int profileId,
) => _serial(() async {
  final paths = (await _readIndex(providersPath))['$profileId'] ?? const [];
  final nodes = <String, List<int>>{};
  for (final path in paths) {
    if (split(path).first != _providerTypes['proxy-providers']) continue;
    for (final name in [path, '$path$_sidecar']) {
      final file = File(join(providersPath, name));
      if (await file.exists()) nodes[name] = await file.readAsBytes();
    }
  }
  _hold(paths);
  return ProviderCacheHold._(providersPath, paths, nodes);
});

/// Runs [task] with the proxy providers of [config] on copies of their files,
/// so a config that is only being looked at does not touch the cache of one
/// that runs. The copies, and the paths to them, are gone afterwards.
Future<T> withScratchProviders<T>(
  Map<String, dynamic> config,
  Future<T> Function() task,
) async {
  final scratch = await Directory.systemTemp.createTemp('providers');
  final paths = Map<Map<Object?, Object?>, String>.identity();
  try {
    if (config['proxy-providers'] case final Map<Object?, Object?> providers) {
      for (final provider in providers.values) {
        if (provider case final Map<Object?, Object?> provider
            when provider['path'] is String) {
          final path = provider['path'] as String;
          final copy = join(scratch.path, '${paths.length}');
          for (final suffix in ['', _sidecar]) {
            final file = File('$path$suffix');
            if (await file.exists()) await file.copy('$copy$suffix');
          }
          paths[provider] = path;
          provider['path'] = copy;
        }
      }
    }
    return await task();
  } finally {
    for (final MapEntry(key: provider, value: path) in paths.entries) {
      provider['path'] = path;
    }
    await scratch.delete(recursive: true);
  }
}

/// Forgets a deleted profile's cache files, keeping those another uses.
Future<void> releaseProviderCache(
  String providersPath,
  int profileId,
  Iterable<int> liveIds,
) => _serial(() async {
  final index = await _readIndex(providersPath)
    ..remove('$profileId');
  await _sweep(providersPath, index, liveIds);
});

/// Takes in the cache the other local build of the app handed over in [from],
/// its index included; files only this build used go with the next sweep.
/// Each file replaces its target by a rename, never half written; returns
/// the files put in place, for the caller to sync.
Future<List<String>> importProviderCache(String providersPath, String from) =>
    _serial(() async {
      final placed = <String>[];
      if (!await Directory(from).exists()) return placed;
      await for (final file in Directory(from).list(recursive: true)) {
        if (file is! File) continue;
        final target = join(providersPath, relative(file.path, from: from));
        await Directory(dirname(target)).create(recursive: true);
        final copy = await file.copy('$target.transfer');
        await copy.rename(target);
        placed.add(target);
      }
      return placed;
    });

// The cache files [config] uses, by path under [providersPath].
List<String> _used(String providersPath, Map<String, dynamic> config) {
  // The core resolves a relative path against its home, two levels up.
  final home = dirname(dirname(providersPath));
  return [
    for (final MapEntry(:key, value: type) in _providerTypes.entries)
      if (config[key] case final Map<Object?, Object?> providers)
        for (final provider in providers.values)
          if (provider case {'path': final String path})
            if (normalize(join(home, path)) case final full
                when isWithin(join(providersPath, type), full))
              // A materialized subscription is a file provider in the cache.
              relative(full, from: providersPath),
  ];
}

File _indexFile(String providersPath) =>
    File(join(providersPath, 'index.json'));

// A missing index is a fresh start; an unreadable one throws, as an empty one
// would make the sweep take every other profile's files.
Future<Map<String, List<String>>> _readIndex(String providersPath) async {
  final file = _indexFile(providersPath);
  if (!await file.exists()) return {};
  final decoded = json.decode(await file.readAsString());
  return {
    for (final MapEntry(:key, :value) in (decoded as Map).entries)
      '$key': [for (final path in value as List) '$path'],
  };
}

Future<void> _writeIndex(
  String providersPath,
  Map<String, List<String>> index,
) async {
  await _indexFile(providersPath).parent.create(recursive: true);
  await _indexFile(providersPath).safeWriteAsStringAtomic(json.encode(index));
}

// Only cache files (64-char SHA-256 or legacy 32-char MD5) and their sidecars:
// a `.tmp` of a write still running stays.
final _cacheFile = RegExp(r'^([0-9a-f]{32}|[0-9a-f]{64})(\.remarks\.json)?$');

Future<void> _sweep(
  String providersPath,
  Map<String, List<String>> index,
  Iterable<int> liveIds,
) async {
  index.removeWhere((id, _) => !liveIds.contains(int.tryParse(id)));
  await _writeIndex(providersPath, index);
  final kept = {for (final paths in index.values) ...paths, ..._held.keys};
  for (final type in _providerTypes.values) {
    final dir = Directory(join(providersPath, type));
    if (!await dir.exists()) continue;
    await for (final file in dir.list()) {
      final name = basename(file.path);
      if (file is! File || !_cacheFile.hasMatch(name)) continue;
      final stem = name.endsWith(_sidecar)
          ? name.substring(0, name.length - _sidecar.length)
          : name;
      if (!kept.contains(join(type, stem))) {
        await file.delete();
      }
    }
  }
}
