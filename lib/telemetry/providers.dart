import 'dart:async';

import 'package:flint/telemetry/telemetry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's [Telemetry], for code that has a Ref; tests override it.
final telemetryProvider = Provider<Telemetry>((ref) => telemetry);

/// Crashes kept on the phone while reports were off: the home card offers
/// to send them.
final pendingCrashesProvider =
    AsyncNotifierProvider<PendingCrashesNotifier, List<PendingCrash>>(
      PendingCrashesNotifier.new,
    );

class PendingCrashesNotifier extends AsyncNotifier<List<PendingCrash>> {
  @override
  Future<List<PendingCrash>> build() =>
      ref.watch(telemetryProvider).pendingCrashes();

  bool _sending = false;

  /// Sends what the card shows, once: a second tap while it goes does
  /// nothing, and a crash that came after the card was drawn waits.
  Future<int> send() async {
    final shown = state.value ?? const [];
    if (_sending || shown.isEmpty) return 0;
    _sending = true;
    try {
      return await ref.read(telemetryProvider).sendPendingCrashes([
        for (final c in shown) c.id,
      ]);
    } finally {
      _sending = false;
      ref.invalidateSelf();
    }
  }

  Future<void> discard() async {
    await ref.read(telemetryProvider).discardPendingCrashes();
    state = const AsyncData([]);
  }
}

/// What waits on the phone to be sent, for the settings page.
final telemetryQueueProvider = FutureProvider.autoDispose<TelemetryQueue>(
  (ref) => ref.watch(telemetryProvider).queueState(),
);

/// Whether this build reports at all (false for a package that is not ours).
final telemetryAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(telemetryProvider).available(),
);
