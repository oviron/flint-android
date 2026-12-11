import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';

import 'error_text.dart';
import 'path.dart';
import 'print.dart';

// Files in the home dir the Android side writes and this side reads; their
// names are SharedFiles.kt's too. The snapshot accepted with config.yaml
// (PendingConfig.kt), and the mark that the core may run something else.
const acceptedSnapshotFileName = 'accepted.json';
const acceptedUnknownFileName = 'accepted.unknown';

// The apps the running tunnel was established with (Ext.kt).
const tunnelAppsFileName = 'tunnel-apps.json';

/// A profile's proxy picks, at the revision of its file.
typedef ProfilePicks = ({
  int? profileId,
  int? revision,
  Map<String, String> selectedMap,
});

/// What a start without the app runs with config.yaml, accepted with it as
/// one: the profile and its revision, its name and proxy picks, and the VPN
/// options with the profile's app set. The Android side keeps it with the
/// config in one transaction once the core takes the config, and reads it
/// whole; each version replaces the last, never patched.
@immutable
class AcceptedSnapshot {
  final int? profileId;
  final int? revision;
  final String profileName;
  final Map<String, String> selectedMap;
  final String testUrl;
  final VpnOptions? vpnOptions;

  const AcceptedSnapshot({
    required this.profileId,
    required this.revision,
    required this.profileName,
    required this.selectedMap,
    required this.testUrl,
    required this.vpnOptions,
  });

  factory AcceptedSnapshot.fromJson(Map<String, Object?> json) =>
      AcceptedSnapshot(
        profileId: (json['profileId'] as num?)?.toInt(),
        revision: (json['revision'] as num?)?.toInt(),
        profileName: json['profileName'] as String? ?? '',
        selectedMap: Map<String, String>.from(
          json['selectedMap'] as Map? ?? const {},
        ),
        testUrl: json['testUrl'] as String? ?? '',
        vpnOptions: switch (json['vpnOptions']) {
          final Map<String, Object?> options => VpnOptions.fromJson(options),
          _ => null,
        },
      );

  Map<String, Object?> toJson() => {
    'profileId': profileId,
    'revision': ?revision,
    'profileName': profileName,
    'selectedMap': selectedMap,
    'testUrl': testUrl,
    'vpnOptions': ?vpnOptions,
  };

  /// This snapshot with the app's VPN [options] and [testUrl] as they are
  /// now, for the config in place: the app set stays the one accepted with
  /// the config, and so does the port, unless the core took a new [port].
  /// [picks] are a profile's proxy picks as the core runs them now; they
  /// replace the snapshot's only when they are of its profile at its revision.
  /// [accessControl], read for its profile at its revision after a change
  /// of the mode, replaces the app set.
  AcceptedSnapshot withSettings({
    required VpnOptions options,
    required String testUrl,
    int? port,
    ProfilePicks? picks,
    AccessControlProps? accessControl,
  }) {
    final accepted = vpnOptions;
    final ours =
        picks != null &&
        picks.profileId == profileId &&
        picks.revision == revision;
    return AcceptedSnapshot(
      profileId: profileId,
      revision: revision,
      profileName: profileName,
      selectedMap: ours ? picks.selectedMap : selectedMap,
      testUrl: testUrl,
      vpnOptions: options.copyWith(
        accessControlProps:
            accessControl ??
            accepted?.accessControlProps ??
            options.accessControlProps,
        port: port ?? accepted?.port ?? options.port,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AcceptedSnapshot &&
      other.profileId == profileId &&
      other.revision == revision &&
      other.profileName == profileName &&
      const MapEquality<String, String>().equals(
        other.selectedMap,
        selectedMap,
      ) &&
      other.testUrl == testUrl &&
      other.vpnOptions == vpnOptions;

  @override
  int get hashCode => Object.hash(
    profileId,
    revision,
    profileName,
    const MapEquality<String, String>().hash(selectedMap),
    testUrl,
    vpnOptions,
  );
}

/// The snapshot accepted last in [homeDir]; null before any, or one that
/// does not read.
Future<AcceptedSnapshot?> readAcceptedSnapshot(String homeDir) async {
  final json = await _readJson(join(homeDir, acceptedSnapshotFileName));
  if (json is! Map<String, Object?>) return null;
  try {
    return AcceptedSnapshot.fromJson(json);
  } catch (e) {
    _unreadable('accepted snapshot', e);
    return null;
  }
}

/// The profile the core last took: the accepted snapshot's, null when none
/// was or what the core runs is not known (it never answered an apply).
Future<int?> readAppliedProfileId(String homeDir) async {
  if (await File(join(homeDir, acceptedUnknownFileName)).exists()) return null;
  return (await readAcceptedSnapshot(homeDir))?.profileId;
}

/// [readAppliedProfileId] of the app's home dir.
Future<int?> loadAppliedProfileId() async =>
    readAppliedProfileId(await appPath.homeDirPath);

/// The apps the running tunnel was established with; null when not written
/// or unreadable.
Future<AccessControlProps?> readTunnelApps(String homeDir) async {
  final json = await _readJson(join(homeDir, tunnelAppsFileName));
  if (json is! Map<String, Object?>) return null;
  try {
    return AccessControlProps.fromJson(json);
  } catch (e) {
    _unreadable('tunnel apps', e);
    return null;
  }
}

// Read as none, as if never written: worth a line, since what the app then
// decides (the profile the core runs, the apps a tunnel has) rests on it.
void _unreadable(String what, Object error) => commonPrint.log(
  '$what unreadable: ${errorText(error)}',
  logLevel: LogLevel.warning,
);

Future<Object?> _readJson(String path) async {
  try {
    return jsonDecode(await File(path).readAsString());
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
}
