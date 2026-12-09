// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart';
import 'package:yaml/yaml.dart';

// Pre-fetch libraries with SHA-256 + GPG + hybrid Ed25519/ML-DSA-65 verification,
// then hand off to Gradle. The Gradle download tasks are SHA-pinned too; this
// script's pre-fetch is the signature defense-in-depth layer Gradle alone cannot
// provide.

// The app ships the same keys to check downloaded cores: one copy, in its
// assets, and the signer it pins in its installer.
const _aarInstallerPath =
    'android/app/src/main/kotlin/io/github/oviron/flint/AarInstaller.kt';
const _signerPubKeyPath = 'android/app/src/main/assets/oviron-signing.pub.asc';
const _hybridPubKeyPath =
    'android/app/src/main/assets/oviron-signing-hybrid.pub';

const _libmihomoVersion = '0.3.16';
const _libmihomoSha256 =
    '3091b1f99550e7a3a5110786573956fd7b61e9e8b9bacf42f30d281be3f4e089';
// The app's own BouncyCastle is in android/gradle/libs.versions.toml; keep both
// on one version.
const _bcprovJar = 'bcprov-jdk18on-1.87.jar';
const _bcprovUrl =
    'https://repo1.maven.org/maven2/org/bouncycastle/bcprov-jdk18on/1.87/$_bcprovJar';
const _bcprovSha256 =
    '12d2d3dd82a9ec15e92ec7c7943ee64f6097c6dc12c07e984f1693b77565b9aa';

class _PinnedAar {
  final String label;
  final String version;
  final String sha256;
  final String releaseRepo;
  final String moduleBuildLibsDir;

  _PinnedAar({
    required this.label,
    required this.version,
    required this.sha256,
    required this.releaseRepo,
    required this.moduleBuildLibsDir,
  });

  String get fileName => 'lib$label-android-v$version.aar';
  String get url =>
      'https://github.com/$releaseRepo/releases/download/v$version/$fileName';
}

enum Arch { amd64, arm64, arm }

class BuildItem {
  final Arch arch;
  final String flutterTarget;

  const BuildItem({required this.arch, required this.flutterTarget});
}

class Build {
  static const List<BuildItem> androidItems = [
    BuildItem(arch: Arch.arm, flutterTarget: 'android-arm'),
    BuildItem(arch: Arch.arm64, flutterTarget: 'android-arm64'),
    BuildItem(arch: Arch.amd64, flutterTarget: 'android-x64'),
  ];

  static String get distPath => join(current, 'dist');

  static final List<_PinnedAar> _aars = [
    _PinnedAar(
      label: 'mihomo',
      version: _libmihomoVersion,
      sha256: _libmihomoSha256,
      releaseRepo: 'oviron/libmihomo-android',
      moduleBuildLibsDir: 'android/core/libs',
    ),
  ];

