import 'package:flint/common/constant.dart';

const autoUpdateCheckInterval = Duration(hours: 24);
const canaryUpdateCheckInterval = Duration(hours: 1);
const autoUpdateRetryCooldown = Duration(minutes: 15);
const maxApkDownloadBytes = 200 * 1024 * 1024;

class AppRelease {
  final String version;
  final String tagName;
  final String htmlUrl;
  final String notes;
  final String assetName;
  final String downloadUrl;
  final int size;
  final String sha256;

  const AppRelease({
    required this.version,
    required this.tagName,
    required this.htmlUrl,
    required this.notes,
    required this.assetName,
    required this.downloadUrl,
    required this.size,
    required this.sha256,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'tagName': tagName,
    'htmlUrl': htmlUrl,
    'notes': notes,
    'assetName': assetName,
    'downloadUrl': downloadUrl,
    'size': size,
    'sha256': sha256,
  };

  static AppRelease? tryFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final version = json['version'];
    final tagName = json['tagName'];
    final htmlUrl = json['htmlUrl'];
    final notes = json['notes'];
    final assetName = json['assetName'];
    final downloadUrl = json['downloadUrl'];
    final size = json['size'];
    final sha256 = json['sha256'];
    if (version is! String ||
        tagName is! String ||
        htmlUrl is! String ||
        notes is! String ||
        assetName is! String ||
        downloadUrl is! String ||
        size is! int ||
        sha256 is! String ||
        !_isValidSha256(sha256)) {
      return null;
    }
    if (!isTrustedReleaseUrl(downloadUrl) || !isTrustedReleaseUrl(htmlUrl)) {
      return null;
    }
    return AppRelease(
      version: version,
      tagName: tagName,
      htmlUrl: htmlUrl,
      notes: notes,
      assetName: assetName,
      downloadUrl: downloadUrl,
      size: size,
      sha256: sha256.toLowerCase(),
    );
  }
}

enum UpdateStage { idle, checking, downloading, installing }

/// The release line an installed build follows. It is fixed by the package
/// the build was installed as: stable updates only to stable releases and
/// canary only to canary builds, so a channel never crosses into the other.
enum UpdateChannel {
  stable,
  canary;

  Duration get checkInterval => switch (this) {
    UpdateChannel.stable => autoUpdateCheckInterval,
    UpdateChannel.canary => canaryUpdateCheckInterval,
  };
}

/// The channel of the installed package, or `null` for builds that do not
/// update themselves (local `.dev` builds).
UpdateChannel? updateChannelFor(String installedPackage) =>
    switch (installedPackage) {
      packageName => UpdateChannel.stable,
      canaryPackageName => UpdateChannel.canary,
      _ => null,
    };

/// The Android version an API level is released as, for people to read.
String androidVersionName(int api) => switch (api) {
  21 => '5.0',
  22 => '5.1',
  23 => '6',
  24 => '7.0',
  25 => '7.1',
  26 => '8.0',
  27 => '8.1',
  28 => '9',
  29 => '10',
  30 => '11',
  31 => '12',
  32 => '12L',
  33 => '13',
  34 => '14',
  35 => '15',
  36 => '16',
  37 => '17',
  _ => 'API $api',
};

/// A release this device cannot install: it needs Android [minSdk] and the
/// device runs [deviceSdk]. Kept until a release of another version appears,
/// so the same one is not offered again.
class UpdateRefusal {
  final String version;
  final int minSdk;
  final int deviceSdk;

