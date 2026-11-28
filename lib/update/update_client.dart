import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/state.dart';
import 'package:flint/update/model.dart';
import 'package:yaml/yaml.dart';

class UpdateException implements Exception {
  final String message;

  const UpdateException(this.message);

  @override
  String toString() => message;
}

typedef AppliedProxyConfig = ({int port, String? user, String? password});

/// Parses the `authentication` block of the applied mihomo `config.yaml` and
/// combines it with the live `mixed-port` (`0` means listener disabled, since
/// hot `updateConfig` moves the listener without rewriting `config.yaml`).
AppliedProxyConfig? parseAppliedProxyConfig(
  String yamlText, {
  required int livePort,
}) {
  if (livePort <= 0) return null;
  try {
    final doc = loadYaml(yamlText);
    if (doc is! YamlMap) return null;
    String? user;
    String? password;
    final auth = doc['authentication'];
    if (auth is YamlList && auth.isNotEmpty) {
      final first = auth.first;
      if (first is String) {
        final colon = first.indexOf(':');
        if (colon > 0) {
          user = first.substring(0, colon);
          password = first.substring(colon + 1);
        }
      }
    }
    return (port: livePort, user: user, password: password);
  } catch (_) {
    return null;
  }
}

class UpdateClient {
  final String repo;
  final String userAgent;
  final Dio? _injectedDio;

  UpdateClient({this.repo = repository, required this.userAgent, Dio? dio})
    : _injectedDio = dio;

