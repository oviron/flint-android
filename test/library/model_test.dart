import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flutter_test/flutter_test.dart';

LibraryRelease _rel({
  required int abi,
  List<String> abis = const ['arm64-v8a'],
}) => LibraryRelease(
  label: kLibMihomo,
  version: '0.1.4',
  coreName: 'mihomo',
  coreVersion: 'v1.19.26',
  bridgeAbi: abi,
  abis: abis,
  aarUrl: 'https://example/a.aar',
  ascUrl: 'https://example/a.aar.asc',
  sigUrl: 'https://example/a.aar.sig',
  sha256: 'deadbeef',
);

void main() {
  group('LibraryRelease.compatibleWith', () {
    test('matching bridgeABI + device abi present is compatible', () {
      expect(
        _rel(abi: 1).compatibleWith(expectedAbi: 1, deviceAbi: 'arm64-v8a'),
        isTrue,
      );
    });

    test('mismatched bridgeABI is incompatible (needs app update)', () {
      expect(
        _rel(abi: 2).compatibleWith(expectedAbi: 1, deviceAbi: 'arm64-v8a'),
        isFalse,
      );
    });

    test('device abi absent from release abis is incompatible', () {
      expect(
        _rel(
          abi: 1,
          abis: const ['x86_64'],
        ).compatibleWith(expectedAbi: 1, deviceAbi: 'arm64-v8a'),
        isFalse,
      );
    });

    test('null expectedAbi is incompatible', () {
      expect(
        _rel(abi: 1).compatibleWith(expectedAbi: null, deviceAbi: 'arm64-v8a'),
        isFalse,
      );
    });
  });

  group('InstalledLibrary.fromMap', () {
    test('parses native map', () {
      final lib = InstalledLibrary.fromMap({
        'label': 'mihomo',
        'version': '0.1.4',
        'dir': '/data/data/x/files/libs/mihomo-v0.1.4',
        'sizeBytes': 36000000,
      });
      expect(lib.label, 'mihomo');
      expect(lib.version, '0.1.4');
      expect(lib.sizeBytes, 36000000);
    });
  });

  group('RunningCore', () {
    RunningCore rc(String? selected, List<String> cores) =>
        RunningCore.fromMap({'selected': selected, 'cores': cores});

    test('the selected copy alone is the running core', () {
      final r = rc('/f/libs/mihomo-v0.3.13-oviron.1', ['selected']);
      expect(r.source, RunningCoreSource.selected);
      expect(r.selectionFailed, isFalse);
    });

    test('a selected copy next to the APK copy did not attach', () {
      final r = rc('/f/libs/mihomo-v0.3.12-oviron.1', ['selected', 'bundled']);
      expect(r.source, RunningCoreSource.bundled);
      expect(r.selectionFailed, isTrue);
    });

    test('the bundled default is no failure', () {
      final r = rc(null, ['bundled']);
      expect(r.source, RunningCoreSource.bundled);
      expect(r.selectionFailed, isFalse);
    });

    test('an unmapped or foreign core is unknown', () {
      expect(rc('/f/libs/mihomo-v1', []).source, RunningCoreSource.unknown);
      expect(rc(null, ['/other']).source, RunningCoreSource.unknown);
      expect(rc('/f/libs/mihomo-v1', ['/other']).selectionFailed, isTrue);
    });

    test('a selection that failed to load is reported next to bundled', () {
      final r = RunningCore.fromMap({
        'selected': null,
        'cores': ['bundled'],
        'failed': {
          'dir': '/f/libs/mihomo-v0.3.13-oviron.1',
          'reason': 'dlopen failed: libclash.so is too small',
          'at': 1793620800000,
        },
      });
      expect(r.source, RunningCoreSource.bundled);
      expect(r.selectionFailed, isFalse);
      final failure = r.loadFailure!;
      expect(failure.version, 'v0.3.13-oviron.1');
      expect(failure.reason, 'dlopen failed: libclash.so is too small');
      expect(failure.at, DateTime.fromMillisecondsSinceEpoch(1793620800000));
    });

    test('no failure record means no load failure', () {
      expect(rc(null, ['bundled']).loadFailure, isNull);
      expect(
        RunningCore.fromMap({
          'selected': null,
          'cores': ['bundled'],
          'failed': null,
        }).loadFailure,
        isNull,
      );
    });

    test('a failure record without a time still parses', () {
      final failure = RunningCore.fromMap({
        'selected': null,
        'cores': ['bundled'],
        'failed': {'dir': '/f/libs/mihomo-v1', 'reason': 'missing libclash.so'},
      }).loadFailure!;
      expect(failure.reason, 'missing libclash.so');
      expect(failure.at, isNull);
    });

    test('parses core label and defaults to mihomo when absent', () {
      final concord = RunningCore.fromMap({
        'label': 'concord',
        'selected': null,
        'cores': ['bundled'],
      });
      expect(concord.label, kLibConcord);
      expect(rc(null, ['bundled']).label, kLibMihomo);
    });

    test('activeCoreLabel prefers running core, then bundled concord', () {
      expect(
        activeCoreLabel(
          running: const RunningCore(
            label: kLibMihomo,
            selectedDir: null,
            cores: ['bundled'],
          ),
          bundledVersions: {kLibMihomo: '1.0', kLibConcord: '0.1'},
        ),
        kLibMihomo,
      );
      expect(
        activeCoreLabel(
          running: null,
          bundledVersions: {kLibMihomo: '1.0', kLibConcord: '0.1'},
        ),
        kLibConcord,
      );
      expect(
        activeCoreLabel(running: null, bundledVersions: {kLibMihomo: '1.0'}),
        kLibMihomo,
      );
    });

    test('version comes from the install dir name', () {
      expect(
        libVersionFromDir('/data/user/0/x/files/libs/mihomo-v0.3.12-oviron.1'),
        'v0.3.12-oviron.1',
      );
    });
  });

  group('compareLibraryVersions', () {
    test('orders by the main-line base numerically', () {
      expect(compareLibraryVersions('0.3.18', '0.3.9'), greaterThan(0));
      expect(compareLibraryVersions('0.3.17', '0.3.18-compat.1'), lessThan(0));
    });

    test('puts a line build after its base and orders its builds', () {
      expect(
        compareLibraryVersions('0.3.18-compat.1', '0.3.18'),
        greaterThan(0),
      );
      expect(
        compareLibraryVersions('0.3.18-compat.10', '0.3.18-compat.2'),
        greaterThan(0),
      );
      expect(compareLibraryVersions('0.3.18-compat.1', '0.3.18-compat.1'), 0);
    });

    test('sorts newest first as the cleanup keeps them', () {
      final versions = ['0.3.17-compat.1', '0.3.18', '0.3.18-compat.1', '0.3.9']
        ..sort((a, b) => compareLibraryVersions(b, a));
      expect(versions, [
        '0.3.18-compat.1',
        '0.3.18',
        '0.3.17-compat.1',
        '0.3.9',
      ]);
    });
  });

  group('repoFor', () {
    test(
      'maps concord to oviron/concord and mihomo to oviron/libmihomo-android',
      () {
        expect(repoFor(kLibConcord), 'oviron/concord');
        expect(repoFor(kLibMihomo), 'oviron/libmihomo-android');
        expect(repoFor('unknown'), 'oviron/libmihomo-android');
      },
    );
  });
}
