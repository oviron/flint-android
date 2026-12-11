import 'dart:convert';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/quickstart_repair.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:path/path.dart';

/// The preferences version Flint writes. Every Flint release wrote at least
/// [oldestSupportedVersion]; anything older is FlClash data, not restored.
const preferencesVersion = 5;
const oldestSupportedVersion = 2;

/// The first version whose profiles from a pasted link let every app into
/// the tunnel; older ones are repaired (`repairQuickStartTunnels`).
const quickStartTunnelVersion = 5;

/// The profile rows and files a migration brings up to this release: an
/// install's, or those of an archive staged for a restore.
class MigratedProfiles {
  final ProfilesDao rows;

  /// Where the file of a profile is.
  final Future<String> Function(int profileId) filePath;

  /// Puts [text] at [path] whole, never half written.
  final Future<void> Function(String path, String text) writeFile;

  /// Puts written files and their directory entries on disk, for an
  /// install that a power loss must not take them from.
  final Future<void> Function(List<String> paths)? sync;

  const MigratedProfiles({
    required this.rows,
    required this.filePath,
    this.writeFile = _writeWhole,
    this.sync,
  });
}

Future<void> _writeWhole(String path, String text) =>
    File(path).writeAtomically(text);

/// An app set of an archive that does not move into its profile file
/// ([migrateArchive]): what the file or the move threw is [cause].
class AppSetNotMoved implements Exception {
  final int profileId;
  final Object cause;

  const AppSetNotMoved(this.profileId, this.cause);

  @override
  String toString() =>
      'the app set of profile $profileId does not move into its file: '
      '${errorText(cause)}';
}

/// A pasted link's profile of an archive that the Quick Start repair could
/// not read ([migrateArchive]); the repair logged which, and why.
class QuickStartNotRepaired implements Exception {
  const QuickStartNotRepaired();

  @override
  String toString() =>
      "a pasted link's profile could not be read for its Quick Start repair";
}

/// The launch: brings the install's stored config and its profiles up to
/// [preferencesVersion], and saves the config if it was older. A fresh
/// install has no config and gets the defaults. Data kept outside the
/// config moves first ([seedAccepted] before version 4). A step that fails
/// is skipped and tried again at the next launch, which must not stop on
/// data it can leave: an app set that does not move stays, and a profile
/// the Quick Start repair could not read keeps the version back.
Future<Config> migrateInstall(
  Map<String, Object?>? configMap, {
  required MigratedProfiles profiles,
  Future<void> Function()? seedAccepted,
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
  final upgraded = oldVersion != preferencesVersion;
  if (upgraded && oldVersion < 4) {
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
  await _moveAppSets(
    profiles,
    onUnmoved: (profileId, error) => commonPrint.log(
      'app set of profile $profileId not moved: ${errorText(error)}',
      logLevel: LogLevel.warning,
    ),
  );
  var repaired = true;
  if (upgraded && oldVersion < quickStartTunnelVersion) {
    try {
      repaired = await _repairQuickStart(profiles);
    } catch (e) {
      repaired = false;
      commonPrint.log(
        'quick start repair failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
  }
  if (upgraded) {
    // Saved again without the fields the models no longer have, such as
    // the global app filter (vpnProps.accessControlProps).
    await preferences.saveConfig(config);
    if (repaired) await preferences.setVersion(preferencesVersion);
  }
  return config;
}

/// The archive: brings the profiles of an archive staged for a restore,
/// written at preferences [version], up to this release, before the
/// commit puts them in place. What a launch would leave for the next one
/// refuses the archive here, as nothing tries it again after the commit:
/// an app set that does not move ([AppSetNotMoved]), whose set the staged
/// rows would lose, and a pasted link's profile the repair could not read
/// ([QuickStartNotRepaired]), which the commit marks edited and so out of
/// any repair. A repair that fails fails the restore.
Future<void> migrateArchive(
  MigratedProfiles profiles, {
  required int version,
}) async {
  await _moveAppSets(
    profiles,
    onUnmoved: (profileId, error) => throw AppSetNotMoved(profileId, error),
  );
  if (version < quickStartTunnelVersion && !await _repairQuickStart(profiles)) {
    throw const QuickStartNotRepaired();
  }
}

// Both entries move the app sets first: a profile moved from its set reads
// as edited, so the Quick Start repair after it leaves the apps the person
// chose.

/// Moves every app set a database before schema v13 kept into its file
/// ([moveStoredAccessControl]); [onUnmoved] says what one that does not
/// move does.
Future<void> _moveAppSets(
  MigratedProfiles profiles, {
  required void Function(int profileId, Object error) onUnmoved,
}) async {
  for (final stored in await profiles.rows.storedAccessControl()) {
    try {
      await moveStoredAccessControl(
        stored,
        readProfile: (id) async {
          final file = File(await profiles.filePath(id));
          return await file.exists() ? file.readAsString() : null;
        },
        writeProfile: (id, yaml) async {
          final path = await profiles.filePath(id);
          await profiles.writeFile(path, yaml);
          await profiles.sync?.call([path, dirname(path)]);
        },
        clear: (id, {required edited}) => profiles.rows.clearAccessControl(
          id,
          editedAt: edited ? DateTime.now() : null,
        ),
      );
    } on Exception catch (e) {
      onUnmoved(stored.profileId, e);
    }
  }
}

/// [repairQuickStartTunnels] over [profiles]: false while it left a
/// profile it could not read.
Future<bool> _repairQuickStart(MigratedProfiles profiles) =>
    repairQuickStartTunnels(
      profiles.rows,
      profilePath: profiles.filePath,
      sync: profiles.sync,
    );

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

/// Moves a stored app set into its profile file, where the app scope is
/// read from now (`tun.include-package` or `exclude-package`), and then
/// clears it ([clear], with [edited] when the file changed). A set that was
/// on won over the file's lists, so it replaces them; one that was off chose
/// nothing and is only cleared; one whose file is missing stays for a later
/// try. One whose file does not read or take its apps throws, its set kept.
/// [writeProfile] puts the file on disk whole before it returns, so a
/// crash at any point leaves the set to move again, and moving it again
/// writes the same file. The global app filter never chose the tunnel's
/// apps, only their sort and filters on screen, so nothing of it moves.
Future<void> moveStoredAccessControl(
  StoredAccessControl stored, {
  required Future<String?> Function(int profileId) readProfile,
  required Future<void> Function(int profileId, String yaml) writeProfile,
  required Future<void> Function(int profileId, {required bool edited}) clear,
}) async {
  final (:profileId, :acl) = stored;
  if (!acl.enable) return clear(profileId, edited: false);
  final yaml = await readProfile(profileId);
  if (yaml == null) return;
  await writeProfile(profileId, profileYamlWithApps(yaml, acl));
  await clear(profileId, edited: true);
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
