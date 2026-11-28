import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/update_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

typedef _Handler = Future<ResponseBody> Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  final _Handler handler;
  int requests = 0;

  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests++;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('flint-update-test-');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'downloadApk follows trusted redirect, checks SHA-256, and caches',
    () async {
      final payload = Uint8List.fromList(utf8.encode('fake-apk-payload-bytes'));
      final expectedHash = sha256.convert(payload).toString();
      final adapter = _FakeAdapter((options) async {
        if (options.uri.host == 'github.com') {
          return ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': [
                'https://objects.githubusercontent.com/releases/Flint-0.2.0.apk',
              ],
            },
          );
        }
        expect(options.uri.host, 'objects.githubusercontent.com');
        return ResponseBody.fromBytes(
          payload,
          200,
          headers: {
            'content-length': ['${payload.length}'],
          },
        );
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final client = UpdateClient(userAgent: 'Flint/0.1.0', dio: dio);
      final release = AppRelease(
        version: '0.2.0',
        tagName: 'v0.2.0',
        htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
        notes: '',
        assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
        downloadUrl:
            'https://github.com/oviron/flint-android/releases/download/v0.2.0/Flint-0.2.0-android-arm64-v8a.apk',
        size: payload.length,
        sha256: expectedHash,
      );

      final destPath = p.join(tempDir.path, 'updates', release.assetName);
      var reported = 0;
      final file = await client.downloadApk(
        release,
        destPath,
        onProgress: (received, total) => reported = received,
      );

      expect(file.existsSync(), isTrue);
      expect(File('$destPath.part').existsSync(), isFalse);
      expect(reported, payload.length);
      expect(adapter.requests, 2);

      // Second call reuses the verified cached file without hitting network.
      final cached = await client.downloadApk(release, destPath);
      expect(cached.path, destPath);
      expect(adapter.requests, 2);
    },
  );

  test(
    'downloadApk rejects redirect to untrusted host and cleans up .part',
    () async {
      final adapter = _FakeAdapter((options) async {
        return ResponseBody.fromString(
          '',
          302,
          headers: {
            'location': ['https://evil.example.com/Flint-0.2.0.apk'],
          },
        );
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final client = UpdateClient(userAgent: 'Flint/0.1.0', dio: dio);
      const release = AppRelease(
        version: '0.2.0',
        tagName: 'v0.2.0',
        htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
        notes: '',
        assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
        downloadUrl:
            'https://github.com/oviron/flint-android/releases/download/v0.2.0/Flint-0.2.0-android-arm64-v8a.apk',
        size: 16,
        sha256:
            '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
      );
      final destPath = p.join(tempDir.path, 'updates', release.assetName);

      await expectLater(
        client.downloadApk(release, destPath),
        throwsA(isA<UpdateException>()),
      );
      expect(File(destPath).existsSync(), isFalse);
      expect(File('$destPath.part').existsSync(), isFalse);
    },
  );

  test('downloadApk rejects SHA-256 mismatch and removes partial file', () async {
    final payload = Uint8List.fromList(utf8.encode('corrupted-bytes'));
    final adapter = _FakeAdapter((options) async {
      return ResponseBody.fromBytes(
        payload,
        200,
        headers: {
          'content-length': ['${payload.length}'],
        },
      );
    });
    final dio = Dio()..httpClientAdapter = adapter;
    final client = UpdateClient(userAgent: 'Flint/0.1.0', dio: dio);
    final release = AppRelease(
      version: '0.2.0',
      tagName: 'v0.2.0',
      htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
      notes: '',
      assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
      downloadUrl:
          'https://objects.githubusercontent.com/Flint-0.2.0-android-arm64-v8a.apk',
      size: payload.length,
      sha256: '0' * 64,
    );
    final destPath = p.join(tempDir.path, 'updates', release.assetName);

    await expectLater(
      client.downloadApk(release, destPath),
      throwsA(isA<UpdateException>()),
    );
    expect(File(destPath).existsSync(), isFalse);
    expect(File('$destPath.part').existsSync(), isFalse);
  });

  test('parseAppliedProxyConfig uses live mixed-port and applied auth', () {
    final custom = parseAppliedProxyConfig('''
mixed-port: 7890
authentication:
  - "alice:s:ecret"
''', livePort: 9999);
    expect(custom, (port: 9999, user: 'alice', password: 's:ecret'));

    final open = parseAppliedProxyConfig('mixed-port: 7890\n', livePort: 7890);
    expect(open, (port: 7890, user: null, password: null));

    final disabled = parseAppliedProxyConfig('mixed-port: 7890\n', livePort: 0);
    expect(disabled, isNull);
  });
}
