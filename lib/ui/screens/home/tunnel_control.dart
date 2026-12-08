import 'dart:async';

import 'package:flint/controller.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/providers.dart';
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

final tunnelControlProvider = Provider<TunnelControl>(AppTunnelControl.new);

class AppTunnelControl implements TunnelControl {
  final Ref _ref;

  AppTunnelControl(this._ref);

  // The Android consent dialog stays open as long as the person leaves it.
  static const _consentWait = Duration(minutes: 2);

  @override
  bool get isStart => _ref.read(isStartProvider);

  @override
  Future<bool> start() async {
    final waiter = _RunStateWaiter();
    final pushes = service;
    pushes?.addListener(waiter);
    try {
      await appController.updateStatus(true, isInit: !_ref.read(initProvider));
      if (isStart || pushes == null) return isStart;
      // The service pushes the next run state once the start settles: a start
      // time when the tunnel is up, null when it stopped again.
      final startTime = await waiter.next.timeout(
        _consentWait,
        onTimeout: () => null,
      );
      return startTime != null || isStart;
    } finally {
      pushes?.removeListener(waiter);
    }
  }

  @override
  Future<void> stop() => appController.updateStatus(false);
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
