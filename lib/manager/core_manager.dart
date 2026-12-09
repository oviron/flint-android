import 'dart:async';
import 'dart:collection';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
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
import 'package:flint/state.dart';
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
          appController.fullSetup();
        }
      },
    );
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) appController.updateConfigDebounce();
    });
    // DNS, rules for all profiles, scripts, site detection, hosts, ports and
    // the rest the core only takes with a full apply.
    // Settings changes are applied one at a time; one the core refuses is
    // taken back alone.
    _coldQueue = ColdApplyQueue(
      read: ref.read,
      apply: () => appController.applyProfile(
        force: true,
        silence: true,
        stopOnFailure: false,
      ),
      applyFinal: () => appController.applyProfile(force: true, silence: true),
      onRolledBack: () =>
          globalState.showNotifier(appLocalizations.setChangeRefused),
      needed: () => globalState.profileQueue.run(appController.needSetup),
    );
    ref.listenManual(coldConfigInputsProvider, (prev, next) {
      reapplyOnColdChange(prev, next, _coldQueue.changed);
      _coldQueue.seen();
    });
    ref.listenManual(
      appSettingProvider.select((state) => state.inAppLogsEnabled),
      (prev, next) {
        next ? coreController.startLog() : coreController.stopLog();
      },
      fireImmediately: true,
    );
    // Strict order: path first, then enable; else file sink opens without path.
    unawaited(_bootLogging());
    ref.listenManual(coreFailureProvider, (_, reason) {
      if (reason != null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        globalState.showNotifier(reason);
      }
    });
    ref.listenManual(coreStatusProvider, (prev, next) {
      if (next == CoreStatus.connected) {
        unawaited(_applyLogSettings());
        coreController.subscribeConnections();
      } else {
        coreController.unsubscribeConnections();
        _seenIds.clear();
      }
    }, fireImmediately: true);
  }

  // Re-applied on every fresh core, not just at boot: these live in the core
  // process and die with it.
  Future<void> _applyLogSettings() async {
    await _initLogFilePath();
    final s = ref.read(appSettingProvider);
    coreController.setLogcatLevel(s.logcatLevel);
    coreController.setFileLevel(s.fileLogLevel);
    coreController.setFileEnabled(s.fileLogEnabled);
  }

  Future<void> _bootLogging() async {
    await _applyLogSettings();
    if (!mounted) return;
    ref.listenManual(
      appSettingProvider.select((state) => state.logcatLevel),
      (prev, next) => coreController.setLogcatLevel(next),
    );
    ref.listenManual(
      appSettingProvider.select((state) => state.fileLogLevel),
      (prev, next) => coreController.setFileLevel(next),
    );
    ref.listenManual(
      appSettingProvider.select((state) => state.fileLogEnabled),
      (prev, next) => coreController.setFileEnabled(next),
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

  // One url-test group finished its part of a group test: show its numbers and
  // its new pick now rather than when the whole tree is done.
  @override
  void onGroupDelay(List<Delay> delays) {
    appController.setDelays(delays.map(displayDelay));
    unawaited(appController.updateGroups());
  }

  @override
  void dispose() {
    _listRetry.cancel();
    coreEventManager.removeListener(this);
    _coldQueue.dispose();
    unawaited(coreController.unsubscribeConnections());
    super.dispose();
  }

  Future<void> _initLogFilePath() async {
    if (app == null) return;
    try {
      final dir = await app!.getLogDirectory();
      if (dir == null || dir.isEmpty) return;
      coreController.setLogFilePath(join(dir, 'debug.log'));
    } catch (e) {
      commonPrint.log(
        'log file path init failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  // A list of the user's rules whose first download failed is asked for
  // again (rule_lists.dart).
  final _listRetry = RuleListRetry(
    (provider) =>
        coreController.updateExternalProvider(name: provider, type: 'Rule'),
  );

  @override
  void onLog(Log log) {
    ref.read(logsProvider.notifier).addLog(log);
    if (log.logLevel != LogLevel.error ||
        _isProbeNoise(log.payload) ||
        isRuleListRefreshFailure(log.payload)) {
      return;
    }
    final failure = ruleListFailure(log.payload);
    if (failure != null && !failure.missing) {
      _listRetry.failed(failure.provider);
    }
    globalState.showNotifier(switch (failure) {
      (:final list, missing: true, provider: _, error: _) =>
        appLocalizations.ruleListMissing(list),
      (:final list, :final error, missing: false, provider: _) =>
        appLocalizations.ruleListFailed(list, error),
      null => log.payload,
    });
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
    final wasRunning = ref.read(isStartProvider);
    ref
        .read(coreFailureProvider.notifier)
        .report(coreFailureText(message), restorable: wasRunning);
    globalState.tunnelLostToCrash = wasRunning;
    // At once, before the recovery start the service sends next: that start
    // must find the core gone and connect the restarted one, not ask the
    // dead one (and its binding must stay for the new process).
    coreController.markLost();
  }
}
