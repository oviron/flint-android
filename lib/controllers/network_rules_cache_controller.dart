import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flint/network_rules/model.dart' show NetworkRule;
import 'package:flint/providers/network_rules.dart' show bakeInTurn;
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/read_settled.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;

final networkRulesCacheControllerProvider =
    Provider<NetworkRulesCacheController>(NetworkRulesCacheController.new);

/// Bakes the bundles a start without the app switches to for the network
/// rules.
class NetworkRulesCacheController {
  final Ref _ref;

  NetworkRulesCacheController(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  ConfigBuilder get _builder => _ref.read(configBuilderProvider);

  // Bakes a bundle for each rule-referenced profile into a new directory of
  // the folder the resident reads: the final config.yaml, the build on the
  // old scripts beside it, and the profile's name, picks and app set for the
  // mirror, which names the bundles and so switches to them in one rename.
  // A profile that fails to build (e.g. deleted), or whose app set cannot be
  // read, gets no bundle: the resident does not switch to it, nor starts the
  // VPN for it. One the build refuses (an Override rule via VPN with no
  // group, a script error) has its refusal there instead, which the
  // resident shows. Nothing here
  // deletes a bundle; the mirror's writer prunes the ones no mirror names.
  // Reuses the foreground generation path (getProfileWithId + _finishConfig),
  // so a cached profile is the one applied live, its subscriptions read from
  // the copy the last apply fetched. Runs in the profile-edit queue: it never
  // reads a file an edit has saved but the core has not yet accepted. The
  // rules are read in the same turn, from the database (bakeInTurn).
  Future<({List<NetworkRule> rules, Map<int, NetworkRulesBundle> bundles})>
  rebuildNetworkRulesCache() => bakeInTurn(
    _profileQueue,
    rules: () => _ref.read(databaseProvider).networkRulesDao.watchAll().first,
    bake: bakeBundles,
  );

  /// The bundles of [profileIds], baked now (see [rebuildNetworkRulesCache]).
  Future<Map<int, NetworkRulesBundle>> bakeBundles(Set<int> profileIds) async {
    final cacheDir = await appPath.networkRulesCacheDirPath;
    // One bake, one name for all its directories: none is ever reused.
    final bake = DateTime.now().microsecondsSinceEpoch;
    final bundles = <int, NetworkRulesBundle>{};
    for (final id in profileIds) {
      final accessControl = await _networkRuleAccessControl(id);
      if (accessControl == null) continue;
      // The service may switch to this profile with no app to catch a
      // refusal, so a script not yet proven with it is checked here, and
      // the build on the scripts it ran before is kept beside it.
      final BakedProfile baked;
      try {
        baked = await buildProvenProfile(
          id,
          build: (id, scripts) async => _builder.getProfile(
            setupState: await _ref.readSettled(setupStateProvider(id).future),
            patchConfig: _ref.read(patchClashConfigProvider),
            scriptContents: scripts,
          ),
          rollbacks: _ref.read(scriptRollbacksProvider.notifier),
          check: (config) => scriptedConfigProblem(
            config,
            validate: (c) async =>
                _core.validateConfigWithData(await encodeYamlTask(c)),
          ),
        );
      } catch (e) {
        final reason = errorText(e);
        commonPrint.log('network-rules: profile $id not built: $reason');
        bundles[id] = NetworkRulesBundle.refused(
          name: _ref.read(profileProvider(id))?.label ?? '$id',
          reason: reason,
        );
        continue;
      }
      if (baked.config.isEmpty) {
        continue;
      }
      final name = '$id-$bake';
      final dir = join(cacheDir, name);
      await Directory(dir).create(recursive: true);
      await _bakeNetworkRulesConfig(
        id,
        baked.config,
        join(dir, networkRulesBundleConfigName),
      );
      final previous = baked.previous;
      if (previous != null) {
        await _bakeNetworkRulesConfig(
          id,
          previous,
          join(dir, networkRulesBundlePreviousName),
        );
      }
      final profile = _ref.read(profileProvider(id));
      bundles[id] = NetworkRulesBundle(
        dir: name,
        revision: profile?.revision,
        name: profile?.label ?? '$id',
        selectedMap: profile?.selectedMap ?? const {},
        accessControl: accessControl.toJson(),
        hasPrevious: previous != null,
      );
    }
    return bundles;
  }

  // The apps a start of this profile without the app tunnels; null when the
  // set cannot be read, and the profile then gets no bundle.
  Future<AccessControlProps?> _networkRuleAccessControl(int id) async {
    final isGlobalMode =
        _ref.read(patchClashConfigProvider).mode == Mode.global;
    try {
      return resolveEffectiveAccessControl(
        isGlobalMode: isGlobalMode,
        profileConfig: isGlobalMode
            ? null
            : await readProfileTunPackages(id, core: _core),
      );
    } catch (e) {
      commonPrint.log(
        'network-rules: the app set of profile $id is unread: ${errorText(e)}',
      );
      return null;
    }
  }

  Future<void> _bakeNetworkRulesConfig(
    int id,
    Map<String, dynamic> config,
    String path,
  ) async {
    // The resident applies this config itself; its provider files count too.
    final releaseCache = await _builder.reserveProviderFiles(id, config);
    try {
      await _builder.finishConfig(
        config,
        _ref.read(profileProvider(id)),
        cached: true,
      );
      // Its data on disk now; the directory entries before the mirror names
      // the bundle (publishNetworkRulesMirror).
      await File(path).writeAsString(await encodeYamlTask(config), flush: true);
    } finally {
      releaseCache();
    }
  }
}
