import 'dart:async';

import 'package:flint/telemetry/telemetry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Crashes kept on the phone while reports were off: the home card offers
/// to send them.
final pendingCrashesProvider =
    AsyncNotifierProvider<PendingCrashesNotifier, List<PendingCrash>>(
      PendingCrashesNotifier.new,
    );

class PendingCrashesNotifier extends AsyncNotifier<List<PendingCrash>> {
  @override
  Future<List<PendingCrash>> build() => telemetry.pendingCrashes();

  bool _sending = false;

  /// Sends what the card shows, once: a second tap while it goes does
  /// nothing, and a crash that came after the card was drawn waits.
  Future<int> send() async {
    final shown = state.value ?? const [];
    if (_sending || shown.isEmpty) return 0;
    _sending = true;
    try {
      return await telemetry.sendPendingCrashes([for (final c in shown) c.id]);
    } finally {
      _sending = false;
      ref.invalidateSelf();
    }
  }

  Future<void> discard() async {
    await telemetry.discardPendingCrashes();
    state = const AsyncData([]);
  }
}

/// What waits on the phone to be sent, for the settings page.
final telemetryQueueProvider = FutureProvider.autoDispose<TelemetryQueue>(
  (ref) => telemetry.queueState(),
);

/// Whether this build reports at all (false for a package that is not ours).
final telemetryAvailableProvider = FutureProvider<bool>(
  (ref) => telemetry.available(),
);
