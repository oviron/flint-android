import 'dart:async';
import 'dart:io';
import 'dart:math' show max;
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/library/swap.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final geoControllerProvider = Provider<GeoController>(GeoController.new);

/// Updates and imports the geo databases the running config uses.
class GeoController {
  final Ref _ref;

  GeoController(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  RunController get _run => _ref.read(runControllerProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  /// Brings the databases of the running config up to date through the
  /// core; '' when done, else why not.
  Future<String> updateGeoDatabases() async {
    final message = await _core.updateGeoDatabases();
    if (message.isNotEmpty) {
      commonPrint.log('geo update: $message', logLevel: LogLevel.warning);
    }
    return message;
  }

  /// Puts the file at [path] in place of [item] and waits until the core
  /// runs with it: a config that could not download it offline is applied
  /// again, and a database already loaded is replaced by a fresh :remote, as
  /// the core keeps a loaded one. Throws when the file does not look like
  /// [item], or when the core does not take the profile with it.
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
    // A GeoSite file without a category the running profile uses would only
    // stop it: said before anything is replaced.
    final running = _ref.read(appliedCoreProvider).config;
    if (item == geoSite && running != null) {
      final lacking = geositeCategoriesInUse(
        running,
      ).difference((await compute(_geositeFileCategories, path)).toSet());
      if (lacking.isNotEmpty) {
        throw appLocalizations.setGeoImportLacks(lacking.join(', '));
      }
    }
    final home = await appPath.homeDirPath;
    final target = geoFileOf(item, home);
    final replacing = missingGeoItems([item], home).isEmpty;
    // The base that works stays aside until the core runs with the new one.
    final previous = File('${target.path}.previous');
    if (replacing) await target.copy(previous.path);
    try {
      await _installGeoFile(source, target);
      commonPrint.log('geo imported: ${item.label}');
      if (!_ref.read(initProvider)) return;
      final failure = await _runWithGeo(replacing: replacing);
      if (failure == null) return;
      if (!replacing) throw failure;
      await _installGeoFile(previous, target);
      await _runWithGeo(replacing: true);
      throw appLocalizations.setGeoImportRefused(item.label, failure);
    } finally {
      await previous.safeDelete();
    }
  }

  // A rename keeps the copy the core has mapped intact until it reloads.
  Future<void> _installGeoFile(File source, File target) async {
    final copy = await source.copy('${target.path}.import');
    await copy.rename(target.path);
  }

  // Has the core load the databases on disk and apply the profile; why it did
  // not, or null. One it loaded is kept until its process is fresh.
  Future<String?> _runWithGeo({required bool replacing}) async {
    if (replacing) {
      await recycleRemote(
        wasRunning: _ref.read(isStartProvider),
        recycle: _run.coreRecycle,
      );
    } else {
      await _applier.applyProfile(force: true);
    }
    if (_ref.read(coreStatusProvider) != CoreStatus.connected) {
      return appLocalizations.coreServiceDisconnected;
    }
    return _ref.read(profileApplyResultProvider)?.failure;
  }
}

List<String> _geositeFileCategories(String path) =>
    parseGeositeCategories(File(path).readAsBytesSync());
