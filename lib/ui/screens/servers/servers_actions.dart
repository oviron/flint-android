import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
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

  /// Loads [provider] from [bytes]; returns the refusal, or ''.
  Future<String> sideLoadProvider(ExternalProvider provider, Uint8List bytes);
}

final serversActionsProvider = Provider<ServersActions>(
  (ref) => _AppServersActions(ref),
);

class _AppServersActions extends ServersActions {
  final Ref _ref;

  const _AppServersActions(this._ref);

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

  @override
  Future<String> updateProvider(ExternalProvider provider) async {
    final String message;
    try {
      message = await appController.updateProvider(provider, showLoading: true);
    } catch (e) {
      return '$e';
    }
    appController.updateGroupsDebounce();
    return message;
  }

  @override
  Future<List<UpdatingMessage>> updateAllProviders(
    List<ExternalProvider> providers,
  ) async {
    final messages = await updateEveryProvider(
      providers,
      (provider) => appController.updateProvider(provider, showLoading: true),
    );
    appController.updateGroupsDebounce();
    return messages;
  }

  @override
  Future<Uint8List?> pickFile() async => (await picker.pickerFile())?.bytes;

  @override
  Future<String> sideLoadProvider(
    ExternalProvider provider,
    Uint8List bytes,
  ) async {
    final path = provider.path;
    if (path == null) return '';
    final String message;
    try {
      message = await sideLoadProviderFile(
        path: path,
        bytes: bytes,
        load: (data) => coreController.sideLoadExternalProvider(
          providerName: provider.name,
          data: data,
        ),
        write: (path, bytes) => File(path).safeWriteAsBytes(bytes),
      );
      if (message.isEmpty) {
        appController.setProvider(
          await coreController.getExternalProvider(
            provider.name,
            provider.type,
          ),
        );
      }
    } catch (e) {
      return '$e';
    }
    appController.updateGroupsDebounce();
    return message;
  }
}
