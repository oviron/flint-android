import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/http.dart';
import 'package:flint/common/request.dart';
import 'package:flint/core/interface.dart' show CoreNoAnswer;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flint/manager/global_proxy_watchdog_manager.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  bool closed = false;

  @override
  void close({bool force = false}) => closed = true;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => throw UnimplementedError();
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('ru')));

  test('the app goes to a site itself, by the phone\'s route', () async {
    final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => site.close(force: true));
    final seen = <HttpHeaders>[];
    final asked = <String>[];
    site.listen((r) {
      seen.add(r.headers);
      asked.add(r.uri.toString());
      r.response.close();
    });
    final client = FlintHttpOverrides().createHttpClient(null);
    addTearDown(client.close);
    final response = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:${site.port}/sub/token'),
    )).close();
    expect(response.statusCode, 200);
    // Asked as a site is, not as a proxy is.
    expect(asked, ['/sub/token']);
    expect(seen.single.value('proxy-authorization'), isNull);
  });

  test('a server out of reach through the VPN is said to be so', () async {
    final request = RequestOptions(path: 'https://sub.example/');
    final failures = <Object>[
      const SocketException('Connection reset by peer'),
      const HttpException('Connection closed before full header was received'),
      DioException(
        requestOptions: request,
        error: const SocketException('Connection reset by peer'),
      ),
      DioException.connectionError(requestOptions: request, reason: 'reset'),
      DioException.connectionTimeout(
        requestOptions: request,
        timeout: const Duration(seconds: 1),
      ),
      // The core closed the connection during TLS.
      const HandshakeException('Connection terminated during handshake'),
      DioException(
        requestOptions: request,
        error: const HandshakeException(
          'Connection terminated during handshake',
        ),
      ),
    ];
    for (final failure in failures) {
      expect(
        describeNetworkError(failure, subscription: true, throughVpn: true),
        'Сервер подписки недоступен',
        reason: '$failure',
      );
      // Without the tunnel, or for the app's update from GitHub.
      for (final (subscription, vpn) in [(true, false), (false, true)]) {
        expect(
          describeNetworkError(
            failure,
            subscription: subscription,
            throughVpn: vpn,
          ),
          'Ошибка сети, проверьте соединение и попробуйте ещё раз',
        );
      }
    }
    // A certificate refused is not the server being out of reach.
    expect(
      describeNetworkError(
        const HandshakeException(
          'Handshake error in client',
          OSError('CERTIFICATE_VERIFY_FAILED: unable to get local issuer'),
        ),
        subscription: true,
        throughVpn: true,
      ),
      'Ошибка сети, проверьте соединение и попробуйте ещё раз',
    );
    // A server that answered is told as it answered.
    expect(
      describeNetworkError(
        DioException.badResponse(
          statusCode: 502,
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 502),
        ),
        subscription: true,
        throughVpn: true,
      ),
      'Сервер ответил HTTP 502',
    );
  });

  test('the user agent of the moment goes with each request', () {
    final options = RequestOptions(path: 'https://sub.example/');
    expect(withUserAgent(options, 'Flint/1').headers['user-agent'], 'Flint/1');
    expect(
      withUserAgent(options, 'Flint/2').headers['user-agent'],
      'Flint/1',
      reason: 'set already, as the request named it',
    );
    final named = RequestOptions(
      path: 'https://sub.example/',
      headers: {'User-Agent': 'Happ/1'},
    );
    expect(withUserAgent(named, 'Flint/1').headers['User-Agent'], 'Happ/1');
  });

  test('a change of the VPN lets go of the connections kept open', () {
    final r = Request();
    final kept = _Adapter();
    r.dio.httpClientAdapter = kept;
    r.dropConnections();
    expect(kept.closed, isTrue);
    expect(r.dio.httpClientAdapter, isNot(same(kept)));
  });

  test('a request under way ends on its connection', () async {
    final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => site.close(force: true));
    final answer = Completer<void>();
    site.listen((r) async {
      r.response.write('start ');
      await r.response.flush();
      await answer.future;
      r.response.write('end');
      await r.response.close();
    });
    final r = Request();
    final reading = r.dio.get<String>('http://127.0.0.1:${site.port}/');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    r.dropConnections();
    answer.complete();
    expect((await reading).data, 'start end');
  });

  test('the route changes when the service says so, not before', () {
    var dropped = 0;
    void report(DateTime? at, {bool vpn = true}) =>
        OwnRoute.reported(at, vpn: vpn, changed: () => dropped++);
    final start = DateTime(2026, 12, 9, 8);
    report(start);
    expect((OwnRoute.tunnel, dropped), (true, 1));
    report(start);
    expect(dropped, 1, reason: 'the same start, said again');
    report(start.add(const Duration(minutes: 1)));
    expect(dropped, 2, reason: 'a new tunnel');
    report(null);
    expect((OwnRoute.tunnel, dropped), (false, 3));
    // «Только порт»: the service runs, without a tunnel.
    report(start, vpn: false);
    expect((OwnRoute.tunnel, dropped), (false, 4));
  });

  group('the check of the GLOBAL watchdog', () {
    const timeout = Duration(milliseconds: 200);
    Delay delay(int? value) =>
        Delay(url: 'https://check.example/', name: 'Node', value: value);

    test('is the core\'s own test of the selection', () async {
      expect(await answers(() async => delay(120), timeout: timeout), isTrue);
      // A failed test, a timeout of it, no reply of the core.
      expect(await answers(() async => delay(-1), timeout: timeout), isFalse);
      expect(await answers(() async => delay(null), timeout: timeout), isFalse);
      expect(
        await answers(() => Completer<Delay>().future, timeout: timeout),
        isFalse,
      );
      expect(
        await answers(
          () async => throw const CoreNoAnswer('getDelay'),
          timeout: timeout,
        ),
        isFalse,
      );
    });
  });

  test('a script\'s or another file\'s failure is not a subscription\'s', () {
    final failure = DioException.connectionError(
      requestOptions: RequestOptions(path: 'https://script.example/'),
      reason: 'reset',
    );
    expect(
      describeNetworkError(failure, throughVpn: true),
      'Ошибка сети, проверьте соединение и попробуйте ещё раз',
    );
  });

  group('the check of the route', () {
    const core = IpInfo(ip: '198.51.100.7', countryCode: 'NL');
    const same = IpInfo(ip: '198.51.100.7', countryCode: 'NL');
    const phone = IpInfo(ip: '203.0.113.9', countryCode: 'RU');

    test(
      'only the app\'s request by the tunnel at the core\'s exit is verified',
      () {
        expect(routeOfCheck(core: core, app: same), (same, CheckRoute.viaCore));
        // Answered, but from another exit: around the VPN.
        expect(routeOfCheck(core: core, app: phone), (
          phone,
          CheckRoute.around,
        ));
        // No exit of the core to tell it by, or one of the other IP version.
        expect(routeOfCheck(app: phone), (phone, CheckRoute.unconfirmed));
        const v6 = IpInfo(ip: '2001:db8::7', countryCode: 'NL');
        expect(routeOfCheck(core: core, app: v6), (v6, CheckRoute.unconfirmed));
        // The core reaches out, the tunnel passes nothing.
        expect(routeOfCheck(core: core), (core, CheckRoute.tunnelBroken));
        expect(routeOfCheck(), (null, CheckRoute.none));
        // A profile that blocks everything is said so, by the core.
        final rejected = IpInfo.rejected();
        expect(routeOfCheck(core: rejected, app: phone), (
          rejected,
          CheckRoute.viaCore,
        ));
      },
    );
  });

  test('a dead tunnel is set up again once a connection', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final recreate = container.read(tunnelRecreateProvider.notifier);
    expect(recreate.ask(), isTrue);
    expect(container.read(tunnelRecreateProvider), 1);
    // Still dead after it: not over and over.
    expect(recreate.ask(), isFalse);
    expect(container.read(tunnelRecreateProvider), 1);
    recreate.connectionEnded();
    expect(recreate.ask(), isTrue);
  });

  test('setting it up again goes past unchanged settings', () {
    expect(
      shouldRunVpnReestablish(
        isStarted: true,
        forceReestablish: true,
        currentVpnState: 1,
        lastVpnState: 1,
      ),
      isTrue,
    );
  });

  test('the GLOBAL watchdog stays off without the tunnel', () {
    bool on({bool tunnel = true, Mode mode = Mode.global}) => watchdogOn(
      init: true,
      running: true,
      tunnel: tunnel,
      coreConnected: true,
      mode: mode,
      global: GroupType.Selector,
    );
    expect(on(), isTrue);
    expect(on(tunnel: false), isFalse, reason: '«Только порт»');
    expect(on(mode: Mode.rule), isFalse);
  });
}
