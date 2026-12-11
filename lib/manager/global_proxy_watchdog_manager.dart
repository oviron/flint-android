import 'dart:async';

import 'package:flint/core/controller.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/own_route.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GlobalProxyWatchdogManager extends ConsumerStatefulWidget {
  final Widget child;

  const GlobalProxyWatchdogManager({super.key, required this.child});

  @override
  ConsumerState<GlobalProxyWatchdogManager> createState() =>
      _GlobalProxyWatchdogManagerState();
}

class _GlobalProxyWatchdogManagerState
    extends ConsumerState<GlobalProxyWatchdogManager>
    with WidgetsBindingObserver {
  // Read once: the core is the app's for as long as this lives.
  late final CoreController _core = ref.read(coreControllerProvider);

  static const _checkInterval = Duration(seconds: 30);
  static const _probeTimeout = Duration(seconds: 8);
  static const _switchCooldown = Duration(minutes: 2);
  static const _resetFailureThreshold = 2;
  static const _switchFailureThreshold = 3;
  static const _maxCandidatesPerCycle = 8;

  Timer? _timer;
  bool _checking = false;
  int _failureCount = 0;
  DateTime? _lastSwitchAttemptAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTicking();
  }

  void _startTicking() {
    _timer ??= Timer.periodic(_checkInterval, (_) => _check());
  }

  void _stopTicking() {
    _timer?.cancel();
    _timer = null;
  }

  // The probe is a real network request every 30s; with the app backgrounded
  // it would burn radio all day for a repair nobody is looking at. The tunnel
  // itself lives in the service process and does not need this loop.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startTicking();
    } else {
      _stopTicking();
    }
  }

  @visibleForTesting
  bool get isTicking => _timer?.isActive ?? false;

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTicking();
    super.dispose();
  }

  bool get _enabled => watchdogOn(
    init: ref.read(initProvider),
    running: ref.read(isStartProvider),
    tunnel: ref.read(ownRouteProvider).tunnel,
    coreConnected: ref.read(coreStatusProvider) == CoreStatus.connected,
    mode: ref.read(patchClashConfigProvider).mode,
    global: ref.read(groupsProvider).getGroup(GroupName.GLOBAL.name)?.type,
  );

  Future<void> _check() async {
    if (_checking) {
      return;
    }
    if (!_enabled) {
      _failureCount = 0;
      return;
    }
    _checking = true;
    try {
      final url = ref.read(appSettingProvider).testUrl;
      // The core's own test of what GLOBAL has selected: a request of the
      // app may go around the tunnel, by routes of the person's choosing.
      final group = ref.read(groupsProvider).getGroup(GroupName.GLOBAL.name);
      final selected = group?.getCurrentSelectedName(
        ref.read(selectedMapProvider)[GroupName.GLOBAL.name] ?? '',
      );
      if (group == null || selected == null || selected.isEmpty) return;
      final ok = await answers(
        () => _core.getDelay(group.testUrl.takeFirstValid([url]), selected),
        timeout: _probeTimeout,
      );
      // The VPN stopped or GLOBAL was left meanwhile: the probe says nothing.
      if (!_enabled) {
        _failureCount = 0;
        return;
      }
      if (ok) {
        if (_failureCount > 0) {
          _log('global watchdog recovered after $_failureCount failed checks');
        }
        _failureCount = 0;
        return;
      }
      _failureCount++;
      _log('global watchdog probe failed ($_failureCount)');
      if (_failureCount == _resetFailureThreshold) {
        await _resetProxyPath();
        return;
      }
      if (_failureCount >= _switchFailureThreshold) {
        await _trySwitchGlobalProxy(url);
      }
    } catch (e) {
      _log('global watchdog error: ${errorText(e)}');
    } finally {
      _checking = false;
    }
  }

  Future<void> _resetProxyPath() async {
    _log('global watchdog resetting stale proxy connections');
    _core.resetConnections();
    _core.closeAllConnections();
  }

  Future<void> _trySwitchGlobalProxy(String defaultTestUrl) async {
    if (_lastSwitchAttemptAt != null &&
        DateTime.now().difference(_lastSwitchAttemptAt!) < _switchCooldown) {
      return;
    }
    _lastSwitchAttemptAt = DateTime.now();
    final groups = ref.read(groupsProvider);
    final globalGroup = groups.getGroup(GroupName.GLOBAL.name);
    if (globalGroup == null || globalGroup.all.isEmpty) {
      _log('global watchdog found no GLOBAL group candidates');
      return;
    }
    final selectedMap = ref.read(selectedMapProvider);
    final currentProxyName = globalGroup.getCurrentSelectedName(
      selectedMap[GroupName.GLOBAL.name] ?? '',
    );
    final testUrl = globalGroup.testUrl.takeFirstValid([defaultTestUrl]);
    final candidates = globalGroup.all
        .where((proxy) => proxy.name != currentProxyName)
        .where((proxy) => proxy.name != UsedProxy.DIRECT.value)
        .where((proxy) => proxy.name != UsedProxy.REJECT.value)
        .take(_maxCandidatesPerCycle);

    for (final proxy in candidates) {
      final delay = await _testCandidate(
        testUrl: testUrl,
        proxyName: proxy.name,
      );
      if (delay == null || delay.value == null || delay.value! <= 0) {
        continue;
      }
      _log(
        'global watchdog switching GLOBAL from '
        '$currentProxyName to ${proxy.name} (${delay.value}ms)',
      );
      ref
          .read(proxiesControllerProvider)
          .updateCurrentSelectedMap(GroupName.GLOBAL.name, proxy.name);
      await ref
          .read(proxiesControllerProvider)
          .changeProxy(groupName: GroupName.GLOBAL.name, proxyName: proxy.name);
      ref.read(proxiesControllerProvider).updateGroupsDebounce();
      _failureCount = 0;
      return;
    }
    _log('global watchdog found no healthy GLOBAL candidate');
    await _resetProxyPath();
  }

  Future<Delay?> _testCandidate({
    required String testUrl,
    required String proxyName,
  }) async {
    try {
      final pending = Delay(url: testUrl, name: proxyName, value: 0);
      ref.read(proxiesControllerProvider).setDelay(pending);
      final delay = await _core
          .getDelay(testUrl, proxyName)
          .timeout(_probeTimeout);
      ref.read(proxiesControllerProvider).setDelay(delay);
      return delay;
    } catch (e) {
      _log('global watchdog candidate $proxyName failed: ${errorText(e)}');
      return null;
    }
  }

  void _log(String message) {
    commonPrint.log(message);
    ref.read(logsProvider.notifier).addLog(Log.app(message));
  }
}

/// Whether the core's delay [test] of a proxy says it answers: a delay, not
/// a failure, a timeout or no reply.
Future<bool> answers(
  Future<Delay> Function() test, {
  required Duration timeout,
}) async {
  try {
    final delay = await test().timeout(timeout);
    return (delay.value ?? 0) > 0;
  } on Object {
    return false;
  }
}

/// Whether the GLOBAL watchdog looks after the selected proxy: with the VPN's
/// tunnel up, the core connected, in GLOBAL mode with a GLOBAL to pick in
/// ([global], its type). Without the tunnel («Только порт») the port's
/// clients are the person's own business.
bool watchdogOn({
  required bool init,
  required bool running,
  required bool tunnel,
  required bool coreConnected,
  required Mode mode,
  required GroupType? global,
}) =>
    init &&
    running &&
    tunnel &&
    coreConnected &&
    mode == Mode.global &&
    global == GroupType.Selector;