  Dio _buildDio({AppliedProxyConfig? proxy}) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'User-Agent': userAgent},
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        if (proxy != null && proxy.port > 0) {
          client.findProxy = (_) => 'PROXY $localhost:${proxy.port}';
          final user = proxy.user;
          final pwd = proxy.password;
          if (user != null && pwd != null) {
            client.authenticateProxy = (host, port, scheme, realm) async {
              client.addProxyCredentials(
                host,
                port,
                realm ?? '',
                HttpClientBasicCredentials(user, pwd),
              );
              return true;
            };
          }
        } else {
          client.findProxy = (_) => 'DIRECT';
        }
        return client;
      },
    );
    return dio;
  }

  Future<AppliedProxyConfig?> _resolveAppliedProxy() async {
    final livePort = appController.config.patchClashConfig.mixedPort;
    if (livePort <= 0) return null;
    try {
      final configFile = File(await appPath.configFilePath);
      if (configFile.existsSync()) {
        final parsed = parseAppliedProxyConfig(
          await configFile.readAsString(),
          livePort: livePort,
        );
        if (parsed != null) return parsed;
      }
    } catch (_) {}
    final pwd = await preferences.getInboundAuth();
    return (
      port: livePort,
      user: pwd != null && pwd.isNotEmpty ? inboundAuthUser : null,
      password: pwd != null && pwd.isNotEmpty ? pwd : null,
    );
  }

  Future<T> _withFallback<T>(Future<T> Function(Dio dio) action) async {
    final injected = _injectedDio;
    if (injected != null) return action(injected);

    final direct = _buildDio();
    try {
      return await action(direct);
    } catch (e) {
      if (!_shouldTryProxy(e)) rethrow;
      if (!appController.isStart || globalState.bootstrappingConfig) rethrow;
      final proxy = await _resolveAppliedProxy();
      if (proxy == null) rethrow;
      final proxied = _buildDio(proxy: proxy);
      try {
        return await action(proxied);
      } finally {
        proxied.close();
      }
    } finally {
      direct.close();
    }
  }

  // Retry through the local proxy on transport errors (including mid-stream
  // HttpException/SocketException from Dio's ResponseBody.stream), while
  // never swallowing cancellations, TLS failures, HTTP errors, or integrity checks.
  static bool _shouldTryProxy(Object e) {
    if (e is UpdateException || e is TlsException) return false;
    if (e is SocketException || e is HttpException || e is TimeoutException) {
      return true;
    }
    if (e is DioException) {
      return switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => true,
        DioExceptionType.unknown =>
          e.error is SocketException ||
              e.error is HttpException ||
              e.error is TimeoutException,
        _ => false,
      };
    }
    return false;
  }

  Future<AppRelease?> fetchLatest({
    required List<String> supportedAbis,
    CancelToken? cancelToken,
  }) async {
    final url = 'https://api.github.com/repos/$repo/releases/latest';
    final res = await _withFallback(
      (dio) => dio.get<String>(
        url,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.plain,
          headers: const {'Accept': 'application/vnd.github+json'},
        ),
      ),
    );
    final raw = res.data;
    if (raw == null || raw.isEmpty) return null;
    final decoded = json.decode(raw);
    if (decoded is! Map) return null;
    return parseLatestRelease(
      decoded.cast<String, dynamic>(),
      supportedAbis: supportedAbis,
      repo: repo,
    );
  }

  /// Downloads [release] into [destPath] via a `.part` temp file, verifying
  /// redirect hosts, size, and SHA-256 digest.
  Future<File> downloadApk(
    AppRelease release,
    String destPath, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    void checkCancelled() {
      if (cancelToken?.isCancelled == true) {
        throw DioException.requestCancelled(
          requestOptions: RequestOptions(path: release.downloadUrl),
          reason: 'cancelled',
        );
      }
    }

    final dest = File(destPath);
    if (await _isCachedValid(dest, release)) {
      checkCancelled();
      return dest;
    }
    await dest.parent.create(recursive: true);
    final part = File('$destPath.part');
    if (part.existsSync()) {
      await part.delete();
    }

    try {
      await _withFallback(
        (dio) => _streamToFile(
          dio,
          release.downloadUrl,
          part,
          expectedSize: release.size,
          cancelToken: cancelToken,
          onProgress: onProgress,
        ),
      );
      checkCancelled();

      final actualSize = await part.length();
      if (release.size > 0 && actualSize != release.size) {
        throw const UpdateException('Downloaded APK size mismatch');
      }
      final actualHash = await _fileSha256(part);
      checkCancelled();
      if (actualHash != release.sha256) {
        throw const UpdateException('Downloaded APK checksum mismatch');
      }
      if (dest.existsSync()) {
        await dest.delete();
      }
      return await part.rename(destPath);
    } catch (_) {
      if (part.existsSync()) {
        await part.delete();
      }
      rethrow;
    }
  }

  Future<bool> _isCachedValid(File file, AppRelease release) async {
    if (!file.existsSync()) return false;
    final len = await file.length();
    if (release.size > 0 && len != release.size) return false;
    return await _fileSha256(file) == release.sha256;
  }

  // Follows redirects manually so every hop stays on HTTPS + trusted GitHub hosts.
  Future<void> _streamToFile(
    Dio dio,
    String initialUrl,
    File target, {
    required int expectedSize,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    if (target.existsSync()) {
      await target.delete();
    }
    var currentUrl = initialUrl;
    for (var hop = 0; hop < 6; hop++) {
      if (!isTrustedReleaseUrl(currentUrl)) {
        throw const UpdateException('Untrusted release download host');
      }
      final res = await dio.get<ResponseBody>(
        currentUrl,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(minutes: 5),
          followRedirects: false,
          validateStatus: (code) => code != null && code < 400,
        ),
      );
      final code = res.statusCode ?? 0;
      if (code >= 300 && code < 400) {
        final loc = res.headers.value('location');
        await res.data?.stream.drain<void>();
        if (loc == null || loc.isEmpty) {
          throw const UpdateException('Redirect without Location header');
        }
        currentUrl = Uri.parse(currentUrl).resolve(loc).toString();
        continue;
      }
      final body = res.data;
      if (body == null) {
        throw const UpdateException('Empty APK response body');
      }
      final headerLength =
          int.tryParse(res.headers.value('content-length') ?? '') ?? 0;
      final total = headerLength > 0 ? headerLength : expectedSize;
      final raf = await target.open(mode: FileMode.write);
      var received = 0;
      try {
        await for (final chunk in body.stream) {
          if (cancelToken?.isCancelled == true) {
            throw DioException.requestCancelled(
              requestOptions: res.requestOptions,
              reason: 'cancelled',
            );
          }
          received += chunk.length;
          if (received > maxApkDownloadBytes) {
            throw const UpdateException('APK exceeds size limit');
          }
          await raf.writeFrom(chunk);
          onProgress?.call(received, total);
        }
        await raf.flush();
      } finally {
        await raf.close();
      }
      return;
    }
    throw const UpdateException('Too many redirects while downloading APK');
  }

  static Future<String> _fileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}
