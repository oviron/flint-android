import 'dart:async';

import 'package:flint/common/error_text.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';

/// Runs an action once calls to it stop coming for [delay]: the last call's
/// action, as it captured what it needs. Each user keeps its own. Nothing
/// awaits the action, so what it throws is logged under [name] here.
class Debouncer {
  final String name;
  final Duration delay;
  Timer? _timer;

  Debouncer(this.name, {this.delay = const Duration(milliseconds: 600)});

  void call(FutureOr<void> Function() action, {Duration? delay}) {
    _timer?.cancel();
    _timer = Timer(delay ?? this.delay, () {
      _timer = null;
      unawaited(
        Future.sync(action).catchError((Object e, StackTrace s) {
          commonPrint.log(
            '$name failed: ${errorText(e)}\n$s',
            logLevel: LogLevel.warning,
          );
        }),
      );
    });
  }

  /// Drops the call waiting to run, for an owner that goes away.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