  static Future<void> exec(
    List<String> executable, {
    String? name,
    Map<String, String>? environment,
    String? workingDirectory,
    bool runInShell = true,
  }) async {
    if (name != null) print('run $name');
    print('exec: ${executable.join(' ')}');
    final process = await Process.start(
      executable[0],
      executable.sublist(1),
      environment: environment,
      workingDirectory: workingDirectory,
      runInShell: runInShell,
    );
    process.stdout.listen((data) => stdout.write(utf8.decode(data)));
    process.stderr.listen((data) => stderr.write(utf8.decode(data)));
    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      throw '${name ?? executable.first} failed (exit $exitCode)';
    }
  }

  static Future<void> fetchAars() async {
    // Read before any download, so a broken pin never costs a good file.
    final signer = _signerFpr();
    for (final aar in _aars) {
      await _fetchAar(aar, signer);
    }
  }

  static Future<void> _fetchAar(_PinnedAar pinned, String signer) async {
    final libsDir = Directory(join(current, pinned.moduleBuildLibsDir));
    libsDir.createSync(recursive: true);

    // Gradle uses fileTree("libs") { include("lib<label>-android-v*.aar") } —
    // setup.dart is the single source of version truth. Sweep any stale .aar
    // (and its .asc / .sig) so a downgrade or version change can't leave two
    // .aars matching the include glob and double-linking in the APK.
    for (final f in libsDir.listSync()) {
      final name = f.uri.pathSegments.last;
      if (f is File &&
          name.startsWith('lib${pinned.label}-android-v') &&
          (name.endsWith('.aar') ||
              name.endsWith('.aar.asc') ||
              name.endsWith('.aar.sig')) &&
          name != pinned.fileName &&
          name != '${pinned.fileName}.asc' &&
          name != '${pinned.fileName}.sig') {
        f.deleteSync();
        print('removed stale ${f.path}');
      }
    }

    final target = File(join(libsDir.path, pinned.fileName));
    final cached =
        target.existsSync() && await _verifySha256(target, pinned.sha256);
    if (!cached) {
      print('fetching ${pinned.url}');
      await _download(pinned.url, target);
      if (!await _verifySha256(target, pinned.sha256)) {
        final actual = await sha256Hex(target);
        await target.delete();
        throw 'lib${pinned.label} SHA-256 mismatch: '
            'expected ${pinned.sha256}, got $actual';
      }
    } else {
      print('lib${pinned.label} v${pinned.version} cached, SHA-256 OK');
    }

    final asc = File('${target.path}.asc');
    if (!asc.existsSync()) {
      print('fetching ${pinned.url}.asc');
      await _download('${pinned.url}.asc', asc);
    }
    try {
      await _verifyGpg(target, asc, signer);
    } catch (_) {
      // Stale or corrupt .asc would otherwise loop forever — drop it so the
      // next run re-downloads. Re-throw to surface the failure to the caller.
      if (asc.existsSync()) await asc.delete();
      rethrow;
    }

    final sig = File('${target.path}.sig');
    if (!sig.existsSync()) {
      print('fetching ${pinned.url}.sig');
      await _download('${pinned.url}.sig', sig);
    }
    try {
      await _verifyHybridSig(target, sig);
    } catch (_) {
      if (sig.existsSync()) await sig.delete();
      rethrow;
    }
  }

  static Future<bool> _verifySha256(File f, String expected) async {
    final actual = await sha256Hex(f);
    return actual.toLowerCase() == expected.toLowerCase();
  }

  static Future<String> sha256Hex(File f) async {
    return sha256.convert(await f.readAsBytes()).toString();
  }

  // The fingerprint AarInstaller.SIGNER_FPR pins: its one declaration,
  // comments aside.
  static String _signerFpr() {
    final installer = File(join(current, _aarInstallerPath));
    final code = installer.readAsStringSync().replaceAll(
      RegExp(r'/\*.*?\*/|//[^\n]*', dotAll: true),
      '',
    );
    final pins = RegExp(
      r'\bconst\s+val\s+SIGNER_FPR\s*=\s*"([0-9A-F]{40})"',
    ).allMatches(code).toList();
    if (pins.length != 1) {
      throw 'expected one `const val SIGNER_FPR = "<40 hex digits>"` in '
          '${installer.path}, found ${pins.length}';
    }
    return pins.single.group(1)!;
  }

  static Future<void> _verifyGpg(File aar, File asc, String signer) async {
    final pubKey = File(join(current, _signerPubKeyPath));
    if (!pubKey.existsSync()) {
      throw 'pinned signer pubkey missing: ${pubKey.path}';
    }
    final gpgHome = await Directory.systemTemp.createTemp('flint-gpg-');
    try {
      final env = {'GNUPGHOME': gpgHome.path};
      final import = await Process.run('gpg', [
        '--batch',
        '--quiet',
        '--import',
        pubKey.path,
      ], environment: env);
      if (import.exitCode != 0) {
        throw 'gpg --import failed: ${import.stderr}';
      }

      final verify = await Process.run('gpg', [
        '--batch',
        '--status-fd',
        '1',
        '--no-tty',
        '--verify',
        asc.path,
        aar.path,
      ], environment: env);
      final status = '${verify.stdout}\n${verify.stderr}';
      if (verify.exitCode != 0 ||
          !status.contains('GOODSIG') ||
          !status.contains(signer)) {
        throw 'GPG verification failed for ${aar.path}:\n$status';
      }
      print('  GPG signature verified by $signer');
    } finally {
      await gpgHome.delete(recursive: true);
    }
  }

  static Future<void> _verifyHybridSig(File aar, File sigFile) async {
    final pubFile = File(join(current, _hybridPubKeyPath));
    if (!pubFile.existsSync()) {
      throw 'pinned hybrid pubkey missing: ${pubFile.path}';
    }
    final pub = _parseHybridLines(
      await pubFile.readAsLines(),
      requireVersion: false,
      label: pubFile.path,
    );
    final sig = _parseHybridLines(
      await sigFile.readAsLines(),
      requireVersion: true,
      label: sigFile.path,
    );
    final ok = await Ed25519().verify(
      await aar.readAsBytes(),
      signature: Signature(
        sig.ed25519,
        publicKey: SimplePublicKey(pub.ed25519, type: KeyPairType.ed25519),
      ),
    );
    if (!ok) {
      throw 'Hybrid Ed25519 signature verification failed for ${aar.path}';
    }

    final bcJar = await _findOrFetchBcprovJar();
    final javaRes = await Process.run('java', [
      '-cp',
      bcJar,
      join(current, 'scripts', 'VerifyHybridSig.java'),
      pubFile.path,
      aar.path,
      sigFile.path,
    ]);
    if (javaRes.exitCode != 0) {
      throw 'Hybrid Ed25519 + ML-DSA-65 verification failed for ${aar.path}:\n'
          '${javaRes.stdout}\n${javaRes.stderr}';
    }
    print('  Hybrid .aar.sig verified (Ed25519 + ML-DSA-65)');
  }

  static Future<String> _findOrFetchBcprovJar() async {
    final cachedTool = File(join(current, '.dart_tool', _bcprovJar));
    if (cachedTool.existsSync() &&
        await _verifySha256(cachedTool, _bcprovSha256)) {
      return cachedTool.path;
    }

    final gradleHome =
        Platform.environment['GRADLE_USER_HOME'] ??
        join(Platform.environment['HOME'] ?? '', '.gradle');
    final cachesDir = Directory(join(gradleHome, 'caches'));
    if (cachesDir.existsSync()) {
      for (final entity in cachesDir.listSync(recursive: true)) {
        if (entity is File &&
            entity.uri.pathSegments.last == _bcprovJar &&
            await _verifySha256(entity, _bcprovSha256)) {
          return entity.path;
        }
      }
    }

    print('fetching $_bcprovUrl');
    await _download(_bcprovUrl, cachedTool);
    if (!await _verifySha256(cachedTool, _bcprovSha256)) {
      final actual = await Build.sha256Hex(cachedTool);
      await cachedTool.delete();
      throw '$_bcprovJar SHA-256 mismatch: '
          'expected $_bcprovSha256, got $actual';
    }
    return cachedTool.path;
  }

  static ({List<int> ed25519, List<int> mldsa65}) _parseHybridLines(
    List<String> lines, {
    required bool requireVersion,
    required String label,
  }) {
    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final expected = requireVersion ? 3 : 2;
    if (nonEmpty.length != expected) {
      throw 'invalid hybrid format in $label: expected $expected lines';
    }
    if (requireVersion && nonEmpty[0] != 'v1') {
      throw 'unsupported hybrid signature version in $label: ${nonEmpty[0]}';
    }
    final payload = requireVersion ? nonEmpty.sublist(1) : nonEmpty;
    List<int>? ed;
    List<int>? ml;
    for (final line in payload) {
      if (line.startsWith('ed25519:') && ed == null) {
        ed = base64Decode(line.substring('ed25519:'.length));
      } else if (line.startsWith('mldsa65:') && ml == null) {
        ml = base64Decode(line.substring('mldsa65:'.length));
      } else {
        throw 'unexpected hybrid line in $label';
      }
    }
    if (ed == null || ml == null) {
      throw 'missing ed25519 or mldsa65 entry in $label';
    }
    return (ed25519: ed, mldsa65: ml);
  }

  static Future<void> _download(String url, File target) async {
    target.parent.createSync(recursive: true);
    final partial = File('${target.path}.part');
    if (partial.existsSync()) {
      await partial.delete();
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30)
      ..idleTimeout = const Duration(seconds: 60);
    try {
      var attempt = 0;
      var currentUri = Uri.parse(url);
      while (true) {
        attempt++;
        final req = await client.getUrl(currentUri);
        final resp = await req.close();
        if (resp.statusCode == 301 ||
            resp.statusCode == 302 ||
            resp.statusCode == 307 ||
            resp.statusCode == 308) {
          if (attempt > 5) {
            throw 'too many redirects fetching $url';
          }
          final next = resp.headers.value('location');
          if (next == null) {
            throw 'redirect without Location from $currentUri';
          }
          currentUri = currentUri.resolve(next);
          continue;
        }
        if (resp.statusCode != 200) {
          throw 'HTTP ${resp.statusCode} from $currentUri';
        }
        final sink = partial.openWrite();
        try {
          await resp.pipe(sink);
        } catch (e) {
          await sink.close();
          if (partial.existsSync()) await partial.delete();
          rethrow;
        }
        await partial.rename(target.path);
        return;
      }
    } finally {
      client.close();
    }
  }
}

