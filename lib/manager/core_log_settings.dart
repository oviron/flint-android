// The core's log sinks as the settings have them: the in-app log, logcat and
// the file. They live in the core's process and go with it.

import 'dart:async';

import 'package:flint/core/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

typedef CoreLogSettings = ({
  bool inApp,
  LogLevel logcat,
  LogLevel file,
  bool fileEnabled,
});

/// The sinks as the settings have them. Logcat and the file get no more than
/// the core's own log level allows: the core hands them every event,
/// whatever its own level.
final coreLogSettingsProvider = Provider.autoDispose<CoreLogSettings>((ref) {
  final (inApp, logcat, file, fileEnabled) = ref.watch(
    appSettingProvider.select(
      (s) =>
          (s.inAppLogsEnabled, s.logcatLevel, s.fileLogLevel, s.fileLogEnabled),
    ),
  );
  final core = ref.watch(patchClashConfigProvider.select((c) => c.logLevel));
  return (
    inApp: inApp,
    logcat: logcat.cappedBy(core),
    file: file.cappedBy(core),
    fileEnabled: fileEnabled,
  );
});

/// How [followCoreLogSettings] listens: a widget's `listenManual`, or a
/// container's `listen`.
typedef ListenTo =
    ProviderSubscription<T> Function<T>(
      ProviderListenable<T> provider,
      void Function(T? previous, T next) listener, {
      bool fireImmediately,
    });

/// Keeps [core]'s log sinks as the settings say. Every connect, a fresh core
/// or the same one connected again, gets the whole set, the file's path
/// ([logFilePath], none when it cannot be had) first: the file sink opens
/// when it is enabled and needs it. A change while connected goes at once;
/// one made meanwhile goes with the next connect. Nothing goes before: a
/// call to a core not connected waits for it, and is lost if that takes too
/// long.
void followCoreLogSettings({
  required ListenTo listen,
  required T Function<T>(ProviderListenable<T> provider) read,
  required CoreController core,
  required Future<String?> Function() logFilePath,
}) {
  bool connected() => read(coreStatusProvider) == CoreStatus.connected;
  // The connect whose set is on its way; the changes wait for it.
  var connects = 0;
  var applying = false;

  Future<void> applyAll() async {
    final connect = ++connects;
    applying = true;
    final path = await logFilePath();
    // A later connect sends its own.
    if (connect != connects) return;
    // Read while the changes still wait: a change not yet told is in it.
    final now = read(coreLogSettingsProvider);
    applying = false;
    if (!connected()) return;
    if (path != null) core.setLogFilePath(path);
    _send(core, now);
  }

  listen(coreStatusProvider, (_, next) {
    if (next == CoreStatus.connected) unawaited(applyAll());
  }, fireImmediately: true);
  listen(coreLogSettingsProvider, (previous, next) {
    if (connected() && !applying) _send(core, next, previous);
  });
}

// What of [now] differs from [before]: all of it without one.
void _send(
  CoreController core,
  CoreLogSettings now, [
  CoreLogSettings? before,
]) {
  if (now.logcat != before?.logcat) core.setLogcatLevel(now.logcat);
  if (now.file != before?.file) core.setFileLevel(now.file);
  if (now.fileEnabled != before?.fileEnabled) {
    core.setFileEnabled(now.fileEnabled);
  }
  if (now.inApp != before?.inApp) now.inApp ? core.startLog() : core.stopLog();
}
