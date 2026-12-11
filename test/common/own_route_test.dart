import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/providers/own_route.dart';
import 'package:flint/common/http.dart';
import 'package:flint/common/own_probe.dart';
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
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final route = container.read(ownRouteProvider.notifier);
    var dropped = 0;
    void report(DateTime? at, {bool vpn = true}) {
      if (route.reported(at, vpn: vpn)) dropped++;
    }

    final start = DateTime(2026, 12, 9, 8);
    report(start);
    expect((container.read(ownRouteProvider).tunnel, dropped), (true, 1));
    report(start);
    expect(dropped, 1, reason: 'the same start, said again');
    report(start.add(const Duration(minutes: 1)));
    expect(dropped, 2, reason: 'a new tunnel');
    report(null);
    expect((container.read(ownRouteProvider).tunnel, dropped), (false, 3));
    // «Только порт»: the service runs, without a tunnel.
    report(start, vpn: false);
    expect((container.read(ownRouteProvider).tunnel, dropped), (false, 4));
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
    const other = IpInfo(ip: '203.0.113.9', countryCode: 'RU');

    test('the core listing the app\'s request is what verifies it', () {
      // Whatever exit the site came out of: profiles send sites apart.
      for (final app in [core, other]) {
        expect(
          routeOfCheck(core: core, app: app, seen: true, exit: ChainExit.proxy),
          (app, CheckRoute.viaCore),
        );
      }
      // Not listed, and the app's socket was not the tunnel's: around it,
      // whatever the exit.
      for (final app in [core, other]) {
        expect(
          routeOfCheck(
            core: core,
            app: app,
            appAddress: '192.168.1.5',
            seen: false,
          ),
          (app, CheckRoute.around),
        );
      }
      // The core's list could not be read.
      expect(routeOfCheck(core: core, app: other), (
        other,
        CheckRoute.unconfirmed,
      ));
      // The core reaches out, the app's request through the tunnel does not.
      expect(routeOfCheck(core: core, seen: false), (
        core,
        CheckRoute.tunnelBroken,
      ));
      expect(routeOfCheck(), (null, CheckRoute.none));
      // A profile that blocks everything is said so, by the core.
      final rejected = IpInfo.rejected();
      expect(routeOfCheck(core: rejected, app: other, seen: false), (
        rejected,
        CheckRoute.viaCore,
      ));
    });

    test('a connection missing from the list is no proof of a way around '
        'the tunnel', () {
      // Closed between two reads of the list, from the tunnel's address:
      // another exit than the core probe's is a rule sending the check's
      // site to another proxy than the default route, not a way around.
      // Not known, and still a working tunnel.
      const v6 = IpInfo(ip: '2001:db8::7', countryCode: 'NL');
      for (final (c, app) in [(core, core), (null, other), (core, v6)]) {
        for (final address in ['172.19.0.1', 'fdfe:dcba:9876::1', null]) {
          final (_, route) = routeOfCheck(
            core: c,
            app: app,
            appAddress: address,
            seen: false,
          );
          expect(route, CheckRoute.unconfirmed, reason: '$c $app $address');
          expect(route.works, isTrue);
        }
      }
      // Listed by the core: its record wins.
      expect(
        routeOfCheck(
          core: core,
          app: other,
          appAddress: '192.168.1.5',
          seen: true,
          exit: ChainExit.proxy,
        ),
        (other, CheckRoute.viaCore),
      );
      expect(CheckRoute.around.works, isFalse);
      expect(CheckRoute.tunnelBroken.works, isFalse);
    });

    test('the route is where the core sent the app\'s own request, by the '
        'person\'s rules, not where its own probe went', () {
      // DOMAIN,<check host>,DIRECT with MATCH to a proxy: the core's probe,
      // past the rules, leaves by the proxy; the app's request goes direct.
      expect(
        routeOfCheck(
          core: core,
          app: other,
          seen: true,
          exit: ChainExit.direct,
        ),
        (other, CheckRoute.direct),
      );
      // Proxied by a rule while the core's probe got 429: via the VPN.
      expect(routeOfCheck(app: core, seen: true, exit: ChainExit.proxy), (
        core,
        CheckRoute.viaCore,
      ));
      // MATCH,REJECT, while a rule lets the check's site through a proxy:
      // the app's listed answer wins over the core's blocked probe.
      expect(
        routeOfCheck(
          core: IpInfo.rejected(),
          app: other,
          seen: true,
          exit: ChainExit.proxy,
        ),
        (other, CheckRoute.viaCore),
      );
      // Listed with no exit to tell by: not determined, not guessed.
      expect(routeOfCheck(core: core, app: core, seen: true), (
        core,
        CheckRoute.unconfirmed,
      ));
      // Not even when the core's own probe met MATCH,REJECT: the app's
      // request was listed and answered.
      expect(routeOfCheck(core: IpInfo.rejected(), app: other, seen: true), (
        other,
        CheckRoute.unconfirmed,
      ));
      expect(CheckRoute.direct.works, isTrue);
    });

    TrackerInfo via(List<String> chains, [List<String> providers = const []]) =>
        TrackerInfo(
          id: 'c',
          start: DateTime(2026, 12, 9),
          metadata: const Metadata(),
          chains: chains,
          providerChains: providers,
          rule: 'Match',
          rulePayload: '',
        );

    test('a chain\'s exit is its node\'s adapter type, not its name', () {
      const types = <String, CoreProxy>{
        'Local': (type: 'Direct', provider: ''),
        'DIRECT': (type: 'Direct', provider: ''),
        'nl-1': (type: 'Vless', provider: ''),
        'from-provider': (type: 'Shadowsocks', provider: 'sub'),
        'empty': (type: 'Compatible', provider: ''),
        'Proxy': (type: 'Selector', provider: ''),
        'REJECT': (type: 'Reject', provider: ''),
      };
      // A `type: direct` proxy picked by a rule or GLOBAL is direct.
      expect(chainExit(via(['Local', 'GLOBAL']), types), ChainExit.direct);
      expect(chainExit(via(['DIRECT', 'Bypass']), types), ChainExit.direct);
      expect(chainExit(via(['nl-1', 'Proxy']), types), ChainExit.proxy);
      expect(
        chainExit(via(['from-provider', 'Proxy'], ['sub', '']), types),
        ChainExit.proxy,
      );
      expect(chainExit(via(['empty']), types), ChainExit.direct);
      expect(chainExit(via(['REJECT']), types), ChainExit.block);
      // The core's types could not be read: only built-in names are known.
      expect(chainExit(via(['DIRECT']), const {}), ChainExit.direct);
      expect(chainExit(via(['Local']), const {}), isNull);
      expect(chainExit(via(const []), types), isNull);
    });

    test('a node whose name another node shares is not guessed', () {
      // The core lists one proxy per name: here the provider's `type:
      // direct` node, while the profile has a proxy of the same name.
      const types = <String, CoreProxy>{
        'nl-1': (type: 'Direct', provider: 'sub'),
      };
      expect(
        chainExit(via(['nl-1', 'Proxy'], ['sub', '']), types),
        ChainExit.direct,
        reason: 'the very node listed',
      );
      expect(
        chainExit(via(['nl-1', 'Proxy'], ['', '']), types),
        isNull,
        reason: 'the profile\'s node, whose type is not listed',
      );
      expect(
        chainExit(via(['nl-1', 'Proxy'], ['other-sub', '']), types),
        isNull,
        reason: 'another provider\'s node',
      );
      // A provider's node under a built-in name is not the built-in one.
      expect(chainExit(via(['DIRECT'], ['sub']), const {}), isNull);
    });

    test('checks take turns, in the order they came', () async {
      final turns = CheckTurns();
      final order = <String>[];
      final first = Completer<void>();
      final a = turns.take(() async {
        order.add('a starts');
        await first.future;
        order.add('a ends');
      });
      final b = turns.take(() async => order.add('b starts'));
      // One that fails still lets the next one run.
      final c = turns.take<void>(() async => throw StateError('failed'));
      final d = turns.take(() async => order.add('d starts'));
      await Future<void>.delayed(Duration.zero);
      expect(order, ['a starts']);
      first.complete();
      await Future.wait([a, b]);
      await expectLater(c, throwsStateError);
      await d;
      expect(order, ['a starts', 'a ends', 'b starts', 'd starts']);
    });

    test('a check answers only for the route it was taken for', () async {
      final turns = CheckTurns();
      var route = 'vpn';
      final first = Completer<void>();
      final ran = <String>[];
      Future<String> check(String name, {Future<void>? hold}) =>
          turns.takeFor(() => route, () async {
            ran.add(name);
            await hold;
            return name;
          }, stale: () => '$name: stale');
      // The route changes while the check runs: its answer is not given.
      final during = check('during', hold: first.future);
      // Taken for the old route, its turn comes after the change: not run.
      final waiting = check('waiting');
      await Future<void>.delayed(Duration.zero);
      route = 'off';
      first.complete();
      expect(await during, 'during: stale');
      expect(await waiting, 'waiting: stale');
      expect(ran, ['during']);
      // Taken for the route as it is now: answers.
      expect(await check('after'), 'after');
    });

    test('the probe knows its own connection, and only it counts', () async {
      final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => site.close(force: true));
      final ports = <int>[];
      site.listen((r) {
        ports.add(r.connectionInfo!.remotePort);
        r.response
          ..headers.contentType = ContentType.json
          ..write('{"ip": "198.51.100.7", "country": "NL"}');
        r.response.close();
      });
      final probe = (await probeOwnExit({
        'http://127.0.0.1:${site.port}/json': IpInfo.fromIpInfoIoJson,
      }))!;
      addTearDown(() => probe.close());
      expect(probe.info.ip, '198.51.100.7');
      expect(probe.localPort, ports.single);
      expect(probe.localAddress, '127.0.0.1');
      expect(probe.remotePort, site.port);

      TrackerInfo listed(String id, {required int from, String host = ''}) =>
          TrackerInfo(
            id: id,
            start: DateTime(2026, 12, 9),
            metadata: Metadata(
              network: 'tcp',
              type: 'Tun',
              sourceIP: '172.19.0.1',
              sourcePort: '$from',
              destinationPort: '${probe.remotePort}',
              // No sniffer, plain DNS: no host name to go by.
              host: host,
            ),
            chains: const ['node', 'Proxy'],
            rule: 'Match',
            rulePayload: '',
          );
      final mine = listed('this', from: probe.localPort);
      expect(listedProbe([mine], probe), mine);
      // A parallel probe to the same site, on another port: proves nothing.
      expect(
        listedProbe([
          listed('other', from: probe.localPort + 1, host: 'ipinfo.io'),
        ], probe),
        isNull,
      );
      expect(listedProbe(const [], probe), isNull);
      // The same ports, but not from the tunnel: not by the tunnel.
      final elsewhere = listed('lan', from: probe.localPort);
      expect(
        listedProbe([
          elsewhere.copyWith(
            metadata: elsewhere.metadata.copyWith(sourceIP: '192.168.1.5'),
          ),
        ], probe),
        isNull,
      );
    });

    test('the tunnel\'s subnet is the tunnel\'s addresses', () {
      for (final ip in ['172.19.0.1', '172.19.0.2', 'fdfe:dcba:9876::1']) {
        expect(inTunnelSubnet(ip), isTrue, reason: ip);
      }
      for (final ip in ['172.19.0.5', '10.0.2.15', 'fe80::1', '', 'x']) {
        expect(inTunnelSubnet(ip), isFalse, reason: ip);
      }
    });

    test('an answer cut off after its body is still an answer', () async {
      final site = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(site.close);
      site.listen((socket) {
        socket.listen((_) async {
          socket.write(
            'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n'
            'Content-Length: 400\r\n\r\n'
            '{"ip": "198.51.100.7", "country": "NL"}',
          );
          await socket.flush();
          socket.destroy();
        });
      });
      final probe = await probeOwnExit({
        'http://127.0.0.1:${site.port}/json': IpInfo.fromIpInfoIoJson,
      }, timeout: const Duration(seconds: 2));
      addTearDown(() => probe?.close());
      expect(probe?.info.ip, '198.51.100.7');
    });

    test('a failure is told by its kind, and once more is tried', () async {
      final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => site.close(force: true));
      site.listen((r) {
        r.response.statusCode = 429;
        r.response.close();
      });
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final gone = closed.port;
      await closed.close();
      final kinds = <String>[];
      expect(
        await probeOwnExit(
          {
            'http://127.0.0.1:${site.port}/json': IpInfo.fromIpInfoIoJson,
            'http://127.0.0.1:$gone/json': IpInfo.fromIpInfoIoJson,
          },
          timeout: const Duration(seconds: 2),
          failed: kinds.add,
        ),
        isNull,
      );
      expect(kinds, hasLength(2));
      expect(kinds, contains('status 429'));
      expect(kinds.where((k) => k.startsWith('socket')), hasLength(1));
      expect(failureKind(TimeoutException('slow')), 'timeout');
      expect(
        failureCounts(['timeout', 'status 429', 'timeout']),
        'timeout ×2, status 429 ×1',
      );
      // No address in any of it.
      expect(kinds.join(), isNot(contains('127.0.0.1')));

      const core = IpInfo(ip: '198.51.100.7', countryCode: 'NL');
      expect(retriesOwnProbe(core: core), isTrue);
      expect(
        retriesOwnProbe(),
        isTrue,
        reason: "the core's single site may refuse it while the tunnel works",
      );
      expect(retriesOwnProbe(core: IpInfo.rejected()), isFalse);
    });

    test('a cancelled check probes no more', () async {
      const OwnCheck failed = (probe: null, seen: null, listed: null);
      var again = 0;
      Future<OwnCheck> check() async {
        again++;
        return failed;
      }

      // Cancelled before the pause.
      final before = CancelToken()..cancel();
      await ownCheckAgain(
        first: failed,
        check: check,
        cancelToken: before,
        wait: Duration.zero,
      );
      expect(again, 0);

      // Cancelled during the pause.
      final during = CancelToken();
      final pending = ownCheckAgain(
        first: failed,
        check: check,
        cancelToken: during,
        wait: const Duration(milliseconds: 20),
      );
      during.cancel();
      expect(await pending, failed);
      expect(again, 0);

      // Not cancelled: once more.
      await ownCheckAgain(
        first: failed,
        check: check,
        cancelToken: CancelToken(),
        wait: Duration.zero,
      );
      expect(again, 1);
    });

    group('the core lists open connections only', () {
      // A fake core that drops a connection once it is closed.
      OwnProbe answer({required void Function() close}) => (
        info: const IpInfo(ip: '198.51.100.7', countryCode: 'NL'),
        localAddress: '172.19.0.1',
        localPort: 53600,
        remotePort: 443,
        close: close,
      );
      TrackerInfo tunnelConnection(int from) => TrackerInfo(
        id: '$from',
        start: DateTime(2026, 12, 9),
        metadata: Metadata(
          network: 'tcp',
          type: 'Tun',
          sourceIP: '172.19.0.1',
          sourcePort: '$from',
          destinationPort: '443',
        ),
        chains: const ['node', 'Proxy'],
        rule: 'Match',
        rulePayload: '',
      );

      test('the probe stays open until its connection is found', () async {
        var open = true;
        final logged = <String>[];
        final (:probe, :seen, :listed) = await ownCheck(
          probe: (_) async => answer(close: () => open = false),
          connections: () async => [if (open) tunnelConnection(53600)],
          log: logged.add,
          every: const Duration(milliseconds: 5),
        );
        expect(probe, isNotNull);
        expect(seen, isTrue);
        expect(listed?.chains, [
          'node',
          'Proxy',
        ], reason: 'where the core sent it');
        expect(open, isFalse, reason: 'closed once found');
        expect(logged, isEmpty);
      });

      test('a connection seen while the probe ran counts though it closed '
          'before the answer was in', () async {
        var reads = 0;
        final (:probe, :seen, :listed) = await ownCheck(
          probe: (_) async {
            await Future<void>.delayed(const Duration(milliseconds: 30));
            return answer(close: () {});
          },
          // Listed in the first read only, then closed by the site.
          connections: () async => [if (reads++ == 0) tunnelConnection(53600)],
          log: (_) {},
          every: const Duration(milliseconds: 5),
        );
        expect(seen, isTrue);
        expect(listed?.chains, ['node', 'Proxy']);
      });

      test('a miss is logged by ports only', () async {
        final logged = <String>[];
        final (:probe, :seen, :listed) = await ownCheck(
          probe: (_) async => answer(close: () {}),
          connections: () async => [
            tunnelConnection(53601),
            tunnelConnection(53602),
          ],
          log: logged.add,
          every: const Duration(milliseconds: 5),
        );
        expect(seen, isFalse);
        expect(listed, isNull);
        const line =
            'checkIp probe not listed: port 53600, '
            'core tunnel connections to :443 ×2 from ports 53601, 53602';
        expect(logged, [line]);
      });

      test('a list that cannot be read proves nothing', () async {
        final (:probe, :seen, :listed) = await ownCheck(
          probe: (_) async => answer(close: () {}),
          connections: () async => throw const CoreNoAnswer('getConnections'),
          log: (_) {},
          every: const Duration(milliseconds: 5),
        );
        expect(seen, isNull);
        expect(listed, isNull);
      });
    });

    test('no answer is no probe', () async {
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final gone = closed.port;
      await closed.close();
      expect(
        await probeOwnExit({
          'http://127.0.0.1:$gone/json': IpInfo.fromIpInfoIoJson,
        }, timeout: const Duration(seconds: 1)),
        isNull,
      );
    });
  });

  test('another network under the VPN is a new connection, the VPN\'s own '
      'coming and going none', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final recreate = container.read(tunnelRecreateProvider.notifier);
    // The first one heard is where it starts, no change.
    expect(recreate.underlying('100'), isFalse);
    expect(recreate.ask(), isTrue);
    // Setting the tunnel up again: the networks under it stay as they are.
    expect(recreate.underlying('100'), isFalse);
    expect(recreate.ask(), isFalse);
    // Wi-Fi to another Wi-Fi: the same kind, another network, which the
    // check looks at again.
    expect(recreate.underlying('101'), isTrue);
    expect(recreate.ask(), isTrue);
    expect(recreate.ask(), isFalse);
  });

  test('a dead tunnel is set up again once a connection', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final recreate = container.read(tunnelRecreateProvider.notifier);
    expect(recreate.ask(), isTrue);
    expect(container.read(tunnelRecreateProvider), 1);
    // Setting it up again stops the tunnel and starts it, and the service
    // may report the stop late: no new connection either way.
    expect(recreate.ask(), isFalse);
    expect(container.read(tunnelRecreateProvider), 1);
    // The person starts it, or the phone moves to another network.
    recreate.newConnection();
    expect(recreate.ask(), isTrue);
    expect(recreate.ask(), isFalse);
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
