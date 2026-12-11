import 'dart:async';

import 'package:flint/common/app_localizations.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the core last failed to start or crashed; null while it runs or was
/// never asked to, and while the service may still bring it back by itself:
/// a failure a restore puts right is never shown. Home names the reason in
/// its error card.
class CoreFailure extends Notifier<String?> {
  /// How long a failure waits for a restore to begin, or for one that has
  /// just ended to clear it. A timer because the service tells only that a
  /// restore begins ([TunnelPhase.restoring]), never that none will come
  /// (it gives up after too many lately); the tests run it by a fake clock.
  static const settleTime = Duration(seconds: 2);

  String? _held;
  Timer? _settling;

  @override
  String? build() {
    ref.onDispose(() => _settling?.cancel());
    ref.listen(tunnelPhaseProvider, (_, phase) {
      switch (phase) {
        case TunnelPhase.restoring:
          _settling?.cancel();
          _held = state ?? _held;
          state = null;
        case TunnelPhase.consent:
          // Over a restore, which goes on after it.
          _settling?.cancel();
        case TunnelPhase.none:
          if (_held != null) _settle();
      }
    });
    return null;
  }

  // A failed retry is told again, with the same reason too.
  @override
  bool updateShouldNotify(String? previous, String? next) =>
      previous != next || next != null;

  /// [restorable]: the tunnel was running, so the service restores it unless
  /// it did so too often lately.
  void report(String reason, {bool restorable = false}) {
    final waiting =
        ref.read(tunnelPhaseProvider) == TunnelPhase.restoring ||
        (_settling?.isActive ?? false);
    if (!waiting && !restorable) {
      state = reason;
      return;
    }
    _held = reason;
    if (!waiting) _settle();
  }

  void clear() {
    _settling?.cancel();
    _held = null;
    state = null;
  }

  void _settle() {
    _settling?.cancel();
    _settling = Timer(settleTime, () {
      final reason = _held;
      _held = null;
      if (reason != null) state = reason;
    });
  }
}

final coreFailureProvider = NotifierProvider<CoreFailure, String?>(
  CoreFailure.new,
);

/// [message] from the service in the person's words, when it is one the
/// app knows: «Service disconnected» is the core's process gone.
String coreFailureText(String message) => switch (message.trim()) {
  'Service disconnected' => appLocalizations.coreServiceDisconnected,
  _ => message,
};

/// Whether a restart of the core brings the tunnel up: as [asked] (a
/// version swap says whether it ran), else only when the tunnel was running
/// when the core's process died ([lostToCrash]); never after a refused
/// consent or a stop.
bool restartStartsTunnel({required bool? asked, required bool lostToCrash}) =>
    asked ?? lostToCrash;
