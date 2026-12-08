import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// Asks for a file; null when the user cancels.
  Future<Uint8List?> pickFile();

  /// Loads [provider] from [bytes] if [profileId], the profile in use when
  /// the file was asked for, is still in use; returns the refusal, or ''.
  Future<String> sideLoadProvider(
    ExternalProvider provider,
    Uint8List bytes, {
    required int? profileId,
  });
}

final serversActionsProvider = Provider<ServersActions>(
  (ref) => _AppServersActions(ref),
);

class _AppServersActions extends ServersActions {
  final Ref _ref;

  _AppServersActions(this._ref);

  @override
  bool select(Group group, String proxyName) => appController.selectGroupMember(
    groupName: group.name,
    proxyName: proxyName,
    groupType: group.type,
  );

  @override
  Future<void> testNode(String proxyName, String? testUrl) =>
      appController.testProxyDelay(proxyName, testUrl);

  @override
  Future<void> testGroups(List<Group> groups) =>
      appController.testGroupsDelay(groups);

  @override
  void changeMode(Mode mode) => appController.changeMode(mode);

  @override
  void changeSort(ProxiesSortType type) => _ref
      .read(proxiesStyleSettingProvider.notifier)
      .update((state) => state.copyWith(sortType: type));

  @override
  void rememberOpenGroup(String name) =>
      appController.updateCurrentGroupName(name);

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

  @override
  Future<String> updateProvider(ExternalProvider provider) async {
    final message = await _locked(
      provider,
      () => appController.updateProvider(provider),
    );
    appController.updateGroupsDebounce();
    return message;
  }

  @override
  Future<List<UpdatingMessage>> updateAllProviders(
    List<ExternalProvider> providers,
  ) async {
    // A provider already busy is left to the operation that holds it.
    final messages = await updateEveryProvider(
      providers.where((p) => !_locks.isBusy(p.updatingKey)),
      (provider) =>
          _locked(provider, () => appController.updateProvider(provider)),
    );
    appController.updateGroupsDebounce();
    return messages;
  }

  @override
  Future<Uint8List?> pickFile() async => (await picker.pickerFile())?.bytes;

  @override
  Future<String> sideLoadProvider(
    ExternalProvider provider,
    Uint8List bytes, {
    required int? profileId,
  }) async {
    final message = await _locked(provider, () async {
      final refused = await sideLoadPinned(
        bytes: bytes,
        stillTarget: () => isSideLoadTarget(
          profileId: profileId,
          provider: provider,
          currentProfileId: _ref.read(currentProfileIdProvider),
          providers: _ref.read(providersProvider),
        ),
        // Profile applies run in this queue, so the core cannot be switching
        // configs between the check and the load.
        serialize: globalState.setupQueue.run,
        load: (data) => coreController.sideLoadExternalProvider(
          providerName: provider.name,
          data: data,
        ),
        changed: appLocalizations.srvProviderProfileChanged,
      );
      if (refused.isEmpty) {
        appController.setProvider(
          await coreController.getExternalProvider(
            provider.name,
            provider.type,
          ),
        );
      }
      return refused;
    });
    appController.updateGroupsDebounce();
    return message;
  }
}
