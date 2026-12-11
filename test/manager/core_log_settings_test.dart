import 'dart:async';

import 'package:flint/core/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/manager/core_log_settings.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Core extends Fake implements CoreController {
  final calls = <String>[];

  @override
  void startLog() => calls.add('startLog');

  @override
  void stopLog() => calls.add('stopLog');

  @override
  void setLogcatLevel(LogLevel level) => calls.add('logcat ${level.name}');

  @override
  void setFileLevel(LogLevel level) => calls.add('file ${level.name}');

  @override
  void setFileEnabled(bool enabled) => calls.add('fileEnabled $enabled');

  @override
  void setLogFilePath(String path) => calls.add('path $path');
}

void main() {
  late ProviderContainer container;
  late _Core core;
  Completer<String?>? path;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(logLevel: LogLevel.info));
    core = _Core();
    path = null;
    followCoreLogSettings(
      listen: container.listen,
      read: container.read,
      core: core,
      logFilePath: () => path?.future ?? Future.value('/logs/debug.log'),
    );
  });

  void status(CoreStatus value) =>
      container.read(coreStatusProvider.notifier).value = value;

  void settings({
    bool? inApp,
    LogLevel? logcat,
    LogLevel? file,
    bool? fileEnabled,
  }) => container
      .read(appSettingProvider.notifier)
      .update(
        (s) => s.copyWith(
          inAppLogsEnabled: inApp ?? s.inAppLogsEnabled,
          logcatLevel: logcat ?? s.logcatLevel,
          fileLogLevel: file ?? s.fileLogLevel,
          fileLogEnabled: fileEnabled ?? s.fileLogEnabled,
        ),
      );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  const wholeSet = [
    'path /logs/debug.log',
    'logcat info',
    'file info',
    'fileEnabled false',
    'startLog',
  ];

  test('nothing goes before the core connects', () async {
    settings(inApp: true, fileEnabled: true);
    await settle();
    expect(core.calls, isEmpty);
  });

  test('the whole set goes on connect, the path first', () async {
    settings(inApp: true);
    status(CoreStatus.connected);
    await settle();
    expect(core.calls, wholeSet);
  });

  // The sinks live in the core's process: a core that comes back has none.
  test('it goes again on every reconnect', () async {
    settings(inApp: true);
    status(CoreStatus.connected);
    await settle();
    status(CoreStatus.disconnected);
    status(CoreStatus.connecting);
    status(CoreStatus.connected);
    await settle();
    expect(core.calls, [...wholeSet, ...wholeSet]);
  });

  test('a change while connected goes at once, alone', () async {
    status(CoreStatus.connected);
    await settle();
    core.calls.clear();
    settings(inApp: true);
    await settle();
    settings(fileEnabled: true);
    await settle();
    expect(core.calls, ['startLog', 'fileEnabled true']);
  });

  test('a change made while away goes with the next connect', () async {
    status(CoreStatus.connected);
    await settle();
    status(CoreStatus.disconnected);
    core.calls.clear();
    settings(inApp: true, logcat: LogLevel.debug);
    await settle();
    expect(core.calls, isEmpty);
    status(CoreStatus.connected);
    await settle();
    expect(core.calls, [
      'path /logs/debug.log',
      'logcat info', // capped by the core's own level
      'file info',
      'fileEnabled false',
      'startLog',
    ]);
  });

  test('a change while the path is asked for waits for it', () async {
    path = Completer<String?>();
    status(CoreStatus.connected);
    await settle();
    settings(fileEnabled: true);
    expect(core.calls, isEmpty);
    path!.complete('/logs/debug.log');
    await settle();
    expect(core.calls, [
      'path /logs/debug.log',
      'logcat info',
      'file info',
      'fileEnabled true',
      'stopLog',
    ]);
  });
}
