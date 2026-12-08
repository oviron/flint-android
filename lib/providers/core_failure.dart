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
