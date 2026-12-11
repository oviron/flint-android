import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time for "5 minutes ago", so that what is on screen does not go stale:
/// moves on every [Clock.step] while the app is in the foreground.
final clockProvider = NotifierProvider.autoDispose<Clock, DateTime>(Clock.new);

/// The time the run timer counts by: moves every second while the app is in
/// the foreground and something watches it.
final runClockProvider = NotifierProvider.autoDispose<Clock, DateTime>(
  () => Clock(const Duration(seconds: 1)),
);

class Clock extends Notifier<DateTime> {
  static const step = Duration(seconds: 30);

  Clock([this.interval = step]);

  final Duration interval;

  Timer? _timer;

  DateTime now() => DateTime.now();

  @override
  DateTime build() {
    final lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _stop();
        if (state != AppLifecycleState.resumed) return;
        _tick();
        _start();
      },
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _stop();
    });
    // First read in the background, it waits for the foreground to move.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) _start();
    return now();
  }

  void _tick() => state = now();

  void _start() => _timer = Timer.periodic(interval, (_) => _tick());

  void _stop() => _timer?.cancel();
}
