import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/http.dart';
import 'package:flint/common/request.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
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

  test('a server out of reach through the VPN is said to be so', () {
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
    ];
    for (final failure in failures) {
      expect(
        describeNetworkError(failure, throughVpn: true),
        'Сервер подписки недоступен',
      );
      expect(
        describeNetworkError(failure, throughVpn: false),
        isNot('Сервер подписки недоступен'),
      );
    }
    // A server that answered is told as it answered.
    expect(
      describeNetworkError(
        DioException.badResponse(
          statusCode: 502,
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 502),
        ),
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

  test('a change of the VPN drops the connections kept open', () {
    final r = Request();
    final kept = [_Adapter(), _Adapter()];
    r.dio.httpClientAdapter = kept.first;
    r.dropConnections();
    expect(kept.first.closed, isTrue);
    expect(r.dio.httpClientAdapter, isNot(same(kept.first)));
  });
}
