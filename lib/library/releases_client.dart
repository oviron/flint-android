import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flint/library/model.dart';

// GitHub by the app's own route, as every request of the app goes.
Dio _directDio() => Dio()
  ..httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () => HttpClient()..findProxy = (_) => 'DIRECT',
  );

class ReleasesClient {
  final Dio _dio = _directDio();

  // Unauthenticated GitHub API: 60 req/hr. Callers should cache and refresh on demand.
  Future<List<LibraryRelease>> fetch(String label) async {
    final res = await _dio.get<List<dynamic>>(
      'https://api.github.com/repos/${repoFor(label)}/releases',
      options: Options(headers: {'Accept': 'application/vnd.github+json'}),
    );
    final out = <LibraryRelease>[];
    for (final raw in res.data ?? const []) {
      final r = (raw as Map).cast<String, dynamic>();
      final assets = ((r['assets'] as List?) ?? const [])
          .map((a) => (a as Map).cast<String, dynamic>())
          .toList();
      final meta = assets.firstWhereOrNull(
        (a) => (a['name'] as String).endsWith('.metadata.json'),
      );
      final aar = assets.firstWhereOrNull(
        (a) => (a['name'] as String).endsWith('.aar'),
      );
      final asc = assets.firstWhereOrNull(
        (a) => (a['name'] as String).endsWith('.aar.asc'),
      );
      final sig = assets.firstWhereOrNull(
        (a) => (a['name'] as String).endsWith('.aar.sig'),
      );
      if (meta == null || aar == null || asc == null) continue;

      final tag = r['tag_name'] as String;
      final version = tag.startsWith('v') ? tag.substring(1) : tag;
      // Every core the app can run (bridge ABI 4, v0.3.17 on) is signed twice.
      if (sig == null) continue;

      final metaRes = await _dio.get<String>(
        meta['browser_download_url'] as String,
        options: Options(responseType: ResponseType.plain),
      );
      final m = (jsonDecode(metaRes.data ?? '{}') as Map)
          .cast<String, dynamic>();
      final core = (m['core'] as Map?)?.cast<String, dynamic>() ?? const {};

      out.add(
        LibraryRelease(
          label: label,
          version: version,
          coreName: core['name'] as String? ?? label,
          coreVersion: core['version'] as String? ?? '',
          bridgeAbi: (m['bridgeABI'] as num?)?.toInt() ?? -1,
          abis: ((m['abis'] as List?) ?? const []).cast<String>(),
          aarUrl: aar['browser_download_url'] as String,
          ascUrl: asc['browser_download_url'] as String,
          sigUrl: sig['browser_download_url'] as String,
          sha256: m['sha256'] as String? ?? '',
        ),
      );
    }
    return out;
  }

  // Downloads .aar, .asc and .sig into [tempDirPath] via a .part temp +
  // atomic rename.
  Future<({String aar, String asc, String sig})> download(
    LibraryRelease rel,
    String tempDirPath,
  ) async {
    final base = '$tempDirPath/${rel.label}-v${rel.version}';
    final aar = '$base.aar';
    final asc = '$aar.asc';
    await _downloadTo(rel.aarUrl, aar);
    await _downloadTo(rel.ascUrl, asc);
    final sig = '$aar.sig';
    await _downloadTo(rel.sigUrl, sig);
    return (aar: aar, asc: asc, sig: sig);
  }

  /// Removes what [download] put in [tempDirPath] for [rel], finished or
  /// not: once installed the core lives in its own folder, and the archive
  /// (tens of MB) is of no further use.
  static Future<void> discard(LibraryRelease rel, String tempDirPath) async {
    final aar = '$tempDirPath/${rel.label}-v${rel.version}.aar';
    for (final path in [aar, '$aar.asc', '$aar.sig']) {
      for (final file in [File(path), File('$path.part')]) {
        try {
          if (await file.exists()) await file.delete();
        } on FileSystemException {
          // The cache is the system's to clear as well.
        }
      }
    }
  }

  Future<void> _downloadTo(String url, String dest) async {
    final part = '$dest.part';
    await _dio.download(url, part);
    await File(part).rename(dest);
  }
}
