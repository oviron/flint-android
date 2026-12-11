import 'package:collection/collection.dart';
import 'package:flint/common/future.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/network_rules.g.dart';

/// Live stream of all rules sorted by priority. UI / engine listen here.
@riverpod
Stream<List<NetworkRule>> networkRulesStream(Ref ref) {
  return database.networkRulesDao.watchAll();
}

// Changes whenever a baked <id>.yaml or the mirror's per-profile entry would.
@riverpod
Future<int> networkRulesBakeInputs(Ref ref) async {
  final rules = ref.watch(networkRulesStreamProvider).value ?? const [];
  final parts = <Object?>[
    ref.watch(patchClashConfigProvider),
    ref.watch(appSettingProvider.select((state) => state.userAgent)),
    ref.watch(vpnSettingProvider.select((state) => state.systemProxy)),
    ref.watch(
      networkSettingProvider.select(
        (state) => (state.routeMode, state.appendSystemDns),
      ),
    ),
  ];
  final setupStates = <Future<SetupState>>[];
  for (final id in networkRuleProfileIds(rules)) {
    final profile = ref.watch(profileProvider(id));
    parts.addAll([
      id,
      profile?.label,
      const DeepCollectionEquality().hash(profile?.selectedMap),
    ]);
    setupStates.add(ref.watch(setupStateProvider(id).future));
  }
  parts.addAll(await Future.wait(setupStates));
  return Object.hashAll(parts);
}

Set<int> networkRuleProfileIds(List<NetworkRule> rules) => {
  for (final r in rules)
    if (r.enabled && r.action.profileId != null) r.action.profileId!,
};

/// Reads the rules ([rules]) and bakes the profiles they switch to ([bake])
/// in one turn of [lane], the profile lane: a restore or an edit that holds
/// it is seen whole, never its files with the rules from before it. Always
/// waits its turn: set off by a change an apply makes, it reads once that
/// settles.
Future<({List<NetworkRule> rules, Map<int, B> bundles})> bakeInTurn<B>(
  SerialQueue lane, {
  required Future<List<NetworkRule>> Function() rules,
  required Future<Map<int, B>> Function(Set<int> profileIds) bake,
}) => lane.run(() async {
  final read = await rules();
  return (rules: read, bundles: await bake(networkRuleProfileIds(read)));
}, reentrant: false);

/// Repository facade with CRUD + reorder. keepAlive because the engine
/// needs to keep watching even when no UI page is mounted.
@Riverpod(keepAlive: true)
class NetworkRulesRepo extends _$NetworkRulesRepo {
  @override
  List<NetworkRule> build() {
    return ref.watch(networkRulesStreamProvider).value ?? const [];
  }

  Future<int> add(NetworkRule rule) {
    return database.networkRulesDao.insertAtEnd(rule);
  }

  Future<int> update(NetworkRule rule) {
    return database.networkRulesDao.upsert(rule.toCompanion());
  }

  Future<int> delete(int id) {
    return database.networkRulesDao.deleteById(id);
  }

  Future<void> reorder(List<int> idsInNewOrder) {
    return database.networkRulesDao.reorder(idsInNewOrder);
  }
}
