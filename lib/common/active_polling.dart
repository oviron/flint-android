import 'dart:async';

import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter/widgets.dart';

// Not a widget: what a screen mixes in to poll while it is shown.
// Polls on a timer while the app is in the foreground. A timer, not a
// post-frame callback: a poll that changes nothing draws no frame, and a chain
// waiting on one stalls. At most one poll runs at a time.
mixin ActivePollingMixin<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  Timer? _timer;
  bool _isForeground = true;
  bool _isPolling = false;
  bool _isRunning = false;
  // Moves when a poll still out is let go: its end then changes nothing.
  int _epoch = 0;

  Duration get pollInterval;

  /// What is polled, for the log: type names are obfuscated in release.
  String get pollName;

  Future<void> poll();

  /// Whether there is anything to poll, besides the app being in front.
  /// Call [pollingChanged] when it changes.
  bool get shouldPoll => true;

  /// Starts or stops the polling after [shouldPoll] changed; starting polls
  /// at once. A poll still out when it stops, or when [restart] says what it
  /// polls is new, is let go: the next one does not wait for it.
  void pollingChanged({bool restart = false}) {
    if (restart || !shouldPoll) {
      _epoch++;
      _isRunning = false;
      _stop();
    }
    _sync();
  }

  bool get _canPoll => mounted && _isForeground && shouldPoll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _isForeground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final isForeground = state == AppLifecycleState.resumed;
    if (isForeground == _isForeground) return;
    _isForeground = isForeground;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  void _sync() => _canPoll ? _start() : _stop();

  void _start() {
    if (_isPolling) return;
    _isPolling = true;
    if (!_isRunning) unawaited(_run());
  }

  void _stop() {
    _isPolling = false;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _run() async {
    final epoch = _epoch;
    _isRunning = true;
    try {
      await poll();
    } catch (e) {
      commonPrint.log(
        '$pollName poll failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    } finally {
      if (epoch == _epoch) {
        _isRunning = false;
        if (_isPolling && _canPoll) _timer = Timer(pollInterval, _tick);
      }
    }
  }

  void _tick() {
    _timer = null;
    if (_isPolling && _canPoll) unawaited(_run());
  }
}
