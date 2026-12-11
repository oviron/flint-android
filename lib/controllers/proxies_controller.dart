import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/common/read_epoch.dart';
import 'package:flint/core/core.dart';
import 'package:flint/core/interface.dart' show CoreNoAnswer;
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final proxiesControllerProvider = Provider<ProxiesController>(
  ProxiesController.new,
);

/// The groups and nodes of the running config: reads them from the core,
/// switches nodes, measures delays and updates providers.
class ProxiesController {
  final Ref _ref;

  ProxiesController(this._ref) {
    _ref.onDispose(() {
      _readGroups.cancel();
      _changeProxy.cancel();
    });
  }

  final _readGroups = Debouncer('reading the groups');
  final _changeProxy = Debouncer('switching the node');

  CoreController get _core => _ref.read(coreControllerProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  // A group poll that began on an older config must not answer for a newer
  // one: an apply replaces the epoch before and after it builds.
  final _epoch = ReadEpoch();

  /// Turns away the answers of group reads begun before now.
  void newConfig() => _epoch.replace();

  String _realTestUrl(String? url) => _ref.read(realTestUrlProvider(url));

  void updateGroupsDebounce([Duration? duration]) {
    _readGroups(updateGroups, delay: duration);
  }

  void changeProxyDebounce(String groupName, String proxyName) {
    _changeProxy(() async {
      await changeProxy(groupName: groupName, proxyName: proxyName);
      await updateGroups();
    });
  }

  /// Reads the groups from the core and shows them; returns what it read,
  /// null when the core did not answer. A read that began before an apply
  /// replaced the config is not shown.
  Future<List<Group>?> updateGroups() async {
    final read = _epoch.begin();
    try {
      final sortType = _ref.read(
        proxiesStyleSettingProvider.select((state) => state.sortType),
      );
      final delayMap = _ref.read(delayDataSourceProvider);
      final testUrl = _ref.read(
        appSettingProvider.select((state) => state.testUrl),
      );
      final selectedMap = _ref.read(
        currentProfileProvider.select((state) => state?.selectedMap ?? {}),
      );
      // An empty list is an answer: a profile without groups has none.
      final groups = await _core.getProxiesGroups(
        selectedMap: selectedMap,
        sortType: sortType,
        delayMap: delayMap,
        defaultTestUrl: testUrl,
      );
      if (!_epoch.isCurrent(read)) return groups;
      _confirmRead();
      // Polled every few seconds: an unchanged list must not rebuild the tiles.
      if (listEquality.equals(groups, _ref.read(groupsProvider))) return groups;
      _ref.read(groupsProvider.notifier).value = groups;
      // Persist a cold-start snapshot for the active profile so the next launch
      // hydrates the Proxies screen before the core loads (see state.dart).
      final profileId = _ref.read(currentProfileProvider)?.id;
      if (profileId != null && groups.isNotEmpty) {
        unawaited(preferences.saveGroupsSnapshot(profileId, groups));
      }
      return groups;
    } on CoreNoAnswer {
      // Keep what is shown: no answer is not an empty list.
      return null;
    } catch (e) {
      // A profile without groups lands here on every poll: report the change once.
      if (!_epoch.isCurrent(read)) return const [];
      _confirmRead();
      if (_ref.read(groupsProvider).isNotEmpty) {
        commonPrint.log('updateGroups error: ${errorText(e)}');
        _ref.read(groupsProvider.notifier).value = [];
      }
      return const [];
    }
  }

  // The core answered for the current profile.
  void _confirmRead() => _ref.read(groupsReadForProvider.notifier).value = _ref
      .read(currentProfileProvider)
      ?.id;

  void updateCurrentGroupName(String groupName) {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || profile.currentGroupName == groupName) {
      return;
    }
    _ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(currentGroupName: groupName));
  }

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      final selectedMap = Map<String, String>.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      _ref
          .read(profilesProvider.notifier)
          .put(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  void setDelay(Delay delay) {
    _ref.read(delayDataSourceProvider.notifier).setDelay(delay);
  }

  void setDelays(Iterable<Delay> delays) {
    _ref.read(delayDataSourceProvider.notifier).setDelays(delays);
  }

  void clearDelay() {
    _ref.read(delayDataSourceProvider.notifier).value = {};
  }

  Future<void> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    final error = await _core.changeProxy(
      ChangeProxyParams(groupName: groupName, proxyName: proxyName),
    );
    // The core refused the switch, so the old node still carries the traffic:
    // tearing its connections down would drop live sessions for nothing. The
    // app already stored the pick, so say why the node on screen is not live.
    if (error.isNotEmpty) {
      _ui.showNotifier(error);
      return;
    }
    if (_ref.read(appSettingProvider).closeConnections) {
      _core.closeAllConnections();
    } else {
      _core.resetConnections();
    }
    _ref.read(checkIpNumProvider.notifier).add();
  }

  // Computed-selected group: tapping the active node clears the pin (toggle
  // off). Returns false (with a notice) for a group whose selection is fixed.
  bool selectGroupMember({
    required String groupName,
    required String proxyName,
    required GroupType groupType,
  }) {
    final isComputedSelected = groupType.isComputedSelected;
    if (!isComputedSelected && groupType != GroupType.Selector) {
      _ui.showNotifier(appLocalizations.notSelectedTip);
      return false;
    }
    final current = _ref.read(getProxyNameProvider(groupName));
    final next = isComputedSelected
        ? (current == proxyName ? '' : proxyName)
        : proxyName;
    updateCurrentSelectedMap(groupName, next);
    changeProxyDebounce(groupName, next);
    return true;
  }

  void setProvider(ExternalProvider? provider) {
    _ref.read(providersProvider.notifier).setProvider(provider);
  }

  Future<void> updateProviders() async {
    // The list is published with the profile it came from; an apply landing
    // while it is read leaves that unknown, which refuses an import.
    final before = await loadAppliedProfileId();
    final providers = await _core.getExternalProviders();
    final after = await loadAppliedProfileId();
    _ref.read(providersProvider.notifier).value = providers;
    _ref.read(providersProfileIdProvider.notifier).value = before == after
        ? after
        : null;
  }

  Future<String> updateProvider(
    ExternalProvider provider, {
    bool showLoading = false,
  }) async {
    try {
      if (showLoading) {
        _ref.read(isUpdatingProvider(provider.updatingKey).notifier).value =
            true;
      }
      final message = await _core.updateExternalProvider(
        name: provider.name,
        type: provider.type,
      );
      if (message.isNotEmpty) return message;
      setProvider(
        await _core.getExternalProvider(provider.name, provider.type),
      );
      return '';
    } finally {
      _ref.read(isUpdatingProvider(provider.updatingKey).notifier).value =
          false;
    }
  }

  /// Measures one node, or the node a group leads to, under the url of the
  /// group that picked it.
  Future<void> testProxyDelay(String proxyName, [String? testUrl]) async {
    final state = computeRealSelectedProxyState(
      proxyName,
      groups: _ref.read(groupsProvider),
      selectedMap: _ref.read(selectedMapProvider),
    );
    if (state.proxyName.isEmpty) return;
    final url = getDelayTestUrl(
      proxyName: state.proxyName,
      testUrl: state.testUrl.takeFirstValid([_realTestUrl(testUrl)]),
    );
    setDelay(Delay(url: url, name: state.proxyName, value: 0));
    await _ref
        .read(delayTestsProvider.notifier)
        .during(
          () async => setDelay(await _core.getDelay(url, state.proxyName)),
        );
  }

  /// Tests [testedGroups] the way the core picks: one round for the whole
  /// tree, after which an unpinned url-test group already sits on its fastest
  /// member. A node the core leaves unanswered settles as a timeout.
  Future<void> testGroupsDelay(List<Group> testedGroups) async {
    if (testedGroups.isEmpty) return;
    final allGroups = _ref.read(groupsProvider);
    final selectedMap = _ref.read(selectedMapProvider);
    final pending = <Delay>{};
    for (final group in testedGroups) {
      for (final proxy in group.all) {
        final state = computeRealSelectedProxyState(
          proxy.name,
          groups: allGroups,
          selectedMap: selectedMap,
        );
        if (state.proxyName.isEmpty) continue;
        final url = state.testUrl.takeFirstValid([_realTestUrl(group.testUrl)]);
        pending.add(
          Delay(
            name: state.proxyName,
            url: getDelayTestUrl(proxyName: state.proxyName, testUrl: url),
            value: 0,
          ),
        );
      }
    }
    setDelays(pending);
    await _ref.read(delayTestsProvider.notifier).during(() async {
      final results = await _core
          .testGroups(
            testedGroups.map((group) => group.name).toList(),
            _realTestUrl(null),
          )
          .catchError((e) {
            commonPrint.log(
              'testGroups failed: ${errorText(e)}',
              logLevel: LogLevel.warning,
            );
            return const <Delay>[];
          });
      setDelays(settleDelays(pending: pending, results: results));
      await updateGroups();
    });
  }

  void changeMode(Mode mode) {
    _ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
    if (mode == Mode.global) {
      updateCurrentGroupName(GroupName.GLOBAL.name);
    }
    _ref.read(checkIpNumProvider.notifier).add();
  }
}
