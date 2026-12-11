import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flint/common/common.dart';
import 'package:flint/common/own_probe.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';

/// [Request.checkIp]'s error while a config is being applied: try again
/// once it is.
const checkIpBusy = 'config is being applied';

/// What the app's own requests read of the app's run, at each request. The
/// client is reached from code outside the provider graph (the ingest
/// pipeline), so the graph hands it this ([Request.attach]).
abstract interface class RunView {
  /// The User-Agent of a subscription's request.
  String get userAgent;

  bool get isStart;

  Mode get mode;

  /// A profile's apply is rebuilding the core's config.
  bool get applyingConfig;

  /// The VPN's tunnel takes the app's requests (`OwnRoute.tunnel`).
  bool get tunnel;
}

// Before the app attaches its run: stopped, and the app's name for a client.
class _NoRun implements RunView {
  const _NoRun();

  @override
  String get userAgent => appName;

  @override
  bool get isStart => false;

  @override
  Mode get mode => Mode.rule;

  @override
  bool get applyingConfig => false;

  @override
  bool get tunnel => false;
}

class Request {
  late final Dio dio;
  late final Dio _clashDio;
  RunView _run = const _NoRun();

  /// Reads the app's run from [run] from now on; null goes back to none.
  void attach(RunView? run) => _run = run ?? const _NoRun();

  Request() {
    dio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    _clashDio = Dio();
    // The setting as it is at each request, not when the client was made.
    _clashDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) =>
            handler.next(withUserAgent(options, _run.userAgent)),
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
    final message = describeNetworkError(
      error,
      subscription: subscription,
      throughVpn: _run.tunnel,
    );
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

  final Map<String, IpInfo Function(Map<String, dynamic>)> _ipInfoSources = {
    'https://ipwho.is': IpInfo.fromIpWhoIsJson,
    'https://api.myip.com': IpInfo.fromMyIpJson,
    'https://ipapi.co/json': IpInfo.fromIpApiCoJson,
    'https://ident.me/json': IpInfo.fromIdentMeJson,
    'https://api.ip.sb/geoip': IpInfo.fromIpSbJson,
    'https://ipinfo.io/json': IpInfo.fromIpInfoIoJson,
  };

  Future<Result<IpInfo?>> checkIp({CancelToken? cancelToken}) async {
    // Running (tunnel or port only) → the core's probe (mode-aware target,
    // bypasses user rules: its exit, never a route). Stopped → the sites
    // below, direct.
    if (_run.isStart) {
      try {
        final info = _coreProbeInfo(
          await coreController.probeCurrentProxyIp(mode: _run.mode.name),
        );
        if (info != null) return Result.success(info);
      } catch (e) {
        commonPrint.log('probeCurrentProxyIp fallback: ${errorText(e)}');
      }
      // While a config is applied the fallback below goes direct, and its
      // answer would pass for the tunnel's: say there is none yet.
      if (_run.applyingConfig) return Result.error(checkIpBusy);
      // Without the tunnel («Только порт») the sites below see the phone's
      // own address, which is not the one of the proxy.
      if (!_run.tunnel) return Result.success(null);
    }

    return _askSites(cancelToken);
  }

  // The exit the core's probe answered, null when it answered nothing.
  IpInfo? _coreProbeInfo(String raw) {
    if (raw.isEmpty) return null;
    final data = json.decode(raw) as Map<String, dynamic>;
    return data['status'] == 'REJECT'
        ? IpInfo.rejected()
        : IpInfo.fromIpInfoIoJson(data);
  }

  final _checkTurns = CheckTurns();

  /// The exit of the app's own request (with the VPN on, by the tunnel) and
  /// that of the core's probe, and what they say of the route together
  /// ([routeOfCheck]). Checks run one at a time ([CheckTurns]): [onTurn]
  /// hears when this one starts, after any other has ended; one cancelled
  /// meanwhile, or whose run state changed (the VPN went on or off), sends
  /// nothing. [onAppAnswer] hears how long the app's own
  /// probe took to its answer, from the start of the check.
  Future<({Result<IpInfo?> result, CheckRoute route})> checkRoute({
    CancelToken? cancelToken,
    void Function(Duration took)? onAppAnswer,
    void Function()? onTurn,
  }) {
    // A check asked for one route answers for it only: the VPN going on or
    // off while it waited for its turn, or while it ran, ends it.
    ({Result<IpInfo?> result, CheckRoute route}) cancelled() =>
        (result: Result<IpInfo?>.error('cancelled'), route: CheckRoute.none);
    return _checkTurns.takeFor(() => (_run.isStart, _run.tunnel), () async {
      if (cancelToken?.isCancelled ?? false) return cancelled();
      onTurn?.call();
      return _checkRoute(cancelToken: cancelToken, onAppAnswer: onAppAnswer);
    }, stale: cancelled);
  }

