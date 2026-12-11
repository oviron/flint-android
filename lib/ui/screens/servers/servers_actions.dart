import 'dart:io';
import 'dart:typed_data';

import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaml/yaml.dart';

import 'servers_logic.dart';

/// What the Servers screens do to the app. Tests swap it for a fake.
abstract class ServersActions {
  const ServersActions();

  /// Chooses [proxyName] in a manual group, or pins or unpins it in an auto
  /// one. False when the group's choice is fixed.
  bool select(Group group, String proxyName);

  Future<void> testNode(String proxyName, String? testUrl);

  Future<void> testGroups(List<Group> groups);

  void changeMode(Mode mode);

  void changeSort(ProxiesSortType type);

  /// Keeps the open group with the profile; '' when all are collapsed.
  void rememberOpenGroup(String name);

  /// Updates one provider; returns the refusal, or ''.
  Future<String> updateProvider(ExternalProvider provider);

  /// Updates all providers; returns the refusals.
  Future<List<UpdatingMessage>> updateAllProviders(
    List<ExternalProvider> providers,
  );

  /// Asks for a file and loads it into [provider] of [profileId], the
  /// profile its card came from; null when the pick is cancelled, otherwise
  /// the refusal or ''.
  Future<String?> importProviderFile(
    ExternalProvider provider, {
    required int? profileId,
  });
}

/// The config the core runs, parsed; null (and logged) when it cannot be
/// read or is not valid YAML.
Future<Object?> _readRunningConfig() async {
  try {
    return loadYaml(await File(await appPath.configFilePath).readAsString());
  } on FileSystemException catch (e) {
    commonPrint.log(
      'running config unreadable: $e',
      logLevel: LogLevel.warning,
    );
  } on YamlException catch (e) {
    commonPrint.log('running config invalid: $e', logLevel: LogLevel.warning);
  }
  return null;
}

/// How the core reads each rule provider, from the config it runs; read
/// again whenever the provider list is.
final runningRuleSetsProvider = FutureProvider<Map<String, RuleSetSpec>>((
  ref,
) async {
  final providers = ref.watch(providersProvider);
  final config = await _readRunningConfig();
  if (config == null) return const {};
  return {
    for (final p in providers)
      if (p.type == 'Rule') p.name: ?ruleSetSpec(config, p.name),
  };
});

final serversActionsProvider = Provider<ServersActions>(
  (ref) => _AppServersActions(ref),
);

class _AppServersActions extends ServersActions {
  final Ref _ref;

  _AppServersActions(this._ref);

  @override
  bool select(Group group, String proxyName) => _ref
      .read(proxiesControllerProvider)
      .selectGroupMember(
        groupName: group.name,
        proxyName: proxyName,
        groupType: group.type,
      );

  @override
  Future<void> testNode(String proxyName, String? testUrl) =>
      _ref.read(proxiesControllerProvider).testProxyDelay(proxyName, testUrl);

  @override
  Future<void> testGroups(List<Group> groups) =>
      _ref.read(proxiesControllerProvider).testGroupsDelay(groups);

  @override
  void changeMode(Mode mode) =>
      _ref.read(proxiesControllerProvider).changeMode(mode);

  @override
  void changeSort(ProxiesSortType type) => _ref
      .read(proxiesStyleSettingProvider.notifier)
      .update((state) => state.copyWith(sortType: type));

  @override
  void rememberOpenGroup(String name) =>
      _ref.read(proxiesControllerProvider).updateCurrentGroupName(name);

  final _locks = ProviderLocks();

  Future<String> _locked(
    ExternalProvider provider,
    Future<String> Function() task,
  ) {
    final key = provider.updatingKey;
    // Held so the flag outlives the page that shows it.
    ProviderSubscription<bool>? hold;
    return _locks.run(
      key,
      task,
      busy: appLocalizations.srvProviderBusy,
      onBusy: (busy) {
        if (busy) hold = _ref.listen(isUpdatingProvider(key), (_, _) {});
        _ref.read(isUpdatingProvider(key).notifier).value = busy;
        if (!busy) hold?.close();
      },
    );
  }

  Future<DateTime?> _loadedAt(ExternalProvider provider) async =>
      (await _ref
              .read(coreControllerProvider)
              .getExternalProvider(provider.name, provider.type))
          ?.updateAt;

