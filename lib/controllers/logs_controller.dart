part of '../controller.dart';

extension LogsControllerExt on AppController {
  void addLog(Log log) {
    _ref.read(logsProvider).add(log);
  }

  // Saves [logs], the lines on screen, one per line: time, level, text.
  Future<bool> exportLogs(List<Log> logs) async {
    final tempFilePath = await appPath.tempFilePath;
    await File(tempFilePath).safeWriteAsString(
      logs
          .map((l) => '${l.dateTime} [${l.logLevel.name}] ${l.payload}')
          .join('\n'),
    );
    return await picker.saveFileWithPath(utils.logFile, tempFilePath) != null;
  }

  // Saves the core's debug.log, which exists only while logging to a file is
  // on. Null when there is no file to save; false when the picker was
  // dismissed.
  Future<bool?> exportDebugLog() async {
    final dir = await app?.getLogDirectory();
    if (dir == null || dir.isEmpty) return null;
    final log = File(join(dir, 'debug.log'));
    if (!await log.exists() || await log.length() == 0) return null;
    final tempFilePath = await appPath.tempFilePath;
    await log.copy(tempFilePath);
    return await picker.saveFileWithPath('debug.log', tempFilePath) != null;
  }
}
