import 'package:flint/common/redact.dart';
import 'package:flint/enum/enum.dart';
import 'package:material_ui/material_ui.dart';

/// Where an app log line goes besides logcat once the app runs: the Logs
/// screen and the core's debug file. [text] is already cleaned of links.
typedef LogSink = void Function(String text, LogLevel level);

class CommonPrint {
  static CommonPrint? _instance;

  LogSink? _sink;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  /// Sends every line from now on to [sink] as well; null stops that. The
  /// logger is reached from everywhere, the core layer included, so it knows
  /// the app only through this.
  void attach(LogSink? sink) => _sink = sink;

  void log(String? message, {LogLevel logLevel = LogLevel.info}) {
    final text = redactLinks(message ?? '');
    debugPrint('[APP] $text');
    _sink?.call(text, logLevel);
  }
}

final commonPrint = CommonPrint();

/// Whether an app message of [level] goes to the Logs screen: warnings and
/// errors, not the app's own debugging.
bool showsInAppLogs(LogLevel level) =>
    level == LogLevel.warning || level == LogLevel.error;