  const UpdateRefusal({
    required this.version,
    required this.minSdk,
    required this.deviceSdk,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'minSdk': minSdk,
    'deviceSdk': deviceSdk,
  };

  static UpdateRefusal? tryFromJson(Object? json) => switch (json) {
    {
      'version': final String version,
      'minSdk': final int minSdk,
      'deviceSdk': final int deviceSdk,
    } =>
      UpdateRefusal(version: version, minSdk: minSdk, deviceSdk: deviceSdk),
    _ => null,
  };

  /// What the installer said when it refused [version], or null when it
  /// refused for another reason.
  static UpdateRefusal? fromInstallError(
    String version,
    String code,
    Object? details,
  ) => code == 'needs_newer_android'
      ? switch (details) {
          {'minSdk': final int minSdk, 'deviceSdk': final int deviceSdk} =>
            UpdateRefusal(
              version: version,
              minSdk: minSdk,
              deviceSdk: deviceSdk,
            ),
          _ => null,
        }
      : null;
}

/// The release to offer after a check found [release] newer than the
/// installed one (null: none): not the one this device refused. The refusal
/// is kept until a release of another version is offered.
({AppRelease? offer, UpdateRefusal? refused}) offerAfterCheck(
  AppRelease? release,
  UpdateRefusal? refused,
) => release == null || release.version == refused?.version
    ? (offer: null, refused: refused)
    : (offer: release, refused: null);

class UpdateState {
  final bool enabled;
  final UpdateStage stage;
  final AppRelease? latest;
  final String? dismissedVersion;
  final DateTime? lastCheckedAt;
  final int downloadReceived;
  final int downloadTotal;
  final String? error;

  const UpdateState({
    required this.enabled,
    this.stage = UpdateStage.idle,
    this.latest,
    this.dismissedVersion,
    this.lastCheckedAt,
    this.downloadReceived = 0,
    this.downloadTotal = 0,
    this.error,
  });

  bool get isBusy => stage != UpdateStage.idle;

  bool get hasUpdate => enabled && latest != null;

  bool get showBanner =>
      enabled && latest != null && dismissedVersion != latest!.version;

  double? get downloadProgress {
    if (stage != UpdateStage.downloading || downloadTotal <= 0) return null;
    return (downloadReceived / downloadTotal).clamp(0.0, 1.0);
  }