class BuildAndroidCommand extends Command<void> {
  BuildAndroidCommand() {
    argParser.addOption(
      'arch',
      valueHelp: Build.androidItems
          .map((e) => '${e.arch.name}|${_archName(e.arch)}')
          .join(','),
      help:
          'Limit final APK split to one Android arch (default: build all '
          'three).',
    );
    argParser.addOption(
      'env',
      valueHelp: 'pre,stable',
      help: 'APP_ENV value baked into env.json (default: pre)',
    );
    argParser.addOption(
      'canary',
      valueHelp: 'N',
      help:
          'Build canary number N: package io.github.oviron.flint.canary, '
          'version X.Y.Z-canary.N, APP_ENV canary. Needs the release keystore.',
    );
    argParser.addFlag(
      'aar-only',
      negatable: false,
      help: 'Fetch and verify the pinned libmihomo .aar, build nothing.',
    );
  }

  @override
  String get name => 'android';

  @override
  String get description => 'build Android application (APK split-per-abi)';

  Future<void> _writeEnvFile(String env) async {
    final data = {'APP_ENV': env};
    final envFile = File(join(current, 'env.json'));
    await envFile.create();
    await envFile.writeAsString(json.encode(data));
  }

  /// `version` of pubspec.yaml as its name and build number.
  (String, String) _readPubspecVersion() {
    final pubspec = File(join(current, 'pubspec.yaml')).readAsStringSync();
    final yaml = loadYaml(pubspec) as YamlMap;
    final raw = yaml['version'].toString().split('+');
    return (raw.first, raw.length > 1 ? raw[1] : '0');
  }

