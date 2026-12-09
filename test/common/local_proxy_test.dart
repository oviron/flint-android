import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flint/common/local_port.dart';
import 'package:flint/common/request.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'Q7wErTy8uIoP9aSdF2gHjK3l';
const _login = (user: 'flint', password: _password);
final _expected = 'Basic ${base64Encode(utf8.encode('flint:$_password'))}';

/// The core's port as it is with `authentication`: a tunnel for CONNECT with
/// the login, 407 without it. What it was asked.
class _Port {
  final ServerSocket socket;
  final asked = <({String line, String? auth})>[];
  final _opened = <Socket>[];

  _Port(this.socket) {
    socket.listen((client) {
      final head = <int>[];
      Socket? origin;
      var open = true;
      client.listen(
        (bytes) async {
          if (origin != null) return origin!.add(bytes);
          if (!open) return;
          head.addAll(bytes);
          final text = latin1.decode(head);
          final end = text.indexOf('\r\n\r\n');
          if (end == -1) return;
          open = false;
          final lines = text.substring(0, end).split('\r\n');
          final auth = lines
              .where((l) => l.toLowerCase().startsWith('proxy-authorization:'))
              .map((l) => l.substring(l.indexOf(':') + 1).trim())
              .firstOrNull;
          asked.add((line: lines.first, auth: auth));
          final parts = lines.first.split(' ');
          if (parts.first != 'CONNECT' || auth != _expected) {
            client.write(
              'HTTP/1.1 407 Proxy Authentication Required\r\n'
              'Content-Length: 0\r\nConnection: close\r\n\r\n',
            );
            await client.close();
            return;
          }
          final target = parts[1];
          final colon = target.lastIndexOf(':');
          final Socket to;
          try {
            to = await Socket.connect(
              target.substring(0, colon),
              int.parse(target.substring(colon + 1)),
            );
          } on SocketException {
            // As the core answers for a site it cannot reach.
            client.write(
              'HTTP/1.1 502 Bad Gateway\r\nContent-Length: 0\r\n\r\n',
            );
            await client.close();
            return;
          }
          to.listen(
            client.add,
            onDone: () => client.close(),
            onError: (_) => client.destroy(),
          );
          client.write('HTTP/1.1 200 Connection established\r\n\r\n');
          final rest = head.sublist(end + 4);
          if (rest.isNotEmpty) to.add(rest);
          _opened.add(to);
          origin = to;
        },
        onDone: () => origin?.close(),
        onError: (_) => origin?.destroy(),
      );
    });
  }

  int get port => socket.port;

  Future<void> close() async {
    for (final s in _opened) {
      s.destroy();
    }
    await socket.close();
  }

  static Future<_Port> start() async =>
      _Port(await ServerSocket.bind(InternetAddress.loopbackIPv4, 0));
}

