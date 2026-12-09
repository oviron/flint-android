part of '../controller.dart';

extension GeoControllerExt on AppController {
  /// Brings the databases of the running config up to date through the
  /// core; '' when done, else why not.
  Future<String> updateGeoDatabases() async {
    final message = await coreController.updateGeoDatabases();
    if (message.isNotEmpty) {
      commonPrint.log('geo update: $message', logLevel: LogLevel.warning);
    }
    return message;
  }

  /// Puts the file at [path] in place of [item] and waits until the core
  /// runs with it: a config that could not download it offline is applied
  /// again, and a database already loaded is replaced by restarting the
  /// core, which keeps a loaded one until then. Throws when the file does
  /// not look like [item].
  Future<void> importGeoDatabase(GeoItem item, String path) async {
    final source = File(path);
    final length = await source.length();
    final file = await source.open();
    final Uint8List head;
    final Uint8List tail;
    try {
      head = await file.read(64);
      // MaxMind's metadata is in the last 128 KiB.
      await file.setPosition(max(0, length - 128 * 1024));
      tail = await file.read(128 * 1024);
    } finally {
      await file.close();
    }
    if (!looksLikeGeoDatabase(item, head, tail)) {
      throw appLocalizations.setGeoImportWrong(item.label);
    }
    final home = await appPath.homeDirPath;
    final target = geoFileOf(item, home);
    final replacing = missingGeoItems([item], home).isEmpty;
    // A rename keeps the copy the core has mapped intact until it reloads.
    final copy = await source.copy('${target.path}.import');
    await copy.rename(target.path);
    commonPrint.log('geo imported: ${item.label}');
    if (!_ref.read(initProvider)) return;
    if (replacing) {
      await restartCore();
    } else {
      await applyProfile(force: true);
    }
  }
}
