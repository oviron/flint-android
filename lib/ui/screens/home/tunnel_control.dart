import 'dart:async';

import 'package:flint/controller.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Starts and stops the tunnel for Home and onboarding, and tells how a start
/// ended.
abstract class TunnelControl {
  bool get isStart;

  /// Asks for the tunnel and waits until the service says whether it came
  /// up. False when it stopped instead: Android refused the VPN, or the
  /// start failed.
  Future<bool> start();

  Future<void> stop();
}

final tunnelControlProvider = Provider<TunnelControl>(
  (ref) => AppTunnelControl.using(
    isStart: () => ref.read(isStartProvider),
    // handleStart marks the start before it asks the service.
    startRequested: () => globalState.startTime != null,
    requestStart: () =>
        appController.updateStatus(true, isInit: !ref.read(initProvider)),
    requestStop: () => appController.updateStatus(false),
    listen: service?.addListener,
    unlisten: service?.removeListener,
  ),
);

class AppTunnelControl implements TunnelControl {
  final bool Function() _isStart;
  final bool Function() _startRequested;
  final Future<void> Function() _requestStart;
  final Future<void> Function() _requestStop;

  /// The service's run-state pushes; null where there is no service.
  final void Function(ServiceListener)? _listen;
  final void Function(ServiceListener)? _unlisten;

  AppTunnelControl.using({
    required bool Function() isStart,
    required bool Function() startRequested,
    required Future<void> Function() requestStart,
    required Future<void> Function() requestStop,
    void Function(ServiceListener)? listen,
    void Function(ServiceListener)? unlisten,
  }) : _isStart = isStart,
       _startRequested = startRequested,
       _requestStart = requestStart,
       _requestStop = requestStop,
       _listen = listen,
       _unlisten = unlisten;

  // The Android consent dialog stays open as long as the person leaves it.
  static const _consentWait = Duration(minutes: 2);

  @override
  bool get isStart => _isStart();

  @override
  Future<bool> start() async {
    final listen = _listen;
    if (listen == null) {
      await _requestStart();
      return isStart;
    }
    final waiter = _RunStateWaiter();
    listen(waiter);
    try {
      await _requestStart();
      // The app marks the tunnel started before Android has answered, so
      // only the service's next run state tells: a start time when the
      // tunnel is up, null when it stopped again. A start that never
      // reached the service gets no answer at all.
      if (!_startRequested()) return false;
      final startTime = await waiter.next.timeout(
        _consentWait,
        onTimeout: () => null,
      );
      return startTime != null;
    } finally {
      _unlisten?.call(waiter);
    }
  }

  @override
  Future<void> stop() => _requestStop();
}

class _RunStateWaiter with ServiceListener {
  final _next = Completer<DateTime?>();

  Future<DateTime?> get next => _next.future;

  @override
  void onRunStateChanged(DateTime? startTime) {
    if (!_next.isCompleted) _next.complete(startTime);
  }
}

/// True while Home's start is in flight, so the button can say
/// «Подключаемся…» before the tunnel exists.
class HomeStarting extends Notifier<bool> {
  @override
  bool build() => false;

  /// The power button: connects, disconnects, or cancels a start.
  Future<void> toggle() async {
    final control = ref.read(tunnelControlProvider);
    if (state || control.isStart) {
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
