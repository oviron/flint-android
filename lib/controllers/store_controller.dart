part of '../controller.dart';

extension StoreControllerExt on AppController {
  void savePreferencesDebounce() {
    debouncer.call(FunctionTag.savePreferences, () async {
      // Read once a restore holding the settings has published its own.
      await preferences.whenConfigFree();
      await preferences.saveConfig(config);
    });
  }

  Future<void> handleClear() async {
    // The answer about reports lives natively too, and is read at the next
    // start before the app: without it, cleared settings would still send.
    try {
      await telemetry.revoke();
    } catch (e) {
      commonPrint.log(
        'telemetry consent kept: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
    await preferences.clearPreferences();
    commonPrint.log('clear preferences');
    await database.close();
    await File(await appPath.databasePath).safeDelete(recursive: true);
    final homeDir = Directory(await appPath.profilesPath);
    await for (final file in homeDir.list(recursive: true)) {
      await coreController.deleteFile(file.path);
    }
    await preferences.clearPreferences();
    unawaited(handleExit(false));
  }
}