void main() {
  late Directory dir;
  late SecurityContext trusting;
  late HttpServer site;
  late HttpServer plain;
  late _Port port;
  // The headers each site was sent.
  final seen = <Map<String, List<String>>>[];

  Map<String, List<String>> headersOf(HttpRequest request) {
    final out = <String, List<String>>{};
    request.headers.forEach((name, values) => out[name] = values);
    return out;
  }

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('local_port_test');
    final made = await Process.run('openssl', [
      'req',
      '-x509',
      '-newkey',
      'rsa:2048',
      '-nodes',
      '-days',
      '1',
      '-subj',
      '/CN=localhost',
      '-addext',
      'subjectAltName=DNS:localhost',
      // What the system's check of a site's certificate wants of it.
      '-addext',
      'extendedKeyUsage=serverAuth',
      '-addext',
      'basicConstraints=critical,CA:FALSE',
      '-keyout',
      '${dir.path}/key.pem',
      '-out',
      '${dir.path}/cert.pem',
    ]);
    expect(made.exitCode, 0, reason: '${made.stderr}');
    trusting = SecurityContext()
      ..setTrustedCertificates('${dir.path}/cert.pem');
  });

  tearDownAll(() => dir.delete(recursive: true));

  setUp(() async {
    seen.clear();
    port = await _Port.start();
    plain = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    plain.listen((request) {
      seen.add(headersOf(request));
      request.response.write('plain');
      request.response.close();
    });
    site = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      SecurityContext()
        ..useCertificateChain('${dir.path}/cert.pem')
        ..usePrivateKey('${dir.path}/key.pem'),
    );
    site.listen((request) {
      seen.add(headersOf(request));
      if (request.uri.path == '/away') {
        request.response.redirect(
          Uri.parse('http://127.0.0.1:${plain.port}/there'),
        );
        return;
      }
      request.response.write('site');
      request.response.close();
    });
  });

  tearDown(() async {
    await site.close(force: true);
    await plain.close(force: true);
    await port.close();
  });

  HttpClient client(ProxyLogin? login) {
    final client = HttpClient(context: trusting);
    connectThroughLocalPort(
      client,
      (_) => (port: port.port, login: login),
      context: trusting,
    );
    addTearDown(client.close);
    return client;
  }

  Future<(int, String)> get(HttpClient client, Uri url) async {
    final response = await (await client.getUrl(url)).close();
    return (response.statusCode, await utf8.decodeStream(response));
  }

  bool leaked() => seen.any(
    (headers) =>
        headers.containsKey('proxy-authorization') ||
        headers.values.expand((v) => v).any((v) => v.contains(_password)),
  );

  test(
    'an HTTPS site is reached through the port, without its login',
    () async {
      final answer = await get(
        client(_login),
        Uri.parse('https://localhost:${site.port}/sub/token'),
      );
      expect(answer, (200, 'site'));
      expect(port.asked.single.line, 'CONNECT localhost:${site.port} HTTP/1.1');
      expect(port.asked.single.auth, _expected);
      expect(seen, hasLength(1));
      expect(leaked(), isFalse);
    },
  );

  test('so is a plain one, and the site of a redirect', () async {
    expect(
      await get(client(_login), Uri.parse('http://127.0.0.1:${plain.port}/')),
      (200, 'plain'),
    );
    expect(
      await get(
        client(_login),
        Uri.parse('https://localhost:${site.port}/away'),
      ),
      (200, 'plain'),
    );
    expect(port.asked, hasLength(3));
    expect(port.asked.every((a) => a.auth == _expected), isTrue);
    expect(seen, hasLength(3));
    expect(leaked(), isFalse);
  });

  test('through Dio, as the app sends its requests', () async {
    final dio = Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => client(_login),
      );
    final response = await dio.get<String>(
      'https://localhost:${site.port}/sub/token',
    );
    expect(response.data, 'site');
    expect(leaked(), isFalse);
  });

  test(
    'without the login the port refuses, and nothing gets through',
    () async {
      await expectLater(
        get(client(null), Uri.parse('https://localhost:${site.port}/')),
        throwsA(isA<HttpException>()),
      );
      expect(port.asked.single.auth, isNull);
      expect(seen, isEmpty);
    },
  );

  test('a site the core cannot reach is said to be out of reach', () async {
    await AppLocalizations.load(const Locale('ru'));
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final gone = closed.port;
    await closed.close();
    final dio = Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => client(_login),
      );
    for (final scheme in ['https', 'http']) {
      final failure = await dio
          .get<String>('$scheme://localhost:$gone/sub/token')
          .then<Object?>((_) => null, onError: (Object e) => e);
      expect(failure, isA<DioException>());
      expect(describeNetworkError(failure!), 'Сервер подписки недоступен');
    }
    // A site that answers 502 itself is told as it is.
    final answered = Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => client(_login),
      );
    await site.close(force: true);
    final bad = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => bad.close(force: true));
    bad.listen((r) {
      r.response.statusCode = 502;
      r.response.close();
    });
    final failure = await answered
        .get<String>('http://127.0.0.1:${bad.port}/')
        .then<Object?>((_) => null, onError: (Object e) => e);
    expect(describeNetworkError(failure!), 'Сервер ответил HTTP 502');
  });

  test('with no port the site is reached directly', () async {
    final direct = HttpClient(context: trusting);
    connectThroughLocalPort(direct, (_) => null, context: trusting);
    addTearDown(direct.close);
    expect(await get(direct, Uri.parse('https://localhost:${site.port}/')), (
      200,
      'site',
    ));
    expect(port.asked, isEmpty);
  });

  group('the confirmed port', () {
    tearDown(() => ConfirmedLocalPort.value = null);

    test('is what the core took, with its first login', () {
      ConfirmedLocalPort.accepted({
        'mixed-port': 7890,
        'authentication': ['flint:$_password', 'fl-clash:$_password'],
      });
      expect(ConfirmedLocalPort.value, (port: 7890, login: _login));
      ConfirmedLocalPort.accepted({'mixed-port': 7890});
      expect(ConfirmedLocalPort.value, (port: 7890, login: null));
      ConfirmedLocalPort.accepted({'mixed-port': 0});
      expect(ConfirmedLocalPort.value, isNull);
    });

    test('moves with the listener and keeps its login', () {
      ConfirmedLocalPort.accepted({
        'mixed-port': 7890,
        'authentication': ['flint:$_password'],
      });
      ConfirmedLocalPort.moved(7891);
      expect(ConfirmedLocalPort.value, (port: 7891, login: _login));
      ConfirmedLocalPort.moved(0);
      expect(ConfirmedLocalPort.value, isNull);
    });
  });

  test('a failed update is logged by host, kind and status alone', () {
    const url = 'https://sub.example/api/s3cr3t?token=s3cr3t';
    final request = RequestOptions(path: url);
    for (final (failure, kind) in <(Object, String)>[
      (
        const NetworkFailure('Сервер ответил 429: s3cr3t', status: 429),
        'HTTP 429',
      ),
      (const NetworkFailure('Нет сети: s3cr3t'), 'network error'),
      (
        DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 403),
        ),
        'HTTP 403',
      ),
      (const SocketException('s3cr3t'), 'network error'),
      ('proxy s3cr3t not found', 'refused'),
      (StateError('s3cr3t'), 'failed'),
    ]) {
      expect(
        updateFailureText(url, failure),
        'subscription sub.example not updated: $kind',
      );
    }
    expect(updateFailureText('', 'x'), 'subscription not updated: refused');
  });
}
