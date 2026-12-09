import 'dart:io';

import 'package:flint/library/model.dart';
import 'package:flint/library/releases_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rel = LibraryRelease(
    label: 'mihomo',
    version: '0.3.17-compat.1',
    coreName: 'mihomo',
    coreVersion: 'v1.19.34-compat.2',
    bridgeAbi: 4,
    abis: ['arm64-v8a'],
    aarUrl: 'https://example.invalid/a.aar',
    ascUrl: 'https://example.invalid/a.aar.asc',
    sigUrl: 'https://example.invalid/a.aar.sig',
    sha256: '00',
  );

  test('discard removes the archive, its signatures and parts left', () async {
    final dir = await Directory.systemTemp.createTemp('core-dl');
    addTearDown(() => dir.delete(recursive: true));
    final aar = '${dir.path}/mihomo-v0.3.17-compat.1.aar';
    final other = File('${dir.path}/unrelated.txt')..writeAsStringSync('x');
    for (final path in [aar, '$aar.asc', '$aar.sig.part']) {
      File(path).writeAsStringSync('x');
    }

    await ReleasesClient.discard(rel, dir.path);

    expect(dir.listSync().map((e) => e.path), [
      other.path,
    ], reason: 'only the files of this download go');
  });

  test('discard with nothing downloaded is a no-op', () async {
    final dir = await Directory.systemTemp.createTemp('core-dl');
    addTearDown(() => dir.delete(recursive: true));
    await ReleasesClient.discard(rel, dir.path);
    expect(dir.listSync(), isEmpty);
  });
}
