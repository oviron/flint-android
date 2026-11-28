import 'package:flint/common/constant.dart';

const autoUpdateCheckInterval = Duration(hours: 24);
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
  final version = tag.substring(1);
  if (_parseSemVer(version) == null) return null;

  final rawAssets = json['assets'];
  if (rawAssets is! List) return null;
  final assetsByName = <String, Map<String, dynamic>>{};
  for (final item in rawAssets) {
    if (item is! Map) continue;
    final map = item.cast<String, dynamic>();
    final name = map['name'];
    if (name is String) assetsByName[name] = map;
  }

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

/// Pure schedule check for automatic background update lookups.
bool shouldAutoCheckUpdate({
  required bool enabled,
  required bool autoCheck,
  required DateTime? lastCheckedAt,
  required DateTime? lastAttemptAt,
  required DateTime now,
}) {
  if (!enabled || !autoCheck) return false;
  if (lastCheckedAt != null &&
      now.difference(lastCheckedAt) < autoUpdateCheckInterval) {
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
