import 'package:flint/common/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the core last failed to start or crashed; null while it runs or was
/// never asked to. Home names the reason in its error card.
class CoreFailure extends Notifier<String?> {
  @override
  String? build() => null;

  void report(String reason) => state = reason;

  void clear() => state = null;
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
