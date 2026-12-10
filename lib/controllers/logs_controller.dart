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
    return picker.saveFileWithPath(utils.logFile, tempFilePath);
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
    return picker.saveFileWithPath('debug.log', tempFilePath);
  }
}

extension ReportLogExt on AppController {
  // What a problem report carries as its log: the end of the core's
  // debug.log when logging to a file is on, else the lines the app holds.
  // Cleaned of addresses and keys by the report itself.
  Future<String?> reportLog({int maxBytes = 150 * 1024}) async {
    final dir = await app?.getLogDirectory();
    if (dir != null && dir.isNotEmpty) {
      final file = File(join(dir, 'debug.log'));
      if (await file.exists()) {
        final length = await file.length();
        if (length > 0) {
          final raf = await file.open();
          try {
            final start = length > maxBytes ? length - maxBytes : 0;
            await raf.setPosition(start);
            final bytes = await raf.read(length - start);
            return utf8.decode(bytes, allowMalformed: true);
          } finally {
            await raf.close();
          }
        }
      }
    }
    final lines = _ref
        .read(logsProvider)
        .list
        .map((l) => '${l.dateTime} [${l.logLevel.name}] ${l.payload}')
        .join('\n');
    if (lines.isEmpty) return null;
    return lines.length > maxBytes
        ? lines.substring(lines.length - maxBytes)
        : lines;
  }
}