  Future<List<File>> _copyApks(List<BuildItem> items, String version) async {
    final flutterApkDir = Directory(
      join(current, 'build', 'app', 'outputs', 'flutter-apk'),
    );
    final dist = Directory(Build.distPath);
    if (!dist.existsSync()) dist.createSync(recursive: true);

    final apks = <File>[];
    for (final item in items) {
      final src = File(
        join(flutterApkDir.path, 'app-${_archName(item.arch)}-release.apk'),
      );
      if (!src.existsSync()) {
        throw 'Missing Flutter APK: ${src.path}';
      }
      final dst = File(
        join(dist.path, 'Flint-$version-android-${_archName(item.arch)}.apk'),
      );
      apks.add(await src.copy(dst.path));
      print('copied ${src.path} -> ${dst.path}');
    }
    return apks;
  }

  static String _archName(Arch a) => switch (a) {
    Arch.arm => 'armeabi-v7a',
    Arch.arm64 => 'arm64-v8a',
    Arch.amd64 => 'x86_64',
  };

  @override
  Future<void> run() async {
    if (argResults?['aar-only'] == true) {
      await Build.fetchAars();
      return;
    }
    final archName = argResults?['arch'] as String?;
    final canaryArg = argResults?['canary'] as String?;
    final canary = canaryArg == null ? null : int.tryParse(canaryArg);
    if (canaryArg != null &&
        (canary == null || canary < 1 || canary > 999999999)) {
      throw 'Invalid canary number: $canaryArg';
    }
    if (canary != null && argResults?['env'] != null) {
      throw '--canary sets APP_ENV itself; drop --env';
    }
    final env = canary != null
        ? 'canary'
        : (argResults?['env'] as String?) ?? 'pre';
    // A canary is named after the release line it was cut from and ordered by
    // its number alone; the number is also the base of its versionCode.
    final (pubspecVersion, pubspecBuild) = _readPubspecVersion();
    final buildNumber = canary == null ? pubspecBuild : '$canary';
    final version = canary == null
        ? pubspecVersion
        : '${pubspecVersion.split('-').first}-canary.$canary';

    Arch? arch;
    if (archName != null) {
      final match = Build.androidItems
          .where(
            (e) => e.arch.name == archName || _archName(e.arch) == archName,
          )
          .toList();
      if (match.isEmpty) throw 'Invalid arch: $archName';
      arch = match.first.arch;
    }

    await Build.fetchAars();
    await _writeEnvFile(env);

    final items = arch == null
        ? Build.androidItems
        : Build.androidItems.where((e) => e.arch == arch).toList();
    final flutterTargets = items.map((e) => e.flutterTarget).join(',');
    // Dart symbols of this build, R8's mapping and the SHA-256 of each APK: what
    // turns a stack trace from that APK back into names. One folder per build,
    // kept by CI as an artifact, never shipped.
    final symbols = Directory(
      join(current, 'build', 'symbols', '$version+$buildNumber-$env'),
    );

    await Build.exec(
      [
        'flutter',
        'build',
        'apk',
        '--release',
        '--split-per-abi',
        '--obfuscate',
        '--split-debug-info=${symbols.path}',
        '--target-platform',
        flutterTargets,
        '--dart-define-from-file=env.json',
        if (canary != null) ...[
          '--build-name',
          version,
          '--build-number',
          '$canary',
        ],
      ],
      name: 'flutter build apk',
      environment: canary == null
          ? null
          : const {'ORG_GRADLE_PROJECT_flintChannel': 'canary'},
    );

    final mapping = File(
      join(
        current,
        'build',
        'app',
        'outputs',
        'mapping',
        'release',
        'mapping.txt',
      ),
    );
    // A Dart snapshot Flutter found up to date writes no symbols: no folder
    // that does not match its APKs.
    for (final item in items) {
      final file = File(
        join(symbols.path, 'app.${item.flutterTarget}.symbols'),
      );
      if (!file.existsSync()) {
        throw 'Missing Dart symbols ${file.path}: remove .dart_tool/flutter_build '
            'and build again';
      }
    }
    if (!mapping.existsSync()) throw 'Missing R8 mapping ${mapping.path}';
    await mapping.copy(join(symbols.path, 'mapping.txt'));

    final apks = await _copyApks(items, version);
    final sums = [
      for (final apk in apks)
        '${await Build.sha256Hex(apk)}  ${basename(apk.path)}',
    ];
    await File(
      join(symbols.path, 'SHA256SUMS'),
    ).writeAsString('${sums.join('\n')}\n');
  }
}

Future<void> main(List<String> args) async {
  final runner = CommandRunner<void>('setup', 'build Flint (Android)');
  runner.addCommand(BuildAndroidCommand());
  await runner.run(args);
}
