import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

/// The preferences version Flint writes. Every Flint release wrote at least
/// [oldestSupportedVersion]; anything older is FlClash data, not restored.
const preferencesVersion = 4;
const oldestSupportedVersion = 2;

/// Brings the stored config up to [preferencesVersion] and saves it if it was
/// older. A fresh install has no config and gets the defaults. Data kept
/// outside the config moves first ([moveAccessControl] before version 4), so
/// a move that fails is tried again at the next launch.
Future<Config> migrateStoredConfig(
  Map<String, Object?>? configMap, {
  Future<void> Function()? moveAccessControl,
}) async {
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
    if (oldVersion < 4) {
      await moveAccessControl?.call();
      // What the Android side wrote among these preferences now lives in
      // files of its own (accepted.dart).
      await preferences.removeKeys(const [
        'appliedProfileId',
        'tunnelAccessControl',
      ]);
    }
    // Saved again without the fields the models no longer have, such as
    // the global app filter (vpnProps.accessControlProps).
    await preferences.saveConfig(config);
    await preferences.setVersion(preferencesVersion);
  }
  return config;
}

/// A profile's own app set, which builds before version 4 kept in the
/// database apart from the profile file.
typedef StoredAccessControl = ({int profileId, AccessControlProps acl});

/// Moves each stored app set into its profile file, where the app scope is
/// read from now (`tun.include-package` or `exclude-package`), and clears
/// it. A set that was on won over the file's lists, so it replaces them; one
/// that was off chose nothing and is only cleared. The global app filter
/// never chose the tunnel's apps, only their sort and filters on screen, so
/// nothing of it moves.
Future<void> moveStoredAccessControl(
  List<StoredAccessControl> stored, {
  required Future<String?> Function(int profileId) readProfile,
  required Future<void> Function(int profileId, String yaml) writeProfile,
  required Future<void> Function(int profileId) clear,
}) async {
  for (final (:profileId, :acl) in stored) {
    if (acl.enable) {
      final yaml = await readProfile(profileId);
      if (yaml != null) {
        await writeProfile(profileId, profileYamlWithApps(yaml, acl));
      }
    }
    await clear(profileId);
  }
}

/// [yaml] with the tunnel's apps of an enabled [acl] as its tun package
/// lists. An empty whitelist keeps Flint alone in the tunnel, as the VPN
/// service built it; an empty blacklist names no key, so every app goes in.
String profileYamlWithApps(String yaml, AccessControlProps acl) {
  final (include, exclude) = switch (acl.mode) {
    AccessControlMode.acceptSelected => (
      acl.acceptList.isEmpty ? [runningPackageName] : acl.acceptList,
      const <String>[],
    ),
    AccessControlMode.rejectSelected => (const <String>[], acl.rejectList),
  };
  final included = ProfileRulesDocument(yaml).withIncludedPackages(include);
  return ProfileRulesDocument(included).withExcludedPackages(exclude);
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
