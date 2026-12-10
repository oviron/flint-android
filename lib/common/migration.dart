import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';

/// The preferences version Flint writes. Every Flint release wrote at least
/// [oldestSupportedVersion]; anything older is FlClash data, not restored.
const preferencesVersion = 3;
const oldestSupportedVersion = 2;

/// Brings the stored config up to [preferencesVersion] and saves it if it was
/// older. A fresh install has no config and gets the defaults.
Future<Config> migrateStoredConfig(Map<String, Object?>? configMap) async {
  final oldVersion = await preferences.getVersion();
  final Config config;
  try {
    if (configMap != null && oldVersion < 3) migrateLegacyAccent(configMap);
    config = Config.realFromJson(configMap);
  } catch (e) {
    commonPrint.log('stored config does not parse: ${errorText(e)}');
    throw const DamagedLocalData();
  }
  if (oldVersion != preferencesVersion) {
    await preferences.saveConfig(config);
    await preferences.setVersion(preferencesVersion);
  }
  return config;
}

/// Whether a backup's config was written by a Flint release this one restores.
bool isSupportedBackupConfig(Map<String, Object?> configMap) {
  final version = configMap['version'];
  return version is int && version >= oldestSupportedVersion;
}

// Backups carry the preferences version they were written at.
void migrateBackupConfig(Map<String, Object?> configMap) {
  final version = configMap['version'];
  if (version is! int || version < 3) {
    migrateLegacyAccent(configMap);
  }
}

// The old default accent is indistinguishable from a deliberate choice, so it
// follows the new default; any other accent stays.
void migrateLegacyAccent(Map<String, Object?> configMap) {
  final theme = configMap['themeProps'];
  if (theme is! Map) return;
  if (theme['primaryColor'] == legacyDefaultPrimaryColor) {
    theme['primaryColor'] = defaultPrimaryColor;
  }
  final colors = theme['primaryColors'];
  if (colors is List && colors.contains(legacyDefaultPrimaryColor)) {
    theme['primaryColors'] = {
      for (final c in colors)
        if (c == legacyDefaultPrimaryColor) defaultPrimaryColor else c,
    }.toList();
  }
}
