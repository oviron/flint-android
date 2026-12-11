import 'dart:async';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/controllers/config_updater.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/telemetry/scrub.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/ui/screens/home/server_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AndroidManager extends ConsumerStatefulWidget {
  final Widget child;

  const AndroidManager({super.key, required this.child});

  @override
  ConsumerState<AndroidManager> createState() => _AndroidContainerState();
}

class _AndroidContainerState extends ConsumerState<AndroidManager>
    with ServiceListener {
  // The tunnel's start as last reported, for how long it ran.
  DateTime? _runningSince;
  bool _crashed = false;
  bool _opened = false;
  final _saveShared = Debouncer(
    'saving the shared state',
    delay: const Duration(seconds: 1),
  );

  // Labels only: never a server's name or address (PRIVACY.md).
  Map<String, Object?> _connectionProps() {
    final server = ref.read(homeServerProvider);
    final protocol = server?.group.all
        .where((p) => p.name == server.name)
        .firstOrNull
        ?.type;
    return {
      'mode': ref.read(vpnSettingProvider).enable ? 'vpn' : 'port',
      'routing': ref.read(patchClashConfigProvider).mode.name,
      'protocol': protocol?.toLowerCase(),
      'network': ref.read(currentNetworkSnapshotProvider).type.name,
    };
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(appSettingProvider.select((state) => state.hidden), (
      prev,
      next,
    ) {
      app?.updateExcludeFromRecents(next);
    }, fireImmediately: true);
    // At launch and on every change of the answer, wherever it comes from
    // (the question, settings, the crash card, a restored backup).
    ref.listenManual(
      appSettingProvider.select((s) => (s.crashReports, s.usageStats)),
      (prev, next) async {
        // At launch the native file counts and is only read; a change is
        // written to it. This listener is the one writer.
        final held = prev == null
            ? await telemetry.adopt() ?? (crashes: next.$1, stats: next.$2)
            : await telemetry.apply(crashes: next.$1, stats: next.$2);
        // Changed again meanwhile: that change is written by its own call,
        // and this answer must not undo it.
        final now = ref.read(appSettingProvider);
        if ((now.crashReports, now.usageStats) != next) return;
        if (held != (crashes: next.$1, stats: next.$2)) {
          // Not written: the settings show what the native side holds, which
          // is what every process goes by.
          ref
              .read(appSettingProvider.notifier)
              .update(
                (s) => s.copyWith(
                  crashReports: held.crashes,
                  usageStats: held.stats,
                ),
              );
          return;
        }
        // Once a launch, as soon as statistics are on: on a first run that
        // is after the person answers the question.
        if (_opened || next.$2 != true) return;
        _opened = true;
        telemetry.track('app_open', {
          'mode': ref.read(vpnSettingProvider).enable ? 'vpn' : 'port',
          'profiles': _bucket(ref.read(profilesProvider).length),
        });
      },
      fireImmediately: true,
    );
    ref.listenManual(networkDetectionProvider.select((s) => s.route), (
      prev,
      next,
    ) {
      if (next == CheckRoute.none || next == prev) return;
      telemetry.track('route_check', {
        'route': next.name,
        'network': ref.read(currentNetworkSnapshotProvider).type.name,
      });
    });
    ref.listenManual(sharedStateProvider, (prev, next) {
      if (prev != next) {
        _saveSharedState();
        if (prev?.needSyncSharedState != next.needSyncSharedState) {
          service?.syncState(next.needSyncSharedState);
        }
      }
    });
    service?.addListener(this);
  }

  @override
  void dispose() {
    service?.removeListener(this);
    _saveShared.cancel();
    super.dispose();
  }

  @override
  void onServiceEvent(CoreEvent event) {
    coreEventManager.sendEvent(event);
    super.onServiceEvent(event);
  }

  // A start without the app reads the app's own settings, and the VPN options
  // in the snapshot accepted with config.yaml: a change of them goes to that
  // snapshot, whose profile, picks and app set stay those of its config.
  void _saveSharedState() {
    _saveShared(() async {
      await preferences.saveShareState(ref.read(sharedStateProvider));
      try {
        await ref.read(configUpdaterProvider).publishAcceptedSettings();
      } catch (e) {
        commonPrint.log('accepted settings: ${errorText(e)}');
      }
    });
  }

  static String _bucket(int n) => switch (n) {
    0 => '0',
    1 => '1',
    < 6 => '2-5',
    _ => '6+',
  };

  @override
  void onServiceCrash(String message) {
    _crashed = true;
    coreEventManager.sendEvent(
      CoreEvent(type: CoreEventType.crash, data: message),
    );
    super.onServiceCrash(message);
  }

  @override
  void onTunnelPhaseChanged(TunnelPhase phase) {
    ref.read(tunnelPhaseProvider.notifier).set(phase);
    super.onTunnelPhaseChanged(phase);
  }

  @override
  void onStartFailed(String error) {
    uiHost.showNotifier(appLocalizations.tunnelStartFailed(error));
    telemetry.track('vpn_start', {
      'result': 'error',
      'error_kind': startErrorKind(error),
      ..._connectionProps(),
    });
    super.onStartFailed(error);
  }

  @override
  void onRunStateChanged(DateTime? startTime) {
    unawaited(ref.read(runControllerProvider).applyRunState(startTime));
    switch (runReportFor(
      startTime: startTime,
      runningSince: _runningSince,
      crashed: _crashed,
      now: DateTime.now(),
    )) {
      case RunStarted():
        telemetry.track('vpn_start', {'result': 'ok', ..._connectionProps()});
      case RunStopped(:final minutes, :final crashed):
        telemetry.track('vpn_stop', {
          'minutes': minutes,
          'reason': crashed ? 'crash' : 'stop',
        });
        _crashed = false;
      case null:
        break;
    }
    _runningSince = startTime;
    super.onRunStateChanged(startTime);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// What a run state the service reports tells the usage statistics.
sealed class RunReport {
  const RunReport();
}

/// A tunnel that came up now.
final class RunStarted extends RunReport {
  const RunStarted();
}

/// A tunnel that went down after [minutes], by a crash of the core or not.
final class RunStopped extends RunReport {
  final int minutes;
  final bool crashed;

  const RunStopped({required this.minutes, required this.crashed});
}

/// The report of a run state with [startTime] (null: stopped) after one
/// [runningSince]; [crashed] when the core crashed meanwhile. A start
/// reported late, when the app opens over a running tunnel, is not a start;
/// a state that repeats the last one reports nothing.
RunReport? runReportFor({
  required DateTime? startTime,
  required DateTime? runningSince,
  required bool crashed,
  required DateTime now,
}) {
  if (startTime != null && runningSince == null) {
    return now.difference(startTime) < const Duration(minutes: 1)
        ? const RunStarted()
        : null;
  }
  if (startTime == null && runningSince != null) {
    return RunStopped(
      minutes: now.difference(runningSince).inMinutes,
      crashed: crashed,
    );
  }
  return null;
}