  UpdateState copyWith({
    bool? enabled,
    UpdateStage? stage,
    AppRelease? latest,
    bool clearLatest = false,
    String? dismissedVersion,
    bool clearDismissed = false,
    DateTime? lastCheckedAt,
    int? downloadReceived,
    int? downloadTotal,
    String? error,
    bool clearError = false,
  }) {
    return UpdateState(
      enabled: enabled ?? this.enabled,
      stage: stage ?? this.stage,
      latest: clearLatest ? null : (latest ?? this.latest),
      dismissedVersion: clearDismissed
          ? null
          : (dismissedVersion ?? this.dismissedVersion),
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      downloadReceived: downloadReceived ?? this.downloadReceived,
      downloadTotal: downloadTotal ?? this.downloadTotal,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final _sha256HexRe = RegExp(r'^[0-9a-fA-F]{64}$');

bool _isValidSha256(String value) => _sha256HexRe.hasMatch(value);

String? parseSha256Digest(Object? raw) {
  if (raw is! String) return null;
  const prefix = 'sha256:';
  if (!raw.startsWith(prefix)) return null;
  final hex = raw.substring(prefix.length).trim();
  return _isValidSha256(hex) ? hex.toLowerCase() : null;
}

bool isTrustedReleaseUrl(String rawUrl) {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return false;
  }
  final host = uri.host.toLowerCase();
  return host == 'github.com' ||
      host == 'api.github.com' ||
      (host.endsWith('.githubusercontent.com') &&
          host.length > '.githubusercontent.com'.length &&
          !host.startsWith('.'));
}

/// Parses a GitHub `/releases/latest` JSON payload into an [AppRelease]
/// matching the first compatible ABI in [supportedAbis].
AppRelease? parseLatestRelease(
  Map<String, dynamic> json, {
  required List<String> supportedAbis,
  String repo = repository,
}) {
  if (json['draft'] == true || json['prerelease'] == true) return null;
  final tag = json['tag_name'];
  if (tag is! String || !tag.startsWith('v')) return null;
  return _releaseFor(
    json,
    tag: tag,
    version: tag.substring(1),
    supportedAbis: supportedAbis,
    repo: repo,
  );
}

Map<String, Map<String, dynamic>> _assetsByName(Map<String, dynamic> json) {
  final rawAssets = json['assets'];
  if (rawAssets is! List) return const {};
  final assetsByName = <String, Map<String, dynamic>>{};
  for (final item in rawAssets) {
    if (item is! Map) continue;
    final map = item.cast<String, dynamic>();
    final name = map['name'];
    if (name is String) assetsByName[name] = map;
  }
  return assetsByName;
}

// The APK of [version] for the first ABI of [supportedAbis] that the release
// carries, with every check the installer relies on: trusted URL, size cap
// and GitHub's SHA-256 digest.
AppRelease? _releaseFor(
  Map<String, dynamic> json, {
  required String tag,
  required String version,
  required List<String> supportedAbis,
  required String repo,
}) {
  if (_parseSemVer(version) == null) return null;
  final assetsByName = _assetsByName(json);

  Map<String, dynamic>? matched;
  String? matchedName;
  for (final abi in supportedAbis) {
    final candidate = 'Flint-$version-android-$abi.apk';
    final asset = assetsByName[candidate];
    if (asset != null) {
      matched = asset;
      matchedName = candidate;
      break;
    }
  }
  if (matched == null || matchedName == null) return null;

  final downloadUrl = matched['browser_download_url'];
  if (downloadUrl is! String || !isTrustedReleaseUrl(downloadUrl)) return null;

  final rawSize = matched['size'];
  final size = rawSize is num ? rawSize.toInt() : 0;
  if (size < 0 || size > maxApkDownloadBytes) return null;

  final digest = parseSha256Digest(matched['digest']);
  if (digest == null) return null;

  final rawHtmlUrl = json['html_url'];
  final htmlUrl = rawHtmlUrl is String && isTrustedReleaseUrl(rawHtmlUrl)
      ? rawHtmlUrl
      : 'https://github.com/$repo/releases/tag/$tag';

  final body = json['body'];
  return AppRelease(
    version: version,
    tagName: tag,
    htmlUrl: htmlUrl,
    notes: body is String ? body.trim() : '',
    assetName: matchedName,
    downloadUrl: downloadUrl,
    size: size,
    sha256: digest,
  );
}

final _canaryTagRe = RegExp(r'^canary-([1-9][0-9]{0,8})$');
final _canaryVersionRe = RegExp(r'^\d+\.\d+\.\d+-canary\.([1-9][0-9]{0,8})$');

/// The canary build number `N` of a canary version name `X.Y.Z-canary.N`.
int? canaryBuildNumber(String version) {
  final match = _canaryVersionRe.firstMatch(version.split('+').first);
  return match == null ? null : int.parse(match.group(1)!);
}

/// Picks the newest canary build from a GitHub `/releases` page: published
/// prereleases tagged `canary-<N>` whose APK for one of [supportedAbis] is
/// named `Flint-<X.Y.Z>-canary.<N>-android-<abi>.apk`. The highest `N` wins,
/// whatever order the API lists the releases in.
AppRelease? parseLatestCanaryRelease(
  List<dynamic> releases, {
  required List<String> supportedAbis,
  String repo = repository,
}) {
  AppRelease? best;
  var bestNumber = 0;
  for (final item in releases) {
    if (item is! Map) continue;
    final json = item.cast<String, dynamic>();
    if (json['draft'] == true || json['prerelease'] != true) continue;
    final tag = json['tag_name'];
    if (tag is! String) continue;
    final tagMatch = _canaryTagRe.firstMatch(tag);
    if (tagMatch == null) continue;
    final number = int.parse(tagMatch.group(1)!);
    if (number <= bestNumber) continue;
    final assetVersions = _assetsByName(json).keys
        .map((name) => _canaryAssetRe.firstMatch(name)?.group(1))
        .whereType<String>()
        .where((version) => canaryBuildNumber(version) == number)
        .toSet();
    // One build carries one version name; anything else is not ours.
    if (assetVersions.length != 1) continue;
    final release = _releaseFor(
      json,
      tag: tag,
      version: assetVersions.single,
      supportedAbis: supportedAbis,
      repo: repo,
    );
    if (release == null) continue;
    best = release;
    bestNumber = number;
  }
  return best;
}

final _canaryAssetRe = RegExp(
  r'^Flint-(\d+\.\d+\.\d+-canary\.[1-9][0-9]{0,8})-android-[a-z0-9_-]+\.apk$',
);

/// Reports whether [candidate] should replace the installed [current]
/// version on [channel]. Canary builds are ordered by their build number
/// alone, so a canary cut from an older branch still replaces a newer one.
bool isNewerOnChannel(UpdateChannel channel, String candidate, String current) {
  switch (channel) {
    case UpdateChannel.stable:
      return canaryBuildNumber(candidate) == null &&
          isNewerVersion(candidate, current);
    case UpdateChannel.canary:
      final a = canaryBuildNumber(candidate);
      final b = canaryBuildNumber(current);
      return a != null && b != null && a > b;
  }
}

/// Pure schedule check for automatic background update lookups.
bool shouldAutoCheckUpdate({
  required bool enabled,
  required bool autoCheck,
  required DateTime? lastCheckedAt,
  required DateTime? lastAttemptAt,
  required DateTime now,
  Duration interval = autoUpdateCheckInterval,
}) {
  if (!enabled || !autoCheck) return false;
  if (lastCheckedAt != null && now.difference(lastCheckedAt) < interval) {
    return false;
  }
  if (lastAttemptAt != null &&
      now.difference(lastAttemptAt) < autoUpdateRetryCooldown) {
    return false;
  }
  return true;
}

/// Reports whether Semantic Version [candidate] is newer than [current].
/// Matches desktop Flint's `update.Newer`: a release comes after its
/// pre-release (e.g. `0.2.0` > `0.2.0-rc1`).
bool isNewerVersion(String candidate, String current) {
  final a = _parseSemVer(candidate);
  final b = _parseSemVer(current);
  if (a == null || b == null) return false;
  for (var i = 0; i < 3; i++) {
    if (a.core[i] != b.core[i]) return a.core[i] > b.core[i];
  }
  if (a.pre == b.pre) return false;
  if (a.pre.isEmpty) return true;
  if (b.pre.isEmpty) return false;
  return _comparePre(a.pre, b.pre) > 0;
}

class _SemVer {
  final List<int> core;
  final String pre;

  const _SemVer(this.core, this.pre);
}

_SemVer? _parseSemVer(String raw) {
  final withoutBuild = raw.split('+').first;
  final dash = withoutBuild.indexOf('-');
  final coreStr = dash < 0 ? withoutBuild : withoutBuild.substring(0, dash);
  final pre = dash < 0 ? '' : withoutBuild.substring(dash + 1);
  if (dash >= 0 && pre.isEmpty) return null;

  final parts = coreStr.split('.');
  if (parts.length != 3) return null;
  final nums = <int>[];
  for (final part in parts) {
    if (part.isEmpty || (part.length > 1 && part.startsWith('0'))) return null;
    final value = int.tryParse(part);
    if (value == null || value < 0) return null;
    nums.add(value);
  }
  return _SemVer(nums, pre);
}

int _comparePre(String a, String b) {
  final x = a.split('.');
  final y = b.split('.');
  final len = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < len; i++) {
    final m = int.tryParse(x[i]);
    final n = int.tryParse(y[i]);
    if (m != null && n != null) {
      if (m != n) return m.compareTo(n);
    } else if (m != null) {
      return -1;
    } else if (n != null) {
      return 1;
    } else {
      final cmp = x[i].compareTo(y[i]);
      if (cmp != 0) return cmp;
    }
  }
  return x.length.compareTo(y.length);
}
