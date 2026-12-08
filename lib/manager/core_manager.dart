import 'dart:async';
import 'dart:collection';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/state.dart';
import 'package:flint/state.dart';
import 'package:flutter/material.dart';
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
  ColdSettings? _goodColdSettings;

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
        if (prev != next) appController.fullSetup();
      },
    );
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) appController.updateConfigDebounce();
    });
    // DNS, rules for all profiles, scripts, site detection, hosts, ports and
    // the rest the core only takes with a full apply.
    // A change the core refuses is put back to the last one it took.
    _goodColdSettings = ColdSettings.read(ref.read);
    ref.listenManual(
      coldConfigInputsProvider,
      (prev, next) => reapplyOnColdChange(
        prev,
        next,
        () => appController.applyProfileDebounce(
          force: true,
          silence: true,
          guard: coldApplyGuard(
            read: ref.read,
            good: () => _goodColdSettings,
            setGood: (s) => _goodColdSettings = s,
            onRolledBack: () =>
                globalState.showNotifier(appLocalizations.setChangeRefused),
          ),
        ),
      ),
    );
    ref.listenManual(
      appSettingProvider.select((state) => state.inAppLogsEnabled),
      (prev, next) {
        next ? coreController.startLog() : coreController.stopLog();
      },
      fireImmediately: true,
    );
    // Strict order: path first, then enable; else file sink opens without path.
    unawaited(_bootLogging());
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
    coreEventManager.removeListener(this);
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
        'log file path init failed: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  @override
  void onLog(Log log) {
    ref.read(logsProvider.notifier).addLog(log);
    if (log.logLevel == LogLevel.error && !_isProbeNoise(log.payload)) {
      globalState.showNotifier(log.payload);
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
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      context.showNotifier(message);
    }
    unawaited(coreController.shutdown(false));
  }
}
