import 'dart:async';
import 'dart:convert';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constant.dart';
import 'error_text.dart';
import 'groups_snapshot.dart';
import 'print.dart';

/// Stored data the app cannot read; only a reset gets past it.
class DamagedLocalData implements Exception {
  const DamagedLocalData();

  @override
  String toString() =>
      'Local data is damaged. A reset is required to fix this issue.';
}

/// Where the text of a config that did not decode is kept.
const damagedConfigKey = 'config.damaged';

// Keys the Android side reads too (DartPrefs.kt). Both sides are checked
// against test/fixtures/dart_prefs.json (test/common/dart_prefs_test.dart,
// DartPrefsTest.kt).
const versionKey = 'version';
const sharedStateKey = 'sharedState';
const inboundAuthKey = 'inboundAuth';
const happHwidKey = 'happHwid';
const groupsSnapshotKeyPrefix = 'groupsSnapshot.';

class Preferences {
  static Preferences? _instance;
  Completer<SharedPreferences?> sharedPreferencesCompleter = Completer();

  Future<bool> get isInit async =>
      await sharedPreferencesCompleter.future != null;

  Preferences._internal() {
    SharedPreferences.getInstance()
        .then((value) => sharedPreferencesCompleter.complete(value))
        .onError((_, _) => sharedPreferencesCompleter.complete(null));
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<int> getVersion() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getInt(versionKey) ?? 0;
  }

  Future<void> setVersion(int version) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setInt(versionKey, version);
  }

  /// The app's own settings a start without it reads (Ext.kt): the texts,
  /// the tile and the language. What runs with config.yaml (the profile, its
  /// picks and the VPN options) is not among them: it is the snapshot the
  /// Android side accepted with the config (accepted.dart).
  Future<void> saveShareState(SharedState shareState) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString(
      sharedStateKey,
      json.encode(
        shareState.copyWith(setupParams: null, vpnOptions: null).toJson(),
      ),
    );
  }

  /// The stored config; null when there is none (a fresh install). A config
  /// that does not decode is damaged, not absent: its text is kept under
  /// [damagedConfigKey] and [DamagedLocalData] is thrown, so the defaults are
  /// never written over it.
  Future<Map<String, Object?>?> getConfigMap() async {
    final preferences = await sharedPreferencesCompleter.future;
    final configString = preferences?.getString(configKey);
    if (configString == null) return null;
    try {
      final decoded = json.decode(configString);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      // Below, with a config that is not an object.
    }
    await preferences!.setString(damagedConfigKey, configString);
    throw const DamagedLocalData();
  }

  Future<Config?> getConfig() async {
    final configMap = await getConfigMap();
    if (configMap == null) {
      return null;
    }
    return Config.fromJson(configMap);
  }

  /// Keeps [config]; false, and not kept, while a restore holds the settings
  /// ([holdConfig]): it was read before the restored ones.
  Future<bool> saveConfig(Config config) =>
      _configHold != null ? Future.value(false) : _writeConfig(config);

  /// The settings write of the restore that holds them.
  Future<bool> saveHeldConfig(Config config) {
    assert(_configHold != null, 'saveHeldConfig outside holdConfig');
    return _writeConfig(config);
  }

  /// Runs [body] as the only writer of the settings, once the write in
  /// flight has landed: [saveConfig] keeps nothing meanwhile, and
  /// [whenConfigFree] waits for it to end.
  Future<T> holdConfig<T>(Future<T> Function() body) async {
    // Inline, so no other hold starts between the check and this one.
    for (var other = _configHold; other != null; other = _configHold) {
      await other.future;
    }
    final hold = _configHold = Completer<void>();
    try {
      await _configWrites;
      return await body();
    } finally {
      _configHold = null;
      hold.complete();
    }
  }

  /// When no restore holds the settings; a save that reads them after this
  /// reads what such a restore published.
  Future<void> whenConfigFree() async {
    for (var hold = _configHold; hold != null; hold = _configHold) {
      await hold.future;
    }
  }

  Completer<void>? _configHold;
  Future<void> _configWrites = Future.value();

  // One at a time, so a hold can wait for the one in flight.
  Future<bool> _writeConfig(Config config) {
    final write = _configWrites.then((_) async {
      final preferences = await sharedPreferencesCompleter.future;
      return await preferences?.setString(configKey, json.encode(config)) ??
          false;
    });
    _configWrites = write.then((_) {}, onError: (_) {});
    return write;
  }

  Future<String?> getInboundAuth() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getString(inboundAuthKey);
  }

  Future<bool> setInboundAuth(String value) async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.setString(inboundAuthKey, value) ?? false;
  }

  Future<String?> getHwid() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getString(happHwidKey);
  }

  Future<bool> setHwid(String value) async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.setString(happHwidKey, value) ?? false;
  }

  Future<void> saveGroupsSnapshot(int profileId, List<Group> groups) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString(
      '$groupsSnapshotKeyPrefix$profileId',
      encodeGroupsSnapshot(groups),
    );
  }

  Future<List<Group>> getGroupsSnapshot(int profileId) async {
    final preferences = await sharedPreferencesCompleter.future;
    final raw = preferences?.getString('$groupsSnapshotKeyPrefix$profileId');
    if (raw == null) return const [];
    return decodeGroupsSnapshot(raw);
  }

  Future<Map<String, dynamic>?> getAppUpdateCache() async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      final raw = preferences?.getString('appUpdateCache');
      if (raw == null) return null;
      return (json.decode(raw) as Map).cast<String, dynamic>();
    } catch (e) {
      // None makes the updater ask GitHub again, so nothing is lost.
      commonPrint.log(
        'update cache unreadable: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<bool> setAppUpdateCache(Map<String, dynamic> value) async {
    final preferences = await sharedPreferencesCompleter.future;
    return await preferences?.setString('appUpdateCache', json.encode(value)) ??
        false;
  }

  /// Device values the other local build of the app hands over with its data;
  /// group snapshots are keyed by profile ids that come along.
  Future<void> importTransferred(Map<String, Object?> values) async {
    final preferences = await sharedPreferencesCompleter.future;
    if (preferences == null) return;
    for (final key in preferences.getKeys()) {
      if (key.startsWith(groupsSnapshotKeyPrefix)) {
        await preferences.remove(key);
      }
    }
    for (final MapEntry(:key, :value) in values.entries) {
      if (value is String &&
          (key == happHwidKey ||
              key == inboundAuthKey ||
              key.startsWith(groupsSnapshotKeyPrefix))) {
        await preferences.setString(key, value);
      }
    }
  }

  /// What builds before preferences version 4 kept here of what a start
  /// without the app runs: the whole shared state, and the profile the
  /// Android side recorded as applied. Read once, by the step to version 4,
  /// which every install from v0.2.8 (version 2) takes; it can go with that
  /// step once no such install is left to upgrade.
  Future<({String? sharedState, int? appliedProfileId})>
  legacyStartState() async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.reload();
    return (
      sharedState: preferences?.getString(sharedStateKey),
      appliedProfileId: preferences?.getInt('appliedProfileId'),
    );
  }

  Future<void> removeKeys(List<String> keys) async {
    final preferences = await sharedPreferencesCompleter.future;
    for (final key in keys) {
      await preferences?.remove(key);
    }
  }

  Future<void> clearPreferences() async {
    final sharedPreferencesIns = await sharedPreferencesCompleter.future;
    await sharedPreferencesIns?.clear();
  }
}

final preferences = Preferences();
