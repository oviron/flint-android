import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

/// Turns the subscriptions of a built config that the core cannot fetch
/// itself into provider files: it needs only where the profile's file is
/// (the app's paths), and says what it learns through [onQuota] and
/// [notify].
class SubscriptionMaterializer {
  /// A subscription's traffic quota, as its server reported it.
  final void Function(int profileId, String key, SubscriptionInfo info) onQuota;

  /// A subscription that could not be fetched and has no copy to serve.
  final void Function(String text) notify;

  const SubscriptionMaterializer({required this.onQuota, required this.notify});

  // Non-clash subscriptions (xray-JSON / base64 / SIP008 / sing-box / share
  // lists) can't be served to the core as a live provider, so the app fetches
  // and normalizes them here through the pipeline (dual-fetch), writes a
  // `proxies:` file, and flips the provider to `type: file`. Clash providers are
  // left for the core to fetch natively. The `xray` marker, set at add/edit
  // time, selects the subscriptions to materialize; markers never reach the core.
  //
  // With [preview] the config is only being looked at, so nothing outside it
  // learns of what was fetched.
  Future<void> materialize(
    Map<String, dynamic> config,
    Profile? profile, {
    bool preview = false,
  }) async {
    if (profile == null) return;
    final providers = config['proxy-providers'];
    if (providers is! Map || providers.isEmpty) return;

    final String rawYaml;
    try {
      rawYaml = await File(
        await appPath.getProfilePath(profile.id.toString()),
      ).readAsString();
    } catch (e) {
      // Without the file its subscriptions stay as the core would fetch
      // them, which it cannot for these.
      commonPrint.log(
        'profile ${profile.id} unread, subscriptions not converted: '
        '${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      return;
    }
    final onDisk = ProfileRulesDocument(rawYaml).proxyProviders;
    final keys = onDisk.keys
        .where(
          (k) => onDisk[k]!.raw['xray'] != null && providers.containsKey(k),
        )
        .toList();
    if (keys.isEmpty) return;

    // Single-writer group injection: mutating the shared config['proxy-groups']
    // concurrently would race, so collect per-provider remarks and inject after.
    final injects = await Future.wait(
      keys.map(
        (k) => _materializeOneProvider(
          providers[k],
          onDisk[k]!,
          k,
          profile.id,
          preview: preview,
        ),
      ),
    );
    for (final inj in injects) {
      if (inj != null) injectRemarkGroups(config, inj.key, inj.remarks);
    }
  }

  Future<({String key, List<RemarkGroup> remarks})?> _materializeOneProvider(
    dynamic entry,
    ProviderSpec onDisk,
    String key,
    int profileId, {
    required bool preview,
  }) async {
    if (entry is! Map) return null;
    // Fetch what the built config, scripts applied, asks for: its cache path
    // is keyed by that request, and another profile may share it.
    final spec = ProviderSpec({
      ...onDisk.raw,
      ...entry.cast<String, dynamic>(),
    });
    final path = (entry['path'] ?? spec.path)?.toString();
    if (path == null) return null;

    final grouped = splitsByRemark(spec);

    final base = <String, String>{};
    final rawHeader = spec.raw['header'];
    if (rawHeader is Map) {
      rawHeader.forEach((k, v) {
        base['$k'] = v is List && v.isNotEmpty ? '${v.first}' : '$v';
      });
    }

    var proxies = const <Map<String, dynamic>>[];
    var remarks = const <RemarkGroup>[];
    final url = spec.url;
    // A preview only looks at the config: it reads the cache, never the net.
    if (!preview && url != null && url.isNotEmpty) {
      try {
        final ingested = await ingest(url, headers: base.isEmpty ? null : base);
        notifyRefusedLinks(ingested.normalized.refused);
        final userinfo = ingested.meta.userinfo;
        if (userinfo != null) {
          onQuota(profileId, key, SubscriptionInfo.formHString(userinfo));
        }
        if (ingested.normalized.groups case final groups? when grouped) {
          // <key>-rNN-MM names let the provider be sliced per remark by filter.
          final slugged = slugXrayGroups(groups, key);
          proxies = slugged.proxies;
          remarks = slugged.remarks;
        } else {
          proxies = _uniqueProxyNames(ingested.normalized.proxies);
        }
      } catch (e) {
        commonPrint.log('provider $key materialize failed: ${errorText(e)}');
      }
    }

    final file = File(path);
    final metaFile = File('$path.remarks.json');
    if (proxies.isNotEmpty) {
      for (final warning in collectWeakCipherWarnings(proxies)) {
        commonPrint.log(warning, logLevel: LogLevel.warning);
      }
      await file.safeWriteAsStringAtomic(
        await encodeYamlTask({'proxies': proxies}),
      );
      if (grouped) {
        // Config is rebuilt each apply; persist the group descriptors so a later
        // apply whose fetch fails restores them from cache instead of reverting
        // Go to a flat list (mirrors the node sidecar's cache failover).
        await metaFile.safeWriteAsStringAtomic(
          jsonEncode([
            for (final r in remarks)
              {'label': r.label, 'slug': r.slug, 'count': r.count},
          ]),
        );
      }
    } else if (!await file.exists()) {
      // First fetch failed with no cache: write a valid empty provider (never a
      // dangling path) and surface the failure rather than a silent empty group.
      await file.safeWriteAsStringAtomic('proxies: []\n');
      if (!preview) {
        notify('$key: ${appLocalizations.networkException}');
      }
    } // else: upstream unreachable but a cache exists -> serve it (failover).

    // Failed/empty grouped fetch but a cached sidecar exists: recover the remark
    // descriptors from the meta cache so the grouping survives.
    if (grouped && remarks.isEmpty) {
      remarks = await _readCachedRemarks(metaFile);
    }

    entry['type'] = 'file';
    entry
      ..remove('url')
      ..remove('proxy')
      ..remove('header')
      ..remove('xray')
      ..remove('format');

    return remarks.isEmpty ? null : (key: key, remarks: remarks);
  }

  // A provider file needs unique proxy names; a subscription's own names are
  // usually unique, so collisions only get a numeric suffix.
  List<Map<String, dynamic>> _uniqueProxyNames(
    List<Map<String, dynamic>> proxies,
  ) {
    final used = <String>{};
    final out = <Map<String, dynamic>>[];
    for (var i = 0; i < proxies.length; i++) {
      var name = (proxies[i]['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) name = 'node-${i + 1}';
      var unique = name;
      var n = 2;
      while (used.contains(unique)) {
        unique = '$name-${n++}';
      }
      used.add(unique);
      out.add({...proxies[i], 'name': unique});
    }
    return out;
  }

  Future<List<RemarkGroup>> _readCachedRemarks(File metaFile) async {
    // None cached yet is no failure.
    if (!await metaFile.exists()) return const [];
    try {
      final decoded = jsonDecode(await metaFile.readAsString());
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (e is Map)
            (
              label: '${e['label']}',
              slug: '${e['slug']}',
              count: (e['count'] as num?)?.toInt() ?? 0,
            ),
      ];
    } catch (e) {
      commonPrint.log('cached remark groups unread: ${errorText(e)}');
      return const [];
    }
  }
}
