import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flint/common/common.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/update_plugin.dart';
import 'package:flutter/foundation.dart';

/// Why an update was refused, for the sentence the person reads.
enum UpdateFailure {
  /// A host or redirect outside the release page.
  untrusted,

  /// Larger than the release can be.
  tooLarge,

  /// Not what the release says it is: size, checksum or an empty body.
  damaged,

  /// The phone could not keep the file.
  storage,

  /// A request the app should not have made; nothing the person can act on.
  invalid,

  /// Android's developer verification needs a network it did not have.
  verificationOffline,

  /// Android's developer verification refused the update.
  verificationBlocked,

  /// The file is not a newer build of this app, signed as it is.
  notThisApp,

  /// Flint may not install apps.
  permission,

  /// Another install of the update is still running.
  busy,

  /// The phone blocked the install: a device policy, or a verifier.
  installBlocked,

  /// A build this phone cannot run.
  incompatible,

  /// Clashes with something installed: another app that declares the same
  /// permission or provider, say. Not a file that is not this app.
  conflict,
}

class UpdateException implements Exception {
  final UpdateFailure failure;

  /// English and technical: for the logs, never shown.
  final String detail;

  const UpdateException(this.failure, this.detail);

  @override
  String toString() => detail;
}

class DirectGetResponse {
  final int statusCode;
  final String body;

  const DirectGetResponse({required this.statusCode, required this.body});
}

class DirectDownloadResponse {
  final int statusCode;
  final int bytes;
  final String body;

  const DirectDownloadResponse({
    required this.statusCode,
    this.bytes = 0,
    this.body = '',
  });
}

/// Platform transport that binds update requests to the underlying physical
/// network (`NET_CAPABILITY_NOT_VPN`) so Flint's own VPN tunnel (e.g. a strict
/// `MATCH,REJECT` profile) never blocks update checks or APK downloads.
abstract interface class DirectHttpTransport {
  Future<DirectGetResponse> directGet({
    required String url,
    required Map<String, String> headers,
    CancelToken? cancelToken,
  });

  Future<DirectDownloadResponse> directDownload({
    required String url,
    required String destPath,
    required String userAgent,
    required int maxBytes,
    required int expectedSize,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  });
}

bool _never() => false;

class UpdateClient {
  final String repo;
  final String userAgent;
  final Dio? _injectedDio;
  final DirectHttpTransport? _directTransport;
  final Future<Dio?> Function()? _proxyDioFactory;

  /// Whether the app's own requests go through the VPN's tunnel now, with
  /// the core able to carry them (no config being applied).
  final bool Function() _throughTunnel;

