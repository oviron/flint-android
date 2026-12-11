import 'dart:convert';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';

/// The preferences version Flint writes. Every Flint release wrote at least
/// [oldestSupportedVersion]; anything older is FlClash data, not restored.
const preferencesVersion = 5;
const oldestSupportedVersion = 2;

/// The first version whose profiles from a pasted link let every app into
/// the tunnel; older ones are repaired (`repairQuickStartTunnels`).
const quickStartTunnelVersion = 5;

/// Brings the stored config up to [preferencesVersion] and saves it if it was
/// older. A fresh install has no config and gets the defaults. Data kept
/// outside the config moves first ([seedAccepted] before version 4,
/// [repairProfiles] before [quickStartTunnelVersion]), so a step that fails
/// is tried again at the next launch.
Future<Config> migrateStoredConfig(
  Map<String, Object?>? configMap, {
  Future<void> Function()? seedAccepted,
  Future<bool> Function()? repairProfiles,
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
      // What runs with config.yaml now is the accepted snapshot: the first
      // one comes from what older builds kept here, before it goes.
      await seedAccepted?.call();
      // What the Android side wrote among these preferences now lives in
      // files of its own (accepted.dart).
      await preferences.removeKeys(const [
        'appliedProfileId',
        'tunnelAccessControl',
      ]);
    }
    // A profile the repair could not read, or a repair that fails whole,
    // is left for the next launch, which tries it again; this one goes on.
    var repaired = true;
    if (oldVersion < quickStartTunnelVersion) {
      try {
        repaired = await repairProfiles?.call() ?? true;
      } catch (e) {
        repaired = false;
        commonPrint.log(
          'quick start repair failed: ${errorText(e)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    // Saved again without the fields the models no longer have, such as
    // the global app filter (vpnProps.accessControlProps).
    await preferences.saveConfig(config);
    if (repaired) await preferences.setVersion(preferencesVersion);
  }
  return config;
}

/// The first accepted snapshot of an install that older builds ran: the
/// shared state they saved ([sharedState], JSON) for the profile the Android
/// side recorded as applied ([appliedProfileId]), at its revision now
/// ([revisionOf]). Null when they saved no VPN options: nothing ran then.
AcceptedSnapshot? legacyAcceptedSnapshot({
  required String? sharedState,
  required int? appliedProfileId,
  required int? Function(int profileId) revisionOf,
}) {
  final SharedState state;
  try {
    final json = sharedState == null ? null : jsonDecode(sharedState);
    if (json is! Map<String, Object?>) return null;
    state = SharedState.fromJson(json);
  } catch (e) {
    commonPrint.log(
      'legacy shared state unreadable: ${errorText(e)}',
      logLevel: LogLevel.warning,
    );
    return null;
  }
  final options = state.vpnOptions;
  if (options == null) return null;
  return AcceptedSnapshot(
    profileId: appliedProfileId,
    revision: appliedProfileId == null ? null : revisionOf(appliedProfileId),
    profileName: state.currentProfileName,
    selectedMap: state.setupParams?.selectedMap ?? const {},
    testUrl: state.setupParams?.testUrl ?? '',
    vpnOptions: options,
  );
}

/// A profile's own app set, which databases before schema v13 kept in the
/// profile's row (now LegacyAccessControls).
typedef StoredAccessControl = ({int profileId, AccessControlProps acl});

/// Moves each stored app set into its profile file, where the app scope is
/// read from now (`tun.include-package` or `exclude-package`), and then
/// clears it ([clear], with [edited] when the file changed). A set that was
/// on won over the file's lists, so it replaces them; one that was off chose
/// nothing and is only cleared; one whose file is missing stays for a later
/// try. One whose file does not read or take its apps is logged and kept
/// for the next launch with [passByFailures], and stops the move without.
/// [writeProfile] puts the file on disk whole before it returns, so a
/// crash at any point leaves the set to move again, and moving it again
/// writes the same file. The global app filter never chose the tunnel's
/// apps, only their sort and filters on screen, so nothing of it moves.
Future<void> moveStoredAccessControl(
  List<StoredAccessControl> stored, {
  required Future<String?> Function(int profileId) readProfile,
  required Future<void> Function(int profileId, String yaml) writeProfile,
  required Future<void> Function(int profileId, {required bool edited}) clear,
  bool passByFailures = false,
}) async {
  for (final (:profileId, :acl) in stored) {
    if (!acl.enable) {
      await clear(profileId, edited: false);
      continue;
    }
    // With [passByFailures] (a launch), one profile that does not read or
    // take its apps never stops it: its set stays, and the next launch tries
    // it again. Elsewhere (a restore) it stops the move, as nothing would
    // try it again there.
    try {
      final yaml = await readProfile(profileId);
      if (yaml == null) continue;
      await writeProfile(profileId, profileYamlWithApps(yaml, acl));
    } on Exception catch (e) {
      if (!passByFailures) rethrow;
      commonPrint.log(
        'app set of profile $profileId not moved: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      continue;
    }
    await clear(profileId, edited: true);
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
// follows the new default; any other accent stays. Installs and backups of
// v0.2.8 and older (preferences version 2) still need it: it can go once
// neither is restored or upgraded any more.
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
