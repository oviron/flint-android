part of '../controller.dart';

extension GeoControllerExt on AppController {
  /// The databases the config the core runs uses; the bundled two before
  /// any config was applied.
  Set<GeoItem> geoItemsRunning() {
    final config = globalState.startConfig;
    return config == null ? {geoMmdb, geoSite} : geoItemsInUse(config);
  }

  /// Brings the databases of the running config up to date through the
  /// core; '' when done, else why not. A database found current is marked
  /// checked, as its file keeps its date.
  Future<String> updateGeoDatabases() async {
    final home = await appPath.homeDirPath;
    final inUse = geoItemsRunning();
    final message = await coreController.updateGeoDatabases(
      inUse: inUse,
      onDevice: (item) => missingGeoItems([item], home).isEmpty,
    );
    if (message.isEmpty) {
      final now = DateTime.now();
      for (final item in inUse.difference(missingGeoItems(inUse, home))) {
        await preferences.setGeoChecked(item.fileName, now);
      }
    } else {
      commonPrint.log('geo update: $message', logLevel: LogLevel.warning);
    }
    return message;
  }

  /// Puts the file at [path] in place of [item] and applies the profile
  /// again, so a config that could not download it offline runs now. Throws
  /// when the file does not look like [item].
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
    // A rename keeps the copy the core has mapped intact until it reloads.
    final copy = await source.copy(join(home, '${item.fileName}.import'));
    await copy.rename(join(home, item.fileName));
    commonPrint.log('geo imported: ${item.label}');
    if (_ref.read(initProvider)) applyProfileDebounce(force: true);
  }
}