  // Every update goes through the lock and the confirmation rule.
  Future<String> _update(ExternalProvider provider) => _locked(
    provider,
    () => confirmedProviderAction(
      loadedAt: () => _loadedAt(provider),
      act: () => _ref.read(proxiesControllerProvider).updateProvider(provider),
      noAnswer: appLocalizations.srvProviderUpdateNoAnswer,
    ),
  );

  @override
  Future<String> updateProvider(ExternalProvider provider) async {
    final message = await _update(provider);
    _ref.read(proxiesControllerProvider).updateGroupsDebounce();
    return message;
  }

  @override
  Future<List<UpdatingMessage>> updateAllProviders(
    List<ExternalProvider> providers,
  ) async {
    final messages = await updateAll(providers, _locks, _update);
    _ref.read(proxiesControllerProvider).updateGroupsDebounce();
    return messages;
  }

  @override
  Future<String?> importProviderFile(
    ExternalProvider provider, {
    required int? profileId,
  }) async {
    final rules = provider.type == 'Rule';
    final message = await importPinned(
      pinned: profileId,
      pick: () async => (await picker.pickFile())?.bytes,
      // Profile applies run in this queue, so none lands between the check
      // and the load; the lock keeps the provider's other buttons out.
      serialize: (task) =>
          _locked(provider, () => _ref.read(profileQueueProvider).run(task)),
      stillTarget: (pinned) async {
        if (await loadAppliedProfileId() != pinned) return false;
        // A rule set is reloaded by applying the selected profile again.
        if (rules && _ref.read(currentProfileIdProvider) != pinned) {
          return false;
        }
        final held = await _ref
            .read(coreControllerProvider)
            .getExternalProvider(provider.name, provider.type);
        return held != null && held.path == provider.path;
      },
      load: (bytes, pinned) => rules
          ? _importRules(provider, bytes, pinned: pinned)
          : confirmedProviderAction(
              loadedAt: () => _loadedAt(provider),
              act: () => sideLoadProviderData(
                bytes: bytes,
                load: (data) => _ref
                    .read(coreControllerProvider)
                    .sideLoadExternalProvider(
                      providerName: provider.name,
                      data: data,
                    ),
              ),
              noAnswer: appLocalizations.srvProviderNoAnswer,
            ),
      changed: appLocalizations.srvProviderProfileChanged,
    );
    if (message == null) return null;
    if (message.isEmpty) {
      _ref
          .read(proxiesControllerProvider)
          .setProvider(
            await _ref
                .read(coreControllerProvider)
                .getExternalProvider(provider.name, provider.type),
          );
    }
    _ref.read(proxiesControllerProvider).updateGroupsDebounce();
    return message;
  }

  Future<String> _importRules(
    ExternalProvider provider,
    Uint8List bytes, {
    required int pinned,
  }) async {
    final file = File(provider.path!);
    final l10n = appLocalizations;
    final config = await _readRunningConfig();
    return importRuleFile(
      bytes: bytes,
      spec: ruleSetSpec(config, provider.name),
      fileVehicle: provider.vehicleType == 'File',
      readCurrent: () async =>
          await file.exists() ? await file.readAsBytes() : null,
      write: (bytes) => _writeAtomic(file, bytes),
      removeFile: file.safeDelete,
      reapply: () => _ref
          .read(profileApplierProvider)
          .applyProfile(force: true, silence: true),
      held: () async {
        if (await loadAppliedProfileId() != pinned) return null;
        final held = await _ref
            .read(coreControllerProvider)
            .getExternalProvider(provider.name, provider.type);
        return held == null
            ? null
            : (count: held.count, updatedAt: held.updateAt);
      },
      unconfirmed: l10n.srvRuleFileUnconfirmed,
      unverifiable: l10n.srvRuleFileUnverifiable,
      notList: l10n.srvRuleFileNotList,
      empty: l10n.srvRuleFileEmpty,
      partial: l10n.srvRuleFilePartial,
      refused: l10n.srvRuleFileRefused,
    );
  }

  // A reader never sees half a file: write beside it, then rename over it.
  static Future<void> _writeAtomic(File file, Uint8List bytes) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.import.tmp');
    try {
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(file.path);
    } catch (_) {
      await tmp.safeDelete();
      rethrow;
    }
  }
}
