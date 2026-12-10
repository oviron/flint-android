part of '../controller.dart';

typedef ProfileCacheEntry = ({
  Map<String, String> selectedMap,
  String name,
  AccessControlProps? accessControl,
});

extension NetworkRulesCacheControllerExt on AppController {
  // Bake the final config.yaml for each rule-referenced profile into the dir
  // the resident reads, then return each profile's {selectedMap, name} for the
  // mirror. A profile that fails to build (e.g. deleted) is skipped; stale
  // cache files are pruned so the resident never reads an orphan. Reuses the
  // foreground generation path (getProfileWithId + _finishConfig), so a cached
  // profile is the one applied live, its subscriptions read from the copy
  // the last apply fetched. Runs in the
  // profile-edit queue: it never reads a file an edit has saved but the core
  // has not yet accepted.
  Future<Map<int, ProfileCacheEntry>> rebuildNetworkRulesCache(
    Set<int> profileIds,
  ) => globalState.profileQueue.run(
    () => _rebuildNetworkRulesCache(profileIds),
    // Set off by a change an apply makes, it reads files once that settles.
    reentrant: false,
  );

  Future<Map<int, ProfileCacheEntry>> _rebuildNetworkRulesCache(
    Set<int> profileIds,
  ) async {
    final dir = Directory(await appPath.networkRulesCacheDirPath);
    if (profileIds.isNotEmpty && !dir.existsSync()) {
      await dir.create(recursive: true);
    }
    final entries = <int, ProfileCacheEntry>{};
    final withPrevious = <int>{};
    for (final id in profileIds) {
      // The service may switch to this profile with no app to catch a
      // refusal, so a script not yet proven with it is checked here, and
      // the build on the scripts it ran before is kept beside it.
      final baked = await buildProvenProfile(
        id,
        build: (id, scripts) => getProfileWithId(id, scriptContents: scripts),
        rollbacks: _ref.read(scriptRollbacksProvider.notifier),
        check: (config) => scriptedConfigProblem(
          config,
          validate: (c) async =>
              coreController.validateConfigWithData(await encodeYamlTask(c)),
        ),
      );
      if (baked.config.isEmpty) {
        continue;
      }
      await _bakeNetworkRulesConfig(
        id,
        baked.config,
        await appPath.networkRulesCachePath(id),
      );
      if (baked.previous case final previous?) {
        await _bakeNetworkRulesConfig(
          id,
          previous,
          join(dir.path, '$id.previous.yaml'),
        );
        withPrevious.add(id);
      }
      final profile = _ref.read(profileProvider(id));
      entries[id] = (
        selectedMap: profile?.selectedMap ?? const {},
        name: profile?.label ?? '$id',
        accessControl: await _networkRuleAccessControl(id, profile),
      );
    }
    _pruneNetworkRulesCache(dir, profileIds, withPrevious);
    return entries;
  }

  // The apps a start of this profile without the app tunnels; null when the
  // set cannot be read, which leaves the service on the last one it had.
  Future<AccessControlProps?> _networkRuleAccessControl(
    int id,
    Profile? profile,
  ) async {
    final profileAcl = profile?.accessControlProps;
    final isGlobalMode =
        _ref.read(patchClashConfigProvider).mode == Mode.global;
    try {
      return resolveEffectiveAccessControl(
        isGlobalMode: isGlobalMode,
        guiAcl: _ref.read(vpnSettingProvider).accessControlProps,
        profileAcl: profileAcl,
        profileConfig: isGlobalMode || (profileAcl?.enable ?? false)
            ? null
            : await readProfileTunPackages(id),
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
    final releaseCache = await reserveProviderFiles(id, config);
    try {
      await _finishConfig(config, _ref.read(profileProvider(id)), cached: true);
      await File(path).safeWriteAsString(await encodeYamlTask(config));
    } finally {
      releaseCache();
    }
  }

  void _pruneNetworkRulesCache(
    Directory dir,
    Set<int> keep,
    Set<int> previous,
  ) {
    if (!dir.existsSync()) {
      return;
    }
    for (final entity in dir.listSync()) {
      if (entity is! File) {
        continue;
      }
      final name = entity.uri.pathSegments.last;
      final kept = switch (name.split('.')) {
        [final id, 'yaml'] => keep.contains(int.tryParse(id)),
        [final id, 'previous', 'yaml'] => previous.contains(int.tryParse(id)),
        _ => false,
      };
      if (!kept) {
        try {
          entity.deleteSync();
        } catch (_) {
          // Best-effort prune; a locked/again-missing file is harmless.
        }
      }
    }
  }
}
