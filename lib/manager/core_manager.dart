import 'dart:async';
import 'dart:collection';

import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/controllers/config_updater.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/profile_routing/rule_lists.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/state.dart';
import 'package:flint/providers/tunnel_run.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;

class CoreManager extends ConsumerStatefulWidget {
  final Widget child;

  const CoreManager({super.key, required this.child});

  @override
  ConsumerState<CoreManager> createState() => _CoreContainerState();
}

class _CoreContainerState extends ConsumerState<CoreManager>
    with CoreEventListener {
  // Read once: the core is the app's for as long as this lives.
  late final CoreController _core = ref.read(coreControllerProvider);

  static const _seenIdsCapacity = 10000;
  final LinkedHashSet<String> _seenIds = LinkedHashSet<String>();
  late final ColdApplyQueue _coldQueue;

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void initState() {
    super.initState();
    coreEventManager.addListener(this);
    ref.listenManual(
      currentSetupStateProvider.select((state) => state?.profileId),
      (prev, next) {
        // A network-rule switch applies itself, fallback included.
        if (needsFullSetup(prev, next, ref.read(selfAppliedSwitchProvider))) {
          ref.read(profileApplierProvider).fullSetup();
        }
      },
    );
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) ref.read(configUpdaterProvider).updateConfigDebounce();
    });
    // DNS, rules for all profiles, scripts, site detection, hosts, ports and
    // the rest the core only takes with a full apply.
    // Settings changes are applied one at a time; one the core refuses is
    // taken back alone.
    _coldQueue = ColdApplyQueue(
      read: ref.read,
      apply: () => ref
          .read(profileApplierProvider)
          .applyProfileVerdict(
            force: true,
            silence: true,
            stopOnFailure: false,
          ),
      applyFinal: () => ref
          .read(profileApplierProvider)
          .applyProfileVerdict(force: true, silence: true),
      onRolledBack: () =>
          uiHost.showNotifier(appLocalizations.setChangeRefused),
      needed: () => ref
          .read(profileQueueProvider)
          .run(ref.read(profileApplierProvider).needSetup),
    );
    ref.listenManual(coldConfigInputsProvider, (prev, next) {
      reapplyOnColdChange(prev, next, _coldQueue.changed);
      _coldQueue.seen();
    });
    ref.listenManual(
      appSettingProvider.select((state) => state.inAppLogsEnabled),
      (prev, next) {
        next ? _core.startLog() : _core.stopLog();
      },
      fireImmediately: true,
    );
    // Strict order: path first, then enable; else file sink opens without path.
    unawaited(_bootLogging());
    ref.listenManual(coreFailureProvider, (_, reason) {
      if (reason != null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        uiHost.showNotifier(reason);
      }
    });
    ref.listenManual(isStartProvider, (prev, next) {
      if (next != prev) _listCheckDue = next;
    });
    ref.listenManual(networkDetectionProvider, (_, next) {
      if (_listCheckDue && exitAnswered(next)) {
        _listCheckDue = false;
        unawaited(_checkListsAfterConnect());
      }
    });
    ref.listenManual(coreStatusProvider, (prev, next) {
      if (next == CoreStatus.connected) {
        unawaited(_applyLogSettings());
        _core.subscribeConnections();
      } else {
        _core.unsubscribeConnections();
        _seenIds.clear();
      }
    }, fireImmediately: true);
  }

  // Re-applied on every fresh core, not just at boot: these live in the core
  // process and die with it.
  Future<void> _applyLogSettings() async {
    await _initLogFilePath();
    final s = ref.read(appSettingProvider);
    final core = ref.read(patchClashConfigProvider).logLevel;
    _core.setLogcatLevel(s.logcatLevel.cappedBy(core));
    _core.setFileLevel(s.fileLogLevel.cappedBy(core));
    _core.setFileEnabled(s.fileLogEnabled);
  }

  Future<void> _bootLogging() async {
    await _applyLogSettings();
    if (!mounted) return;
    // The sinks get no more than «Сколько писать» allows: the core hands
    // them every event, whatever its own level.
    ref.listenManual(
      _logcatLevelProvider,
      (prev, next) => _core.setLogcatLevel(next),
    );
    ref.listenManual(
      _fileLogLevelProvider,
      (prev, next) => _core.setFileLevel(next),
    );
    ref.listenManual(
      appSettingProvider.select((state) => state.fileLogEnabled),
      (prev, next) => _core.setFileEnabled(next),
    );
  }

  @override
  void onConnections(List<TrackerInfo> trackers) {
    final requests = ref.read(requestsProvider.notifier);
    for (final t in trackers) {
      if (_seenIds.add(t.id)) {
        requests.addRequest(t);
        if (_seenIds.length > _seenIdsCapacity) {
          _seenIds.remove(_seenIds.first);
        }
      }
    }
  }

  // Part of a group test finished: show its numbers now rather than when the
  // whole tree is done. The core may report one node at a time, so the groups
  // (new picks, delay order) are read once the reports pause, not per report.
  @override
  void onGroupDelay(List<Delay> delays) {
    ref.read(proxiesControllerProvider).setDelays(delays.map(displayDelay));
    ref.read(proxiesControllerProvider).updateGroupsDebounce();
  }

  @override
  void dispose() {
    coreEventManager.removeListener(this);
    _coldQueue.dispose();
    unawaited(_core.unsubscribeConnections());
    super.dispose();
  }

  Future<void> _initLogFilePath() async {
    if (app == null) return;
    try {
      final dir = await app!.getLogDirectory();
      if (dir == null || dir.isEmpty) return;
      _core.setLogFilePath(join(dir, 'debug.log'));
    } catch (e) {
      commonPrint.log(
        'log file path init failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  @override
  void onLog(Log log) {
    ref.read(logsProvider.notifier).addLog(log);
    if (log.logLevel == LogLevel.error &&
        !_isProbeNoise(log.payload) &&
        !isRuleListFailure(log.payload)) {
      uiHost.showNotifier(log.payload);
    }
  }

  // The lists of the user's geo rules that did not load, asked for once
  // more after each connect, once the IP check got an answer through it:
  // the exit is up then. What still fails is said once.
  bool _listCheckDue = false;

  Future<void> _checkListsAfterConnect() async {
    if (!ref.read(patchClashConfigProvider).onDemandLists) return;
    try {
      final providers = await _core.getExternalProviders();
      final empty = await retryEmptyLists([
        for (final p in providers)
          if (p.type == 'Rule')
            (name: p.name, vehicleType: p.vehicleType, count: p.count),
      ], (name) => _core.updateExternalProvider(name: name, type: 'Rule'));
      if (empty.isEmpty || !mounted) return;
      uiHost.showNotifier(
        [
          for (final (:name, :error) in empty)
            isMissingList(error)
                ? appLocalizations.ruleListMissing(name)
                : appLocalizations.ruleListFailed(name, error),
        ].join('\n'),
      );
    } catch (e) {
      commonPrint.log('rule lists check: ${errorText(e)}');
    }
  }

  // URLTest/Fallback probes storm during handovers; suppress snackbar but
  // keep them in the Logs view.
  bool _isProbeNoise(String payload) {
    return payload.contains('generate_204') ||
        payload.contains('failed to get the second response');
  }

  @override
  void onCrash(String message) {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    final wasRunning = ref.read(tunnelRunProvider.notifier).coreDied();
    ref
        .read(coreFailureProvider.notifier)
        .report(coreFailureText(message), restorable: wasRunning);
    // At once, before the recovery start the service sends next: that start
    // must find the core gone and connect the restarted one, not ask the
    // dead one (and its binding must stay for the new process).
    _core.markLost();
  }
}

final _logcatLevelProvider = Provider.autoDispose<LogLevel>(
  (ref) => ref
      .watch(appSettingProvider.select((s) => s.logcatLevel))
      .cappedBy(ref.watch(patchClashConfigProvider.select((c) => c.logLevel))),
);

final _fileLogLevelProvider = Provider.autoDispose<LogLevel>(
  (ref) => ref
      .watch(appSettingProvider.select((s) => s.fileLogLevel))
      .cappedBy(ref.watch(patchClashConfigProvider.select((c) => c.logLevel))),
);
