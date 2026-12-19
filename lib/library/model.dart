const kLibMihomo = 'mihomo';
const kLibConcord = 'concord';

/// Orders wrapper versions such as `0.3.17`, `0.3.18-compat.1` and
/// `0.3.18-full.2`: by the main-line base, then a line build after the base
/// it is built on, then by line and build number.
int compareLibraryVersions(String a, String b) {
  final (baseA, lineA) = _splitLine(a);
  final (baseB, lineB) = _splitLine(b);
  final byBase = _compareDotted(baseA, baseB);
  if (byBase != 0) return byBase;
  if (lineA.isEmpty || lineB.isEmpty) {
    return (lineA.isEmpty ? 0 : 1) - (lineB.isEmpty ? 0 : 1);
  }
  return _compareDotted(lineA, lineB);
}

(String, String) _splitLine(String version) {
  final dash = version.indexOf('-');
  return dash < 0
      ? (version, '')
      : (version.substring(0, dash), version.substring(dash + 1));
}

int _compareDotted(String a, String b) {
  final pa = a.split('.');
  final pb = b.split('.');
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final na = int.tryParse(pa[i]);
    final nb = int.tryParse(pb[i]);
    final d = na != null && nb != null
        ? na.compareTo(nb)
        : pa[i].compareTo(pb[i]);
    if (d != 0) return d;
  }
  return pa.length.compareTo(pb.length);
}

String repoFor(String label) =>
    label == kLibConcord ? 'oviron/concord' : 'oviron/libmihomo-android';

// A wrapper release as advertised by its metadata.json GitHub release asset.
class LibraryRelease {
  final String label; // mihomo (the wrapper repo)
  final String version; // wrapper tag without leading v, e.g. "0.1.4"
  final String coreName;
  final String coreVersion; // bundled core, e.g. v1.19.26
  final int bridgeAbi;
  final List<String> abis;
  final String aarUrl;
  final String ascUrl;
  final String sigUrl;
  final String sha256;

  const LibraryRelease({
    required this.label,
    required this.version,
    required this.coreName,
    required this.coreVersion,
    required this.bridgeAbi,
    required this.abis,
    required this.aarUrl,
    required this.ascUrl,
    required this.sigUrl,
    required this.sha256,
  });

  bool compatibleWith({required int? expectedAbi, required String deviceAbi}) =>
      expectedAbi != null &&
      bridgeAbi == expectedAbi &&
      abis.contains(deviceAbi);
}

class InstalledLibrary {
  final String label;
  final String version;
  final String dir;
  final int sizeBytes;

  const InstalledLibrary({
    required this.label,
    required this.version,
    required this.dir,
    required this.sizeBytes,
  });

  factory InstalledLibrary.fromMap(Map<String, dynamic> m) => InstalledLibrary(
    label: m['label'] as String,
    version: m['version'] as String,
    dir: m['dir'] as String,
    sizeBytes: (m['sizeBytes'] as num?)?.toInt() ?? 0,
  );
}

// Where the core that answers JNI calls in :remote comes from (LoadedCore.kt).
enum RunningCoreSource { selected, bundled, unknown }

// A selected core :remote could not load: it dropped the selection and ran the
// APK copy. Kept until the user picks a core again or dismisses it.
class CoreLoadFailure {
  final String dir;
  final String reason;
  final DateTime? at;

  const CoreLoadFailure({required this.dir, required this.reason, this.at});

  factory CoreLoadFailure.fromMap(Map<String, dynamic> m) {
    final at = (m['at'] as num?)?.toInt();
    return CoreLoadFailure(
      dir: m['dir'] as String? ?? '',
      reason: m['reason'] as String? ?? '',
      at: at == null ? null : DateTime.fromMillisecondsSinceEpoch(at),
    );
  }

  String get version => libVersionFromDir(dir);
}

class RunningCore {
  final String label;
  final String? selectedDir; // dir the loader used; null = the APK copy
  final List<String>
  cores; // per mapped libclash.so: selected, bundled or a dir
  final CoreLoadFailure? loadFailure;

  const RunningCore({
    this.label = kLibMihomo,
    required this.selectedDir,
    required this.cores,
    this.loadFailure,
  });

  factory RunningCore.fromMap(Map<String, dynamic> m) {
    final failed = m['failed'];
    final rawLabel = m['label'] as String?;
    return RunningCore(
      label: rawLabel != null && rawLabel.isNotEmpty ? rawLabel : kLibMihomo,
      selectedDir: m['selected'] as String?,
      cores: (m['cores'] as List? ?? const []).map((e) => '$e').toList(),
      loadFailure: failed is Map
          ? CoreLoadFailure.fromMap(failed.cast<String, dynamic>())
          : null,
    );
  }

  // Two mapped copies mean the selected libclash.so has no DT_SONAME: it
  // loaded, but libmihomo-jni.so bound to the APK copy by name.
  RunningCoreSource get source {
    if (cores.contains('bundled')) return RunningCoreSource.bundled;
    if (cores.length == 1 && cores.single == 'selected') {
      return RunningCoreSource.selected;
    }
    return RunningCoreSource.unknown;
  }

  bool get selectionFailed =>
      selectedDir != null && source != RunningCoreSource.selected;
}

// filesDir/libs/<label>-v<version> → v<version>.
String libVersionFromDir(String dir) {
  final name = dir.split('/').last;
  final sep = name.indexOf('-v');
  return sep > 0 ? 'v${name.substring(sep + 2)}' : name;
}
