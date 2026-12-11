import 'dart:async';

import 'package:flint/controllers/run_controller.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Starts and stops the tunnel for Home and onboarding, and tells how a start
/// ended.
abstract class TunnelControl {
  bool get isStart;

  /// False in «Только порт»: a start brings up the proxy port, not a VPN.
  bool get vpnEnabled;

  /// Asks for the tunnel and waits until the service says whether it came
  /// up. False when it stopped instead: Android refused the VPN, or the
  /// start failed.
  Future<bool> start();

  Future<void> stop();
}

final tunnelControlProvider = Provider<TunnelControl>(
  (ref) => AppTunnelControl.using(
    isStart: () => ref.read(isStartProvider),
    vpnEnabled: () => ref.read(vpnSettingProvider).enable,
    waitingForConsent: () =>
        ref.read(tunnelPhaseProvider) == TunnelPhase.consent,
    // A start is marked in the run state before the service is asked.
    startRequested: () => ref.read(runStateProvider).startTime != null,
    coreFailed: () => ref.read(coreFailureProvider) != null,
    requestStart: () {
      ref.read(tunnelRecreateProvider.notifier).newConnection();
      // After the launch: its auto-start, when it made one, is this start.
      return ref.read(runControllerProvider).ensureStatus(true);
    },
    requestRestart: () => ref.read(runControllerProvider).restartCore(true),
    requestStop: () => ref.read(runControllerProvider).updateStatus(false),
    listen: service?.addListener,
    unlisten: service?.removeListener,
    // A check that ran while Android's dialog was open saw the direct IP.
    onConfirmed: () => ref.read(networkDetectionProvider.notifier).recheck(),
  ),
);

class AppTunnelControl implements TunnelControl {
  final bool Function() _isStart;
  final bool Function() _vpnEnabled;
  final bool Function() _waitingForConsent;
  final Duration _answerWait;
  final bool Function() _startRequested;
  final bool Function() _coreFailed;
  final Future<void> Function() _requestStart;

  /// A start after the core failed: as «Перезапустить», and with the VPN.
  final Future<void> Function()? _requestRestart;
  final Future<void> Function() _requestStop;

  /// The service's run-state pushes; null where there is no service.
  final void Function(ServiceListener)? _listen;
  final void Function(ServiceListener)? _unlisten;

  /// Called once the service confirms a start.
  final void Function()? _onConfirmed;

  _RunStateWaiter? _waiting;

  AppTunnelControl.using({
    required bool Function() isStart,
    bool Function()? vpnEnabled,
    bool Function()? waitingForConsent,
    Duration answerWait = const Duration(minutes: 2),
    required bool Function() startRequested,
    bool Function()? coreFailed,
    required Future<void> Function() requestStart,
    Future<void> Function()? requestRestart,
    required Future<void> Function() requestStop,
    void Function(ServiceListener)? listen,
    void Function(ServiceListener)? unlisten,
    void Function()? onConfirmed,
  }) : _isStart = isStart,
       _vpnEnabled = vpnEnabled ?? _yes,
       _waitingForConsent = waitingForConsent ?? _no,
       _answerWait = answerWait,
       _onConfirmed = onConfirmed,
       _startRequested = startRequested,
       _coreFailed = coreFailed ?? _no,
       _requestStart = requestStart,
       _requestRestart = requestRestart,
       _requestStop = requestStop,
       _listen = listen,
       _unlisten = unlisten;

  static bool _yes() => true;
  static bool _no() => false;

  @override
  bool get isStart => _isStart();

  @override
  bool get vpnEnabled => _vpnEnabled();

  @override
  Future<bool> start() async {
    // Already up, e.g. a new profile added while connected: the service
    // skips a second start and sends no new run state.
    if (isStart) return true;
    final request = _coreFailed()
        ? _requestRestart ?? _requestStart
        : _requestStart;
    final listen = _listen;
    if (listen == null) {
      await request();
      return isStart;
    }
    final waiter = _RunStateWaiter();
    _waiting = waiter;
    listen(waiter);
    try {
      await request();
      // The app marks the tunnel started before Android has answered, so
      // only the service's next run state tells: a start time when the
      // tunnel is up, null when it stopped again. A start that never
      // reached the service gets no answer at all.
      if (!_startRequested()) return false;
      waiter.asked = true;
      final startTime = await _answer(waiter);
      if (startTime != null) _onConfirmed?.call();
      return startTime != null;
    } finally {
      _unlisten?.call(waiter);
      if (identical(_waiting, waiter)) _waiting = null;
    }
  }

  // Android's dialog stays open as long as the person leaves it, and a late
  // «Allow» still brings the tunnel up: while it is open, keep waiting. With
  // no answer and no dialog, cancel the attempt rather than leave it behind.
  Future<DateTime?> _answer(_RunStateWaiter waiter) async {
    while (true) {
      final answer = await waiter.next
          .then<_Answer?>(_Answer.new)
          .timeout(_answerWait, onTimeout: () => null);
      if (answer != null) return answer.startTime;
      if (_waitingForConsent()) continue;
      await _requestStop();
      return null;
    }
  }

  // A cancelled start may never get a run state of its own (the stop finds
  // nothing running), so the cancel itself ends the wait.
  @override
  Future<void> stop() {
    _waiting?.cancel();
    return _requestStop();
  }
}

class _Answer {
  final DateTime? startTime;

  const _Answer(this.startTime);
}

class _RunStateWaiter with ServiceListener {
  final _next = Completer<DateTime?>();

  // The start has reached the service. «Stopped» before that is no answer to
  // it: a core that is connected anew repeats the state it finds.
  bool asked = false;

  Future<DateTime?> get next => _next.future;

  void cancel() => _complete(null);

  @override
  void onRunStateChanged(DateTime? startTime) {
    if (asked || startTime != null) _complete(startTime);
  }

  void _complete(DateTime? startTime) {
    if (!_next.isCompleted) _next.complete(startTime);
  }
}

/// True while Home's start is in flight, so the button can say
/// «Подключаемся…» before the tunnel exists.
class HomeStarting extends Notifier<bool> {
  @override
  bool build() => false;

  /// The power button: connects, disconnects, or cancels a start, a wait
  /// for Android's consent or a restore.
  Future<void> toggle() async {
    final control = ref.read(tunnelControlProvider);
    final busy = ref.read(tunnelPhaseProvider) != TunnelPhase.none;
    if (state || busy || control.isStart) {
      await control.stop();
      return;
    }
    state = true;
    try {
      await control.start();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final homeStartingProvider = NotifierProvider<HomeStarting, bool>(
  HomeStarting.new,
);
