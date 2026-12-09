import 'dart:async';

import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

LibraryRelease _rel(String version) => LibraryRelease(
  label: 'mihomo',
  version: version,
  coreName: 'mihomo',
  coreVersion: 'v1.19.34-compat.2',
  bridgeAbi: 4,
  abis: const ['arm64-v8a'],
  aarUrl: 'https://example.invalid/a.aar',
  ascUrl: 'https://example.invalid/a.aar.asc',
  sigUrl: 'https://example.invalid/a.aar.sig',
  sha256: '00',
);

// Each install waits for the test to finish it, cleanup included.
class _Installs extends LibraryController {
  final started = <String>[];
  final pending = <Completer<void>>[];

  @override
  Future<void> fetchAndInstall(LibraryRelease rel) {
    started.add(rel.version);
    final done = Completer<void>();
    pending.add(done);
    return done.future;
  }
}

void main() {
  test('one install per version until its cleanup ends', () async {
    final installs = _Installs();
    final container = ProviderContainer(
      overrides: [libraryControllerProvider.overrideWith(() => installs)],
    );
    addTearDown(container.dispose);
    final controller = container.read(libraryControllerProvider.notifier);

    // The screen left and came back: the same version asked twice.
    final first = controller.downloadAndInstall(_rel('0.3.17'));
    final again = controller.downloadAndInstall(_rel('0.3.17'));
    final other = controller.downloadAndInstall(_rel('0.3.18'));
    expect(installs.started, ['0.3.17', '0.3.18']);

    installs.pending[0].complete();
    await first;
    await again;

    // Once the first one is over, the version may be installed anew.
    unawaited(controller.downloadAndInstall(_rel('0.3.17')));
    expect(installs.started, ['0.3.17', '0.3.18', '0.3.17']);

    installs.pending[1].complete();
    installs.pending[2].complete();
    await other;
  });

  test('a failed install frees its version', () async {
    final installs = _Installs();
    final container = ProviderContainer(
      overrides: [libraryControllerProvider.overrideWith(() => installs)],
    );
    addTearDown(container.dispose);
    final controller = container.read(libraryControllerProvider.notifier);

    final first = controller.downloadAndInstall(_rel('0.3.17'));
    installs.pending[0].completeError(StateError('offline'));
    await expectLater(first, throwsStateError);

    unawaited(controller.downloadAndInstall(_rel('0.3.17')));
    expect(installs.started, ['0.3.17', '0.3.17']);
    installs.pending[1].complete();
  });
}
