import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flint/common/common.dart';
import 'package:flint/common/own_probe.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/state.dart';
import 'package:flutter/cupertino.dart';

/// [Request.checkIp]'s error while a config is being applied: try again
/// once it is.
const checkIpBusy = 'config is being applied';

class Request {
  late final Dio dio;
  late final Dio _clashDio;
  String? userAgent;

  Request() {
    dio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    _clashDio = Dio();
    // The setting as it is at each request, not when the client was made.
    _clashDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) =>
            handler.next(withUserAgent(options, appController.ua)),
      ),
    );
  }

  /// Lets go of the connections kept open, as one made before the VPN came
  /// up, or while it ran, would go on by the route it was made on. New
  /// requests get new ones; a request under way ends on its own.
  void dropConnections() {
    for (final client in [dio, _clashDio]) {
      client.httpClientAdapter.close();
      client.httpClientAdapter = IOHttpClientAdapter();
    }
  }

  Never _throwProfileRequestError(
    String source,
    Object error, {
    required bool subscription,
  }) {
    commonPrint.log('$source error ${errorText(error)}');
    final message = describeNetworkError(error, subscription: subscription);
    if (message == null) throw error;
    throw NetworkFailure(
      message,
      status: error is DioException ? error.response?.statusCode : null,
    );
  }

  // Follows redirects manually so identity headers (x-hwid, Authorization) are
  // stripped on a cross-host hop and never leak to another origin (see
  // [redirectSafeHeaders]).
  Future<Response<T>> _fetch<T>(
    String url,
    ResponseType responseType,
    Map<String, String>? headers,
  ) async {
    var currentUrl = url;
    var currentHeaders = headers;
    for (var i = 0; i < 5; i++) {
      final appPlugin = app;
      if (appPlugin != null &&
          await isLocalNetworkHost(Uri.parse(currentUrl).host)) {
        await appPlugin.requestLocalNetworkPermission();
      }
      final res = await _clashDio
          .get<T>(
            currentUrl,
            options: Options(
              responseType: responseType,
              sendTimeout: profileRequestTimeoutDuration,
              receiveTimeout: profileRequestTimeoutDuration,
              headers: currentHeaders,
              followRedirects: false,
              validateStatus: (s) => s != null && s < 400,
            ),
          )
          .timeout(profileRequestTimeoutDuration);
      final code = res.statusCode ?? 0;
      final location = res.headers.value('location');
      if (code >= 300 && code < 400 && location != null) {
        final from = Uri.parse(currentUrl);
        final to = from.resolve(location);
        currentHeaders = redirectSafeHeaders(currentHeaders, from, to);
        currentUrl = to.toString();
        continue;
      }
      return res;
    }
    throw appLocalizations.networkException;
  }

  /// [subscription]: the file is a subscription, and its failure is told
  /// as one.
  Future<Response<Uint8List>> getFileResponseForUrl(
    String url, {
    Map<String, String>? headers,
    bool subscription = false,
  }) async {
    try {
      return await _fetch<Uint8List>(url, ResponseType.bytes, headers);
    } catch (e) {
      _throwProfileRequestError(
        'getFileResponseForUrl',
        e,
        subscription: subscription,
      );
    }
  }

  /// [subscription]: as for [getFileResponseForUrl].
  Future<Response<String>> getTextResponseForUrl(
    String url, {
    Map<String, String>? headers,
    bool subscription = false,
  }) async {
    try {
      return await _fetch<String>(url, ResponseType.plain, headers);
    } catch (e) {
      _throwProfileRequestError(
        'getTextResponseForUrl',
        e,
        subscription: subscription,
      );
    }
  }

  Future<MemoryImage?> getImage(String url) async {
    if (url.isEmpty) return null;
    final response = await dio.get<Uint8List>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) return null;
    return MemoryImage(data);
  }

  final Map<String, IpInfo Function(Map<String, dynamic>)> _ipInfoSources = {
    'https://ipwho.is': IpInfo.fromIpWhoIsJson,
    'https://api.myip.com': IpInfo.fromMyIpJson,
    'https://ipapi.co/json': IpInfo.fromIpApiCoJson,
    'https://ident.me/json': IpInfo.fromIdentMeJson,
    'https://api.ip.sb/geoip': IpInfo.fromIpSbJson,
    'https://ipinfo.io/json': IpInfo.fromIpInfoIoJson,
  };

  // [onNativeProbe] learns whether the answer came from the core's own probe
  // (true) or from the fallback requests, whose route it cannot tell.
  Future<Result<IpInfo?>> checkIp({
    CancelToken? cancelToken,
    void Function(bool native)? onNativeProbe,
  }) async {
    // VPN on  → JNI probe (mode-aware target, bypasses user rules).
    // VPN off → 6-source dio fallback below (direct system path).
    if (appController.isStart) {
      try {
        final raw = await coreController.probeCurrentProxyIp(
          mode: appController.mode.name,
        );
        if (raw.isNotEmpty) {
          final data = json.decode(raw) as Map<String, dynamic>;
          onNativeProbe?.call(true);
          if (data['status'] == 'REJECT') {
            return Result.success(IpInfo.rejected());
          }
          return Result.success(IpInfo.fromIpInfoIoJson(data));
        }
      } catch (e) {
        commonPrint.log('probeCurrentProxyIp fallback: ${errorText(e)}');
      }
      // While a config is applied the fallback below goes direct, and its
      // answer would pass for the tunnel's: say there is none yet.
      if (globalState.bootstrappingConfig) return Result.error(checkIpBusy);
      // Without the tunnel («Только порт») the sites below see the phone's
      // own address, which is not the one of the proxy.
      if (!OwnRoute.tunnel) return Result.success(null);
    }

    onNativeProbe?.call(false);
    return _askSites(cancelToken);
  }

  /// The exit of the app's own request (with the VPN on, by the tunnel) and
  /// that of the core's probe, and what they say of the route together
  /// ([routeOfCheck]).
  Future<({Result<IpInfo?> result, CheckRoute route})> checkRoute({
    CancelToken? cancelToken,
  }) async {
    if (!appController.isStart || !OwnRoute.tunnel) {
      final result = await checkIp(cancelToken: cancelToken);
      _logCheck(result, CheckRoute.none);
      return (result: result, route: CheckRoute.none);
    }
    final Future<IpInfo?> core = coreController
        .probeCurrentProxyIp(mode: appController.mode.name)
        .then<IpInfo?>((raw) {
          if (raw.isEmpty) return null;
          final data = json.decode(raw) as Map<String, dynamic>;
          return data['status'] == 'REJECT'
              ? IpInfo.rejected()
              : IpInfo.fromIpInfoIoJson(data);
        })
        .catchError((Object e) {
          commonPrint.log('probeCurrentProxyIp failed: ${errorText(e)}');
          return null;
        });
    final first = _ownCheck();
    final coreIp = await core;
    var own = await first;
    // Right after the tunnel comes up a probe may fail before the phone
    // routes by it: once more, a moment later, before calling it dead.
    if (retriesOwnProbe(core: coreIp, probe: own.probe)) {
      await Future<void>.delayed(ownProbeRetryWait);
      own = await _ownCheck();
    }
    final (:probe, :seen) = own;
    if (cancelToken?.isCancelled ?? false) {
      return (
        result: Result<IpInfo?>.error('cancelled'),
        route: CheckRoute.none,
      );
    }
    if (globalState.bootstrappingConfig) {
      final busy = Result<IpInfo?>.error(checkIpBusy);
      _logCheck(busy, CheckRoute.none);
      return (result: busy, route: CheckRoute.none);
    }
    final (shown, route) = routeOfCheck(
      core: coreIp,
      app: probe?.info,
      seen: seen,
    );
    final result = Result.success(shown);
    _logCheck(result, route);
    return (result: result, route: route);
  }

  // The app's own probe, by the tunnel, and whether the core listed its
  // very connection, which is what proves the tunnel carried it; null when
  // the list could not be read. The list is read while the probe runs too:
  // a site that closes the connection on its answer leaves it there only so
  // long.
  Future<({OwnProbe? probe, bool? seen})> _ownCheck() async {
    var probing = true;
    var listed = true;
    final connections = <String, TrackerInfo>{};
    Future<void> read() async {
      for (final c in await coreController.getConnections()) {
        connections[c.id] = c;
      }
    }

    final watching = () async {
      while (probing && listed) {
        try {
          await read();
        } catch (_) {
          listed = false;
        }
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
    }();
    final failures = <String>[];
    final probe = await probeOwnExit(
      _ipInfoSources,
      failed: failures.add,
    ).whenComplete(() => probing = false);
    await watching;
    if (probe == null) {
      // What kind of failure, not where: diagnosable, and the person's own.
      commonPrint.log('checkIp own probe failed: ${failureCounts(failures)}');
      return (probe: null, seen: null);
    }
    bool? seen;
    try {
      // An answer that keeps its connection open is listed a while yet.
      if (listed) {
        await read();
        for (var tries = 0; ; tries++) {
          if (coreListsProbe(connections.values.toList(), probe)) {
            seen = true;
            break;
          }
          if (tries == 2) {
            seen = false;
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await read();
        }
      }
    } catch (_) {
      seen = null;
    } finally {
      probe.client.close(force: true);
    }
    return (probe: probe, seen: seen);
  }

  // One line for every check, Home's and the onboarding's: the outcome
  // only, as the address and the place are the person's.
  void _logCheck(Result<IpInfo?> result, CheckRoute route) =>
      commonPrint.log('checkIp ${checkIpOutcome(result, route: route)}');

  Future<Result<IpInfo?>> _askSites(CancelToken? cancelToken) async {
    var failureCount = 0;
    final token = cancelToken ?? CancelToken();
    final futures = _ipInfoSources.entries.map((source) async {
      final Completer<Result<IpInfo?>> completer = Completer();
      void handleFailRes() {
        if (!completer.isCompleted && failureCount == _ipInfoSources.length) {
          completer.complete(Result.success(null));
        }
      }

      final future = _clashDio
          .get<Map<String, dynamic>>(
            source.key,
            cancelToken: token,
            options: Options(responseType: ResponseType.json),
          )
          .timeout(const Duration(seconds: 10));
      unawaited(
        future
            .then((res) {
              if (res.statusCode == HttpStatus.ok && res.data != null) {
                completer.complete(Result.success(source.value(res.data!)));
                return;
              }
              failureCount++;
              handleFailRes();
            })
            .catchError((e) {
              failureCount++;
              if (e is DioException && e.type == DioExceptionType.cancel) {
                completer.complete(Result.error('cancelled'));
              }
              handleFailRes();
            }),
      );
      return completer.future;
    });
    final res = await Future.any(futures);
    token.cancel();
    return res;
  }

  // Same _clashDio as checkIp: routed through the VPN's proxy when it is on,
  // so the sources see the tunnel's exit IP, not the device's own.
  Future<IpQualityReport> checkIpQuality(
    String ip, {
    CancelToken? cancelToken,
  }) {
    return lookupIpQuality(_clashDio, ip, cancelToken: cancelToken);
  }

  Future<bool> pingHelper() async {
    try {
      final response = await dio
          .get(
            'http://$localhost:$helperPort/ping',
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(const Duration(milliseconds: 2000));
      if (response.statusCode != HttpStatus.ok) {
        return false;
      }
      return (response.data as String) == globalState.coreSHA256;
    } catch (_) {
      return false;
    }
  }

  Future<bool> startCoreByHelper(String arg) async {
    try {
      final response = await dio
          .post(
            'http://$localhost:$helperPort/start',
            data: json.encode({'path': appPath.corePath, 'arg': arg}),
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(const Duration(milliseconds: 2000));
      if (response.statusCode != HttpStatus.ok) {
        return false;
      }
      final data = response.data as String;
      return data.isEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> stopCoreByHelper() async {
    try {
      final response = await dio
          .post(
            'http://$localhost:$helperPort/stop',
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(const Duration(milliseconds: 2000));
      if (response.statusCode != HttpStatus.ok) {
        return false;
      }
      final data = response.data as String;
      return data.isEmpty;
    } catch (_) {
      return false;
    }
  }
}

// Identity headers the core strips on a cross-host redirect so they never leak
// to another origin. x-hwid is a device id (set by the Happ module, but the
// core owns the strip list so it depends on no module symbol).
const _identityHeaders = {'x-hwid', 'authorization'};

// Headers safe to carry to [to] when a request to [from] redirects: on a
// cross-host hop the identity headers are dropped.
Map<String, String>? redirectSafeHeaders(
  Map<String, String>? headers,
  Uri from,
  Uri to,
) {
  if (headers == null || from.host == to.host) return headers;
  return Map<String, String>.from(headers)
    ..removeWhere((k, _) => _identityHeaders.contains(k.toLowerCase()));
}

final request = Request();

/// A download that failed on the way, not on what came back; reads as
/// [message].
class NetworkFailure implements Exception {
  final String message;

  /// The HTTP status the server answered with, if it answered.
  final int? status;

  const NetworkFailure(this.message, {this.status});

  @override
  String toString() => message;
}

/// Maps a transport-level failure to a user-facing message. Returns null only
/// for a deliberate cancel, which callers handle by type — everything else
/// (including connectionError, the everyday "no internet" case, which used to
/// surface as a raw DioException dump) reads as a human sentence.
String? describeNetworkError(
  Object error, {
  bool subscription = false,
  bool? throughVpn,
}) {
  // Through the VPN the phone's network is the tunnel's, which the core
  // answers for: a connection to a subscription it could not take on to the
  // server breaks off, before an answer or during TLS, and the server is what
  // is out of reach, not the phone's network.
  String lost() => subscription && (throughVpn ?? OwnRoute.tunnel)
      ? appLocalizations.subscriptionUnreachable
      : appLocalizations.networkException;
  String? broke(Object? cause) => switch (cause) {
    TimeoutException() || SocketException() || HttpException() => lost(),
    TlsException() when _brokeOff(cause) => lost(),
    TlsException() => appLocalizations.networkException,
    _ => null,
  };
  if (broke(error) case final text?) return text;
  if (error is! DioException) {
    return appLocalizations.unknownNetworkError;
  }
  return switch (error.type) {
    DioExceptionType.cancel => null,
    DioExceptionType.unknown =>
      broke(error.error) ?? appLocalizations.unknownNetworkError,
    DioExceptionType.badResponse => _describeBadResponse(error),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => broke(error.error) ?? lost(),
    DioExceptionType.badCertificate => appLocalizations.networkException,
  };
}

// A TLS failure that is the connection breaking off, not a certificate
// refused: a handshake the other side closed.
bool _brokeOff(TlsException error) =>
    error is! CertificateException &&
    !'${error.osError?.message ?? ''} ${error.message}'.toUpperCase().contains(
      'CERTIFICATE',
    );

const _networkErrorBodyPreviewLimit = 200;

// The subscription URL carries an auth token in its path/query, so it is
// never shown; a status + body preview is enough to tell users what failed.
String _describeBadResponse(DioException error) {
  final statusCode = error.response?.statusCode;
  final summary = statusCode == null
      ? appLocalizations.networkException
      : appLocalizations.serverHttpError(statusCode);
  final body = _responseBodyPreview(
    error.response?.data,
    error.requestOptions.uri,
  );
  if (body == null) return summary;
  return '$summary\n$body';
}

// Masks before truncating: a cut would leave a token fragment the mask no longer matches.
String? _responseBodyPreview(Object? data, Uri requestUrl) {
  final String text;
  if (data is Uint8List) {
    try {
      text = utf8.decode(data);
    } on FormatException {
      return null;
    }
  } else if (data is String) {
    text = data;
  } else if (data is Map || data is List) {
    text = jsonEncode(data);
  } else {
    return null;
  }
  final trimmed = _maskRequestUrl(text.trim(), requestUrl);
  if (trimmed.isEmpty) return null;
  return trimmed.length > _networkErrorBodyPreviewLimit
      ? '${trimmed.substring(0, _networkErrorBodyPreviewLimit)}…'
      : trimmed;
}

// A token can sit in the path or the query, and a server may echo any piece
// of the URL back; every piece that could carry one is masked, longest first.
String _maskRequestUrl(String body, Uri requestUrl) {
  final url = requestUrl.toString();
  final secrets =
      {
          url,
          url.split('?').first,
          if (requestUrl.hasQuery) requestUrl.query,
          if (requestUrl.path.length > 1) requestUrl.path,
          for (final piece in [
            ...requestUrl.pathSegments,
            ...requestUrl.queryParametersAll.values.expand((v) => v),
          ])
            if (piece.length >= _maskedPieceMinLength) piece,
        }.where((secret) => secret.isNotEmpty).toList()
        ..sort((a, b) => b.length.compareTo(a.length));
  var result = body;
  for (final secret in secrets) {
    result = result.replaceAll(secret, '[url]');
  }
  return result;
}

// Shorter pieces are words like `api` or flags like `1`; masking them would garble the body.
const _maskedPieceMinLength = 6;

/// A failed update of the subscription at [url] for the log: its host, what
/// kind of failure it was and the status the server answered with. Nothing
/// it said, nor the rest of the address, which is as good as a password.
String updateFailureText(String url, Object failure) {
  final host = Uri.tryParse(url)?.host ?? '';
  final what = switch (failure) {
    NetworkFailure(:final status?) => 'HTTP $status',
    DioException(response: Response(:final statusCode?)) => 'HTTP $statusCode',
    NetworkFailure() ||
    DioException() ||
    SocketException() ||
    HttpException() ||
    TlsException() ||
    TimeoutException() => 'network error',
    String() => 'refused',
    _ => 'failed',
  };
  return 'subscription ${host.isEmpty ? '' : '$host '}not updated: $what';
}

/// [options] with [userAgent], unless the request names one itself.
RequestOptions withUserAgent(RequestOptions options, String userAgent) {
  final named = options.headers.keys.any(
    (k) => k.toLowerCase() == HttpHeaders.userAgentHeader,
  );
  if (!named) options.headers[HttpHeaders.userAgentHeader] = userAgent;
  return options;
}

/// What an IP check shows, and how its answer came: whether the app's own
/// probe ([app], its answer) got through, and whether the core listed its
/// very connection ([seen], [coreListsProbe]; null when the core's list could
/// not be read). The core's own probe ([core]) tells only that the core reaches out
/// at all, for a tunnel that passes nothing; which exit either took does
/// not matter, as a profile may send sites to different ones.
(IpInfo?, CheckRoute) routeOfCheck({IpInfo? core, IpInfo? app, bool? seen}) {
  if (core != null && core.isRejected) return (core, CheckRoute.viaCore);
  if (app == null) {
    return core == null
        ? (null, CheckRoute.none)
        : (core, CheckRoute.tunnelBroken);
  }
  return switch (seen) {
    true => (app, CheckRoute.viaCore),
    false => (app, CheckRoute.around),
    null => (app, CheckRoute.unconfirmed),
  };
}

/// How an IP check ended, for the log: by the route its answer took
/// ([route]), never «ok» for a tunnel that passed nothing.
String checkIpOutcome(
  Result<IpInfo?> res, {
  CheckRoute route = CheckRoute.none,
}) => res.isError
    ? (res.message == checkIpBusy ? 'busy' : 'failed')
    : switch ((res.data, route)) {
        (null, _) => 'no answer',
        (final IpInfo info, _) when info.isRejected => 'blocked',
        (_, CheckRoute.viaCore) => 'ok via tunnel',
        (_, CheckRoute.tunnelBroken) => 'tunnel passes no traffic',
        (_, CheckRoute.around) => 'answered outside VPN',
        (_, CheckRoute.unconfirmed) => 'answered, route not confirmed',
        (_, CheckRoute.none) => 'ok',
      };

/// What a finished IP check leaves. No answer is a result too: the check
/// failed, it is not still running.

/// How long the check waits before its second probe.
const ownProbeRetryWait = Duration(milliseconds: 1500);

/// Whether the check probes once more before calling the tunnel dead: the
/// app's probe got no answer while the core reaches out.
bool retriesOwnProbe({IpInfo? core, OwnProbe? probe}) =>
    probe == null && core != null && !core.isRejected;

/// «timeout ×3, status 429 ×1»: the kinds of [failures], counted.
String failureCounts(List<String> failures) {
  if (failures.isEmpty) return 'none';
  final counts = <String, int>{};
  for (final f in failures) {
    counts[f] = (counts[f] ?? 0) + 1;
  }
  return [for (final e in counts.entries) '${e.key} ×${e.value}'].join(', ');
}
