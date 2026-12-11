import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

extension ReadSettled on Ref {
  /// The value [future] settles on, its provider held until then. An
  /// auto-dispose provider that only a screen watches would otherwise end
  /// while it loads, and a decision would wait on it for nothing; read
  /// settled, it is never one loaded before a change either.
  Future<T> readSettled<T>(ProviderListenable<Future<T>> future) async {
    final held = listen(future, (_, _) {});
    try {
      return await held.read();
    } finally {
      held.close();
    }
  }
}
