import 'dart:async';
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

  group('DirectHttpTransport + proxy fallback', () {
    final samplePayload = Uint8List.fromList(utf8.encode('direct-apk-bytes'));
    final sampleHash = sha256.convert(samplePayload).toString();
    final releaseJson = jsonEncode({
      'tag_name': 'v0.2.1',
      'draft': false,
      'prerelease': false,
      'html_url': 'https://github.com/oviron/flint-android/releases/tag/v0.2.1',
      'body': 'Network fix.',
      'assets': [
        {
          'name': 'Flint-0.2.1-android-arm64-v8a.apk',
          'browser_download_url':
              'https://github.com/oviron/flint-android/releases/download/v0.2.1/Flint-0.2.1-android-arm64-v8a.apk',
          'size': samplePayload.length,
          'digest': 'sha256:$sampleHash',
        },
      ],
    });
    final sampleRelease = AppRelease(
      version: '0.2.1',
      tagName: 'v0.2.1',
      htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.1',
      notes: 'Network fix.',
      assetName: 'Flint-0.2.1-android-arm64-v8a.apk',
      downloadUrl:
          'https://github.com/oviron/flint-android/releases/download/v0.2.1/Flint-0.2.1-android-arm64-v8a.apk',
      size: samplePayload.length,
      sha256: sampleHash,
    );

    test('canary fetchLatest reads the release list, not latest', () async {
      String? requested;
      final listJson = jsonEncode([
        jsonDecode(releaseJson),
        {
          'tag_name': 'canary-4',
          'draft': false,
          'prerelease': true,
          'html_url':
              'https://github.com/oviron/flint-android/releases/tag/canary-4',
          'body': '',
          'assets': [
            {
              'name': 'Flint-0.2.1-canary.4-android-arm64-v8a.apk',
              'browser_download_url':
                  'https://github.com/oviron/flint-android/releases/download/canary-4/Flint-0.2.1-canary.4-android-arm64-v8a.apk',
              'size': samplePayload.length,
              'digest': 'sha256:$sampleHash',
            },
          ],
        },
      ]);
      final transport = _FakeDirectTransport(
        onGet: (url, headers) async {
          requested = url;
          return DirectGetResponse(statusCode: 200, body: listJson);
        },
      );
      final client = UpdateClient(
        userAgent: 'Flint/0.2.1-canary.3',
        directTransport: transport,
      );

      final release = await client.fetchLatest(
        supportedAbis: ['arm64-v8a'],
        channel: UpdateChannel.canary,
      );
      expect(
        requested,
        'https://api.github.com/repos/oviron/flint-android/releases?per_page=30',
      );
      expect(release?.version, '0.2.1-canary.4');
      expect(release?.tagName, 'canary-4');
    });

    test('fetchLatest uses direct transport without touching proxy', () async {
      var proxyCalls = 0;
      final transport = _FakeDirectTransport(
        onGet: (url, headers) async =>
            DirectGetResponse(statusCode: 200, body: releaseJson),
      );
      final client = UpdateClient(
        userAgent: 'Flint/0.2.0',
        directTransport: transport,
        proxyDioFactory: () async {
          proxyCalls++;
          return null;
        },
      );

      final release = await client.fetchLatest(supportedAbis: ['arm64-v8a']);
      expect(release?.version, '0.2.1');
      expect(transport.getCalls, 1);
      expect(proxyCalls, 0);
    });

    test(
      'fetchLatest falls back to proxy when direct transport hits SocketException',
      () async {
        final proxyAdapter = _FakeAdapter(
          (_) async => ResponseBody.fromString(releaseJson, 200),
        );
        final proxyDio = Dio()..httpClientAdapter = proxyAdapter;
        final transport = _FakeDirectTransport(
          onGet: (_, _) async => throw const SocketException('ISP blocked'),
        );
        final client = UpdateClient(
          userAgent: 'Flint/0.2.0',
          directTransport: transport,
          proxyDioFactory: () async => proxyDio,
        );

        final release = await client.fetchLatest(supportedAbis: ['arm64-v8a']);
        expect(release?.version, '0.2.1');
        expect(transport.getCalls, 1);
        expect(proxyAdapter.requests, 1);
      },
    );

    test(
      'fetchLatest does not fall back to proxy on HTTP 404 or TLS failure',
      () async {
        var proxyCalls = 0;
        final notFoundClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          directTransport: _FakeDirectTransport(
            onGet: (_, _) async =>
                const DirectGetResponse(statusCode: 404, body: 'Not Found'),
          ),
          proxyDioFactory: () async {
            proxyCalls++;
            return null;
          },
        );
        await expectLater(
          notFoundClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'statusCode',
              404,
            ),
          ),
        );

        final tlsClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          directTransport: _FakeDirectTransport(
            onGet: (_, _) async =>
                throw const HandshakeException('cert mismatch'),
          ),
          proxyDioFactory: () async {
            proxyCalls++;
            return null;
          },
        );
        await expectLater(
          tlsClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(isA<HandshakeException>()),
        );
        expect(proxyCalls, 0);
      },
    );

    test('downloadApk uses direct transport and verifies SHA-256', () async {
      var proxyCalls = 0;
      final transport = _FakeDirectTransport(
        onDownload: (destPath, onProgress) async {
          await File(destPath).writeAsBytes(samplePayload);
          onProgress?.call(samplePayload.length, samplePayload.length);
          return DirectDownloadResponse(
            statusCode: 200,
            bytes: samplePayload.length,
          );
        },
      );
      final client = UpdateClient(
        userAgent: 'Flint/0.2.0',
        directTransport: transport,
        proxyDioFactory: () async {
          proxyCalls++;
          return null;
        },
      );
      final destPath = p.join(tempDir.path, 'updates', sampleRelease.assetName);
      var lastReceived = 0;
      final file = await client.downloadApk(
        sampleRelease,
        destPath,
        onProgress: (received, _) => lastReceived = received,
      );
      expect(file.existsSync(), isTrue);
      expect(lastReceived, samplePayload.length);
      expect(transport.downloadCalls, 1);
      expect(proxyCalls, 0);
    });

    test(
      'downloadApk falls back to proxy when direct transport fails with SocketException',
      () async {
        final proxyAdapter = _FakeAdapter(
          (_) async => ResponseBody.fromBytes(
            samplePayload,
            200,
            headers: {
              'content-length': ['${samplePayload.length}'],
            },
          ),
        );
        final proxyDio = Dio()..httpClientAdapter = proxyAdapter;
        final transport = _FakeDirectTransport(
          onDownload: (_, onProgress) async {
            onProgress?.call(5, samplePayload.length);
            throw const SocketException('reset');
          },
        );
        final client = UpdateClient(
          userAgent: 'Flint/0.2.0',
          directTransport: transport,
          proxyDioFactory: () async => proxyDio,
        );
        final destPath = p.join(
          tempDir.path,
          'updates',
          sampleRelease.assetName,
        );
        final progressLog = <int>[];
        final file = await client.downloadApk(
          sampleRelease,
          destPath,
          onProgress: (received, _) => progressLog.add(received),
        );
        expect(file.existsSync(), isTrue);
        expect(transport.downloadCalls, 1);
        expect(proxyAdapter.requests, 1);
        expect(progressLog, containsAllInOrder([5, 0, samplePayload.length]));
      },
    );

    test(
      'fetchLatest Dio path rejects untrusted redirect and oversized body',
      () async {
        final redirectAdapter = _FakeAdapter(
          (_) async => ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': ['https://evil.example.com/releases/latest'],
            },
          ),
        );
        final redirectClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = redirectAdapter,
        );
        await expectLater(
          redirectClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(isA<UpdateException>()),
        );

        final hugePayload = Uint8List(2 * 1024 * 1024 + 1);
        final hugeAdapter = _FakeAdapter(
          (_) async => ResponseBody.fromBytes(hugePayload, 200),
        );
        final hugeClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = hugeAdapter,
        );
        await expectLater(
          hugeClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(isA<UpdateException>()),
        );

        // Userinfo in redirect Location must be rejected without a second request.
        final userInfoAdapter = _FakeAdapter(
          (_) async => ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': ['https://user@api.github.com/repos/x/y/releases'],
            },
          ),
        );
        final userInfoClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = userInfoAdapter,
        );
        await expectLater(
          userInfoClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(isA<UpdateException>()),
        );
        expect(userInfoAdapter.requests, 1);

        // Redirect body stream is cancelled immediately without waiting for EOF.
        var redirectCancelled = false;
        final endlessRedirect = StreamController<Uint8List>(
          onCancel: () => redirectCancelled = true,
        );
        addTearDown(endlessRedirect.close);
        final redirectStreamAdapter = _FakeAdapter((options) async {
          if (options.uri.path.endsWith('/latest')) {
            return ResponseBody(
              endlessRedirect.stream,
              302,
              headers: {
                'location': [
                  'https://api.github.com/repos/oviron/flint-android/releases/v0.2.1',
                ],
              },
            );
          }
          return ResponseBody.fromString(releaseJson, 200);
        });
        final redirectStreamClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = redirectStreamAdapter,
        );
        final redirected = await redirectStreamClient.fetchLatest(
          supportedAbis: ['arm64-v8a'],
        );
        expect(redirected?.version, '0.2.1');
        expect(redirectCancelled, isTrue);

        // 404 stream sending exactly 4096 bytes and staying open cancels immediately.
        var errorCancelled = false;
        late StreamController<Uint8List> errorStream;
        errorStream = StreamController<Uint8List>(
          onListen: () {
            errorStream.add(Uint8List.fromList(List.filled(4096, 65)));
          },
          onCancel: () => errorCancelled = true,
        );
        addTearDown(errorStream.close);
        final notFoundStreamAdapter = _FakeAdapter(
          (_) async => ResponseBody(errorStream.stream, 404),
        );
        final notFoundStreamClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = notFoundStreamAdapter,
        );
        await expectLater(
          notFoundStreamClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(
            isA<DioException>()
                .having((e) => e.response?.statusCode, 'statusCode', 404)
                .having(
                  (e) => (e.response?.data as String).length,
                  'len',
                  4096,
                ),
          ),
        );
        expect(errorCancelled, isTrue);

        // Duplicate Location headers still close the redirect stream.
        var dupLocCancelled = false;
        final dupLocStream = StreamController<Uint8List>(
          onCancel: () => dupLocCancelled = true,
        );
        addTearDown(dupLocStream.close);
        final dupLocAdapter = _FakeAdapter(
          (_) async => ResponseBody(
            dupLocStream.stream,
            302,
            headers: {
              'location': [
                'https://api.github.com/a',
                'https://api.github.com/b',
              ],
            },
          ),
        );
        final dupLocClient = UpdateClient(
          userAgent: 'Flint/0.2.0',
          dio: Dio()..httpClientAdapter = dupLocAdapter,
        );
        await expectLater(
          dupLocClient.fetchLatest(supportedAbis: ['arm64-v8a']),
          throwsA(isA<UpdateException>()),
        );
        expect(dupLocCancelled, isTrue);
      },
    );

    test(
      'downloadApk does not fall back to proxy on storage UpdateException',
      () async {
        var proxyCalls = 0;
        final transport = _FakeDirectTransport(
          onDownload: (_, _) async =>
              throw const UpdateException('No space left on device'),
        );
        final client = UpdateClient(
          userAgent: 'Flint/0.2.0',
          directTransport: transport,
          proxyDioFactory: () async {
            proxyCalls++;
            return null;
          },
        );
        final destPath = p.join(
          tempDir.path,
          'updates',
          sampleRelease.assetName,
        );
        await expectLater(
          client.downloadApk(sampleRelease, destPath),
          throwsA(isA<UpdateException>()),
        );
        expect(proxyCalls, 0);
      },
    );
  });
}

class _FakeDirectTransport implements DirectHttpTransport {
  final Future<DirectGetResponse> Function(
    String url,
    Map<String, String> headers,
  )?
  onGet;
  final Future<DirectDownloadResponse> Function(
    String destPath,
    void Function(int received, int total)? onProgress,
  )?
  onDownload;
  int getCalls = 0;
  int downloadCalls = 0;

  _FakeDirectTransport({this.onGet, this.onDownload});

  @override
  Future<DirectGetResponse> directGet({
    required String url,
    required Map<String, String> headers,
    CancelToken? cancelToken,
  }) {
    getCalls++;
    return onGet!(url, headers);
  }

  @override
  Future<DirectDownloadResponse> directDownload({
    required String url,
    required String destPath,
    required String userAgent,
    required int maxBytes,
    required int expectedSize,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) {
    downloadCalls++;
    return onDownload!(destPath, onProgress);
  }
}
