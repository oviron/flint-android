import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time for «5 минут назад», so that what is on screen does not go stale:
/// moves on every [step] while the app is in the foreground.
final clockProvider = NotifierProvider.autoDispose<Clock, DateTime>(Clock.new);

class Clock extends Notifier<DateTime> {
  static const step = Duration(seconds: 30);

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
    _start();
    return now();
  }

  void _tick() => state = now();

  void _start() => _timer = Timer.periodic(step, (_) => _tick());

  void _stop() => _timer?.cancel();
}