  Future<({Result<IpInfo?> result, CheckRoute route})> _checkRoute({
    CancelToken? cancelToken,
    void Function(Duration took)? onAppAnswer,
  }) async {
    final watch = Stopwatch()..start();
    Future<OwnCheck> appProbe() =>
        _ownCheck(answered: (_) => onAppAnswer?.call(watch.elapsed));
    if (!_run.isStart || !_run.tunnel) {
      final result = await checkIp(cancelToken: cancelToken);
      _logCheck(result, CheckRoute.none);
      return (result: result, route: CheckRoute.none);
    }
    final Future<IpInfo?> core = coreController
        .probeCurrentProxyIp(mode: _run.mode.name)
        .then<IpInfo?>(_coreProbeInfo)
        .catchError((Object e) {
          commonPrint.log('probeCurrentProxyIp failed: ${errorText(e)}');
          return null;
        });
    final first = appProbe();
    final coreIp = await core;
    // Right after the tunnel comes up a probe may fail before the phone
    // routes by it: once more, a moment later, before calling it dead.
    final (:probe, :seen, :listed) = await ownCheckAgain(
      first: await first,
      core: coreIp,
      check: appProbe,
      cancelToken: cancelToken,
    );
    if (cancelToken?.isCancelled ?? false) {
      return (
        result: Result<IpInfo?>.error('cancelled'),
        route: CheckRoute.none,
      );
    }
    if (_run.applyingConfig) {
      final busy = Result<IpInfo?>.error(checkIpBusy);
      _logCheck(busy, CheckRoute.none);
      return (result: busy, route: CheckRoute.none);
    }
    final (shown, route) = routeOfCheck(
      core: coreIp,
      app: probe?.info,
      appAddress: probe?.localAddress,
      seen: seen,
      exit: listed != null ? chainExit(listed, await _proxyTypes()) : null,
    );
    final result = Result.success(shown);
    _logCheck(result, route);
    return (result: result, route: route);
  }

  // The adapter types of the core's proxies; none when it cannot tell, and
  // then only the built-in names are known.
  Future<Map<String, CoreProxy>> _proxyTypes() async {
    try {
      return await coreController.getProxyTypes();
    } catch (e) {
      commonPrint.log('getProxyTypes failed: ${errorText(e)}');
      return const {};
    }
  }

  Future<OwnCheck> _ownCheck({void Function(OwnProbe probe)? answered}) =>
      ownCheck(
        probe: (failed) =>
            probeOwnExit(_ipInfoSources, failed: failed).then((probe) {
              if (probe != null) answered?.call(probe);
              return probe;
            }),
        connections: coreController.getConnections,
        log: commonPrint.log,
      );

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

  // The same client as the sites of checkIp: with the VPN on it goes through
  // the tunnel, so the sources see the tunnel's exit IP, not the device's own.
  Future<IpQualityReport> checkIpQuality(
    String ip, {
    CancelToken? cancelToken,
  }) {
    return lookupIpQuality(_clashDio, ip, cancelToken: cancelToken);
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
/// (including connectionError, the everyday "no internet" case) reads as a
/// human sentence.
String? describeNetworkError(
  Object error, {
  bool subscription = false,
  bool throughVpn = false,
}) {
  // Through the VPN the phone's network is the tunnel's, which the core
  // answers for: a connection to a subscription it could not take on to the
  // server breaks off, before an answer or during TLS, and the server is what
  // is out of reach, not the phone's network.
  String lost() => subscription && throughVpn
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
    DioExceptionType.transformTimeout ||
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
/// probe ([app], its answer) got through, whether the core listed its very
/// connection ([seen], [listedProbe]; null when the core's list could not be
/// read), and where the core sent that connection ([exit], [chainExit], by
/// the person's rules): out directly is not through the VPN. An answer the
/// core listed is the route, or unconfirmed without a known exit, whatever
/// the core's own probe met: a profile with `MATCH,REJECT` may let the
/// check's site through. The
/// core's own probe ([core]) skips the rules, so its exit and route tell only
/// that the core reaches out at all (or that the default route blocks).
/// What shows an answer went around the tunnel is the app's socket itself:
/// one whose local address ([appAddress]) is not the tunnel's did not enter
/// it. A connection gone from the core's list proves nothing, and neither
/// does an exit other than the core probe's: a rule may send the check's
/// site to another proxy than the default route.
(IpInfo?, CheckRoute) routeOfCheck({
  IpInfo? core,
  IpInfo? app,
  String? appAddress,
  bool? seen,
  ChainExit? exit,
}) {
  if (app != null && seen == true) {
    switch (exit) {
      case ChainExit.proxy:
        return (app, CheckRoute.viaCore);
      case ChainExit.direct:
        return (app, CheckRoute.direct);
      // Listed and answered, by a node not told apart: the tunnel carried
      // it, whatever the core's own probe met (`MATCH,REJECT`).
      case ChainExit.block || null:
        return (app, CheckRoute.unconfirmed);
    }
  }
  if (core != null && core.isRejected) return (core, CheckRoute.viaCore);
  if (app == null) {
    return core == null
        ? (null, CheckRoute.none)
        : (core, CheckRoute.tunnelBroken);
  }
  if (seen != true && _outsideTunnel(appAddress)) {
    return (app, CheckRoute.around);
  }
  return (app, CheckRoute.unconfirmed);
}

// A local address that is known and not the tunnel's.
bool _outsideTunnel(String? address) {
  if (address == null) return false;
  final ip = InternetAddress.tryParse(address);
  return ip != null && !inTunnelSubnet(ip.address);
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
        (_, CheckRoute.direct) => 'ok via tunnel, out directly',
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
/// app's probe got no answer, and the default route does not block. The
/// core's own probe is not waited for: it asks a single site, which may
/// refuse it (HTTP 429) while the tunnel works, and right after the tunnel
/// comes up Android resets the app's first connections.
bool retriesOwnProbe({IpInfo? core, OwnProbe? probe}) =>
    probe == null && !(core?.isRejected ?? false);

/// [first], or the app's probe once more after [wait] when
/// [retriesOwnProbe] says so. A check cancelled before or during the pause
/// (the VPN went off or on meanwhile) sends nothing more.
Future<OwnCheck> ownCheckAgain({
  required OwnCheck first,
  required Future<OwnCheck> Function() check,
  IpInfo? core,
  CancelToken? cancelToken,
  Duration wait = ownProbeRetryWait,
}) async {
  bool cancelled() => cancelToken?.isCancelled ?? false;
  if (cancelled() || !retriesOwnProbe(core: core, probe: first.probe)) {
    return first;
  }
  await Future<void>.delayed(wait);
  if (cancelled()) return first;
  return check();
}
