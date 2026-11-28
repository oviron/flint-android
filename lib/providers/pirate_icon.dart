import 'dart:async';

import 'package:flint/plugins/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared state for the Captain Flint pirate icon toggle so Theme and About
/// never flash the default icon while waiting for a fresh platform lookup.
final pirateIconProvider = NotifierProvider<PirateIconNotifier, bool?>(
  PirateIconNotifier.new,
);

class PirateIconNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final enabled = await app?.isPirateIconEnabled() ?? false;
    if (!ref.mounted) return;
    state = enabled;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await app?.setPirateIconEnabled(enabled);
  }
}
