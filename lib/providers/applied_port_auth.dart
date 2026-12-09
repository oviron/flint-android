// The logins the core takes on its local port, published once the core has
// accepted a config, so a screen never shows a config still being prepared
// or one the core refused.

import 'package:flint/common/inbound_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The `authentication` entries of the config the core last accepted;
/// null until one is accepted in this run, after a refusal, and while the
/// accepted one opens no port (no profile yet), whose logins say nothing of
/// the port that will run.
final appliedPortAuthProvider =
    NotifierProvider<AppliedPortAuth, List<String>?>(AppliedPortAuth.new);

class AppliedPortAuth extends Notifier<List<String>?> {
  @override
  List<String>? build() => null;

  /// Called with the config handed to the core and whether it took it.
  void publish(Map<String, dynamic> config, {required bool accepted}) {
    state = accepted && hasInbound(config) ? portAuthOf(config) : null;
  }
}

/// The `authentication` entries of [config]; empty when there are none.
List<String> portAuthOf(Map<String, dynamic> config) {
  final auth = config['authentication'];
  if (auth is! Iterable) return const [];
  return [for (final entry in auth) '$entry'];
}