  UpdateClient({
    this.repo = repository,
    required this.userAgent,
    Dio? dio,
    DirectHttpTransport? directTransport,
    Future<Dio?> Function()? proxyDioFactory,
    bool Function() throughTunnel = _never,
  }) : _injectedDio = dio,
       _throughTunnel = throughTunnel,
       _directTransport =
           directTransport ?? (dio == null ? updatePlugin : null),
       _proxyDioFactory = proxyDioFactory;

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'User-Agent': userAgent},
      ),
    );
    return dio;
  }

  Future<Dio?> _openProxyDio() async {
    final customFactory = _proxyDioFactory;
    if (customFactory != null) return customFactory();
    // With the VPN on, the app's own route is the tunnel, which the core
    // carries by the rules; off it, that route is the physical network the
    // first try took already.
    if (!_throughTunnel()) return null;
    return _buildDio();
  }

  Future<T> _runWithProxyFallback<T>({
    required Future<T> Function() runDirect,
    required Future<T> Function(Dio dio) runViaProxy,
    CancelToken? cancelToken,
  }) async {
    try {
      return await runDirect();
    } catch (e) {
      if (cancelToken?.isCancelled == true || !shouldTryProxy(e)) rethrow;
      final proxied = await _openProxyDio();
      if (proxied == null) rethrow;
      try {
        return await runViaProxy(proxied);
      } finally {
        if (_proxyDioFactory == null) {
          proxied.close();
        }
      }
    }
  }

  // Retry by the app's own route (the tunnel) on transport errors (including mid-stream
  // HttpException/SocketException from Dio's ResponseBody.stream or physical-
  // network failures on Android), while never swallowing cancellations, TLS
  // certificate failures, HTTP errors, or integrity checks.
  @visibleForTesting
  static bool shouldTryProxy(Object e) {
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

  static DioException _badResponse(String url, int statusCode, String body) {
    final options = RequestOptions(path: url);
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: options,
      response: Response<String>(
        requestOptions: options,
        statusCode: statusCode,
        data: body,
      ),
    );
  }

  static const _maxReleaseMetadataBytes = 2 * 1024 * 1024;
  static const _maxErrorBodyBytes = 4 * 1024;
  static const _errorPreviewTimeout = Duration(seconds: 3);

  static CancelToken _childToken(CancelToken? parent) {
    final child = CancelToken();
    if (parent != null) {
      if (parent.isCancelled) {
        child.cancel(parent.cancelError);
      } else {
        unawaited(
          parent.whenCancel.then((err) {
            if (!child.isCancelled) child.cancel(err);
          }),
        );
      }
    }
    return child;
  }

  // Dio 5.9's handleResponseStream does not attach an onCancel hook to its
  // sink; cancelling a per-hop CancelToken is what closes the underlying
  // ResponseBody and cancels the source stream subscription.
  static Future<void> _closeHopStream(
    ResponseBody? body,
    CancelToken hopToken,
  ) async {
    final sub = body?.stream.listen((_) {}, onError: (_) {});
    if (!hopToken.isCancelled) {
      hopToken.cancel('closed');
    }
    // Let Dio's whenCancel.whenComplete close the source before detaching.
    await Future<void>.delayed(Duration.zero);
    await sub?.cancel();
  }

  static String _singleRedirectLocation(Headers headers) {
    final values = headers['location'];
    if (values == null || values.isEmpty || values.first.isEmpty) {
      throw const UpdateException(
        UpdateFailure.untrusted,
        'Redirect without Location header',
      );
    }
    if (values.length > 1) {
      throw const UpdateException(
        UpdateFailure.untrusted,
        'Ambiguous redirect Location header',
      );
    }
    return values.first;
  }

  static Future<String> _readBoundedBody(
    ResponseBody? body, {
    required CancelToken hopToken,
    required int maxBytes,
    required bool truncate,
    required RequestOptions requestOptions,
    CancelToken? cancelToken,
  }) async {
    if (body == null) return '';
    final builder = BytesBuilder(copy: false);
    var total = 0;
    final iterator = StreamIterator<Uint8List>(body.stream);
    var abortedEarly = false;
    try {
      while (await iterator.moveNext()) {
        if (cancelToken?.isCancelled == true) {
          throw DioException.requestCancelled(
            requestOptions: requestOptions,
            reason: 'cancelled',
          );
        }
        final chunk = iterator.current;
        if (total + chunk.length > maxBytes) {
          abortedEarly = true;
          if (truncate) {
            final remaining = maxBytes - total;
            if (remaining > 0) {
              builder.add(chunk.sublist(0, remaining));
            }
            break;
          }
          throw const UpdateException(
            UpdateFailure.tooLarge,
            'Release metadata exceeds size limit',
          );
        }
        total += chunk.length;
        builder.add(chunk);
        if (truncate && total >= maxBytes) {
          abortedEarly = true;
          break;
        }
      }
    } finally {
      if (abortedEarly && !hopToken.isCancelled) {
        hopToken.cancel('closed');
        await Future<void>.delayed(Duration.zero);
      }
      await iterator.cancel();
    }
    return utf8.decode(builder.takeBytes(), allowMalformed: truncate);
  }

  static Future<String> _readErrorPreview(
    Response<ResponseBody> res,
    CancelToken hopToken,
    CancelToken? cancelToken,
  ) async {
    try {
      return await _readBoundedBody(
        res.data,
        hopToken: hopToken,
        maxBytes: _maxErrorBodyBytes,
        truncate: true,
        requestOptions: res.requestOptions,
        cancelToken: cancelToken,
      ).timeout(_errorPreviewTimeout);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel &&
          cancelToken?.isCancelled == true) {
        rethrow;
      }
      return '';
    } catch (e) {
      // The preview of an error body only adds to the message.
      commonPrint.log('update: error body unread: ${errorText(e)}');
      return '';
    } finally {
      if (!hopToken.isCancelled) {
        hopToken.cancel('closed');
        await Future<void>.delayed(Duration.zero);
      }
    }
  }

  // Follows redirects manually and caps body size so the Dio path enforces the
  // same trusted-host and memory bounds as Android's UpdateHttpClient.
  Future<String?> _fetchLatestViaDio(
    Dio dio,
    String initialUrl,
    CancelToken? cancelToken,
  ) async {
    var currentUrl = initialUrl;
    for (var hop = 0; hop < 6; hop++) {
      if (!isTrustedReleaseUrl(currentUrl)) {
        throw const UpdateException(
          UpdateFailure.untrusted,
          'Untrusted release metadata host',
        );
      }
      final hopToken = _childToken(cancelToken);
      final res = await dio.get<ResponseBody>(
        currentUrl,
        cancelToken: hopToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: const {'Accept': 'application/vnd.github+json'},
          followRedirects: false,
          validateStatus: (_) => true,
        ),
      );
      final code = res.statusCode ?? 0;
      if (code >= 300 && code < 400) {
        await _closeHopStream(res.data, hopToken);
        final loc = _singleRedirectLocation(res.headers);
        currentUrl = Uri.parse(currentUrl).resolve(loc).toString();
        continue;
      }
      if (code < 200 || code >= 300) {
        final preview = await _readErrorPreview(res, hopToken, cancelToken);
        throw _badResponse(currentUrl, code, preview);
      }
      if (res.data == null) return null;
      return _readBoundedBody(
        res.data,
        hopToken: hopToken,
        maxBytes: _maxReleaseMetadataBytes,
        truncate: false,
        requestOptions: res.requestOptions,
        cancelToken: cancelToken,
      );
    }
    throw const UpdateException(
      UpdateFailure.untrusted,
      'Too many redirects while fetching release metadata',
    );
  }

  // Canary builds are prereleases, which `/releases/latest` never returns;
  // they are read from the newest page of the release list instead.
  static const _canaryPageSize = 30;

  Future<AppRelease?> fetchLatest({
    required List<String> supportedAbis,
    UpdateChannel channel = UpdateChannel.stable,
    CancelToken? cancelToken,
  }) async {
    final url = switch (channel) {
      UpdateChannel.stable =>
        'https://api.github.com/repos/$repo/releases/latest',
      UpdateChannel.canary =>
        'https://api.github.com/repos/$repo/releases?per_page=$_canaryPageSize',
    };
    final injected = _injectedDio;
    final String? raw;
    if (injected != null) {
      raw = await _fetchLatestViaDio(injected, url, cancelToken);
    } else {
      final transport = _directTransport;
      raw = await _runWithProxyFallback<String?>(
        cancelToken: cancelToken,
        runDirect: () async {
          if (transport != null) {
            final res = await transport.directGet(
              url: url,
              headers: {
                'User-Agent': userAgent,
                'Accept': 'application/vnd.github+json',
              },
              cancelToken: cancelToken,
            );
            if (res.statusCode < 200 || res.statusCode >= 300) {
              throw _badResponse(url, res.statusCode, res.body);
            }
            return res.body;
          }
          final direct = _buildDio();
          try {
            return await _fetchLatestViaDio(direct, url, cancelToken);
          } finally {
            direct.close();
          }
        },
        runViaProxy: (dio) => _fetchLatestViaDio(dio, url, cancelToken),
      );
    }
    if (raw == null || raw.isEmpty) return null;
    final decoded = json.decode(raw);
    return switch (channel) {
      UpdateChannel.stable when decoded is Map => parseLatestRelease(
        decoded.cast<String, dynamic>(),
        supportedAbis: supportedAbis,
        repo: repo,
      ),
      UpdateChannel.canary when decoded is List => parseLatestCanaryRelease(
        decoded,
        supportedAbis: supportedAbis,
        repo: repo,
      ),
      _ => null,
    };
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
      final injected = _injectedDio;
      if (injected != null) {
        await _streamToFile(
          injected,
          release.downloadUrl,
          part,
          expectedSize: release.size,
          cancelToken: cancelToken,
          onProgress: onProgress,
        );
      } else {
        final transport = _directTransport;
        await _runWithProxyFallback<void>(
          cancelToken: cancelToken,
          runDirect: () async {
            if (transport != null) {
              final res = await transport.directDownload(
                url: release.downloadUrl,
                destPath: part.path,
                userAgent: userAgent,
                maxBytes: maxApkDownloadBytes,
                expectedSize: release.size,
                cancelToken: cancelToken,
                onProgress: onProgress,
              );
              if (res.statusCode < 200 || res.statusCode >= 300) {
                throw _badResponse(
                  release.downloadUrl,
                  res.statusCode,
                  res.body,
                );
              }
              return;
            }
            final direct = _buildDio();
            try {
              await _streamToFile(
                direct,
                release.downloadUrl,
                part,
                expectedSize: release.size,
                cancelToken: cancelToken,
                onProgress: onProgress,
              );
            } finally {
              direct.close();
            }
          },
          runViaProxy: (dio) {
            onProgress?.call(0, release.size);
            return _streamToFile(
              dio,
              release.downloadUrl,
              part,
              expectedSize: release.size,
              cancelToken: cancelToken,
              onProgress: onProgress,
            );
          },
        );
      }
      checkCancelled();

      final actualSize = await part.length();
      if (release.size > 0 && actualSize != release.size) {
        throw const UpdateException(
          UpdateFailure.damaged,
          'Downloaded APK size mismatch',
        );
      }
      final actualHash = await _fileSha256(part);
      checkCancelled();
      if (actualHash != release.sha256) {
        throw const UpdateException(
          UpdateFailure.damaged,
          'Downloaded APK checksum mismatch',
        );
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
        throw const UpdateException(
          UpdateFailure.untrusted,
          'Untrusted release download host',
        );
      }
      final hopToken = _childToken(cancelToken);
      final res = await dio.get<ResponseBody>(
        currentUrl,
        cancelToken: hopToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(minutes: 5),
          followRedirects: false,
          validateStatus: (_) => true,
        ),
      );
      final code = res.statusCode ?? 0;
      if (code >= 300 && code < 400) {
        await _closeHopStream(res.data, hopToken);
        final loc = _singleRedirectLocation(res.headers);
        currentUrl = Uri.parse(currentUrl).resolve(loc).toString();
        continue;
      }
      if (code < 200 || code >= 300) {
        final preview = await _readErrorPreview(res, hopToken, cancelToken);
        throw _badResponse(currentUrl, code, preview);
      }
      final body = res.data;
      if (body == null) {
        throw const UpdateException(
          UpdateFailure.damaged,
          'Empty APK response body',
        );
      }
      final headerLength =
          int.tryParse(res.headers.value('content-length') ?? '') ?? 0;
      final total = headerLength > 0 ? headerLength : expectedSize;
      final raf = await target.open(mode: FileMode.write);
      var received = 0;
      var abortedEarly = false;
      try {
        await for (final chunk in body.stream) {
          if (cancelToken?.isCancelled == true) {
            abortedEarly = true;
            throw DioException.requestCancelled(
              requestOptions: res.requestOptions,
              reason: 'cancelled',
            );
          }
          received += chunk.length;
          if (received > maxApkDownloadBytes) {
            abortedEarly = true;
            throw const UpdateException(
              UpdateFailure.tooLarge,
              'APK exceeds size limit',
            );
          }
          await raf.writeFrom(chunk);
          onProgress?.call(received, total);
        }
        await raf.flush();
      } finally {
        if (abortedEarly && !hopToken.isCancelled) {
          hopToken.cancel('closed');
        }
        await raf.close();
      }
      return;
    }
    throw const UpdateException(
      UpdateFailure.untrusted,
      'Too many redirects while downloading APK',
    );
  }

  static Future<String> _fileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}
