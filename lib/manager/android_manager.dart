import 'dart:async';
import 'package:flint/common/common.dart';
import 'package:flint/state.dart';
import 'package:flint/controller.dart';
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
    // The saved state is what a start without the app builds the tunnel
    // from: it is written once the app set is read, never with a guess.
    ref.listenManual(effectiveAccessControlProvider, (prev, next) {
      if (next is AsyncData) _saveSharedState();
    });
    service?.addListener(this);
  }

  @override
  void dispose() {
    service?.removeListener(this);
    super.dispose();
  }

  @override
  void onServiceEvent(CoreEvent event) {
    coreEventManager.sendEvent(event);
    super.onServiceEvent(event);
  }

  void _saveSharedState() {
    debouncer.call(FunctionTag.saveSharedFile, () async {
      final acl = ref.read(effectiveAccessControlProvider);
      // Being read, or never read: the state would carry a set it guessed.
      if (acl.isLoading || !acl.hasValue) return;
      // Another profile's state waits for the core to take it: its apply
      // saves it then.
      final current = ref.read(currentProfileIdProvider);
      if (current != await preferences.getAppliedProfileId()) return;
      unawaited(preferences.saveShareState(ref.read(sharedStateProvider)));
    }, duration: const Duration(seconds: 1));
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
    globalState.showNotifier(appLocalizations.tunnelStartFailed(error));
    telemetry.track('vpn_start', {
      'result': 'error',
      'error_kind': startErrorKind(error),
      ..._connectionProps(),
    });
    super.onStartFailed(error);
  }

  @override
  void onRunStateChanged(DateTime? startTime) {
    unawaited(appController.applyRunState(startTime));
    final since = _runningSince;
    if (startTime != null && since == null) {
      // A start reported late, when the app opens over a running tunnel, is
      // not a start.
      if (DateTime.now().difference(startTime) < const Duration(minutes: 1)) {
        telemetry.track('vpn_start', {'result': 'ok', ..._connectionProps()});
      }
    } else if (startTime == null && since != null) {
      telemetry.track('vpn_stop', {
        'minutes': DateTime.now().difference(since).inMinutes,
        'reason': _crashed ? 'crash' : 'stop',
      });
      _crashed = false;
    }
    _runningSince = startTime;
    super.onRunStateChanged(startTime);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
