import 'package:flint/plugins/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the tunnel waits for, mirrored from the service's push.
class TunnelPhaseNotifier extends Notifier<TunnelPhase> {
  @override
  TunnelPhase build() => TunnelPhase.none;

  void set(TunnelPhase phase) => state = phase;
}

final tunnelPhaseProvider = NotifierProvider<TunnelPhaseNotifier, TunnelPhase>(
  TunnelPhaseNotifier.new,
);
