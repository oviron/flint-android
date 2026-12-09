import 'package:flint/common/redact.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:material_ui/material_ui.dart';

class CommonPrint {
  static CommonPrint? _instance;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  void log(String? message, {LogLevel logLevel = LogLevel.info}) {
    final text = redactLinks(message ?? '');
    final payload = '[APP] $text';
    debugPrint(payload);
    if (!appController.isAttach) {
      return;
    }
    // The Logs screen gets what a person can act on; the app's own
    // debugging stays in logcat and the core's debug file.
    if (showsInAppLogs(logLevel)) {
      appController.addLog(Log.app(text).copyWith(logLevel: logLevel));
    }
    // Skip if core not connected; logcat + ring buffer already captured it.
    try {
      if (coreController.isCompleted) {
        coreController.forwardHostLog(
          level: logLevel,
          tag: 'dart',
          payload: payload,
        );
      }
    } catch (_) {}
  }
}

final commonPrint = CommonPrint();

/// Whether an app message of [level] goes to the Logs screen: warnings and
/// errors, not the app's own debugging.
bool showsInAppLogs(LogLevel level) =>
    level == LogLevel.warning || level == LogLevel.error;
