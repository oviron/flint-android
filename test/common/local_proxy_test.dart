import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/http.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'Q7wErTy8uIoP9aSdF2gHjK3l';

/// A proxy on the loopback that wants [login], as the core's port does with
/// `authentication`: what it was asked, and a 407 without the login.
class _Proxy {
  final ServerSocket socket;
  final asked = <({String line, String? auth})>[];

  _Proxy(this.socket, String login) {
    final expected = 'Basic ${base64Encode(utf8.encode(login))}';
    socket.listen((client) {
      final head = StringBuffer();
      late StreamSubscription<List<int>> sub;
      sub = client.listen((bytes) {
        head.write(latin1.decode(bytes));
        if (!head.toString().contains('\r\n\r\n')) return;
        final lines = head.toString().split('\r\n');
        final auth = lines
            .where((l) => l.toLowerCase().startsWith('proxy-authorization:'))
            .map((l) => l.substring(l.indexOf(':') + 1).trim())
            .firstOrNull;
        asked.add((line: lines.first, auth: auth));
        final ok = auth == expected;
        final connect = lines.first.startsWith('CONNECT');
        client.write(
          ok
              ? connect
                    ? 'HTTP/1.1 502 Bad Gateway\r\nContent-Length: 0\r\n\r\n'
                    : 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n'
                          'Connection: close\r\n\r\nok'
              : 'HTTP/1.1 407 Proxy Authentication Required\r\n'
                    'Proxy-Authenticate: Basic realm="flint"\r\n'
                    'Content-Length: 0\r\nConnection: close\r\n\r\n',
        );
        unawaited(
          client.flush().then((_) => client.close()).whenComplete(sub.cancel),
        );
      });
    });
  }

  int get port => socket.port;

  static Future<_Proxy> start(String login) async =>
      _Proxy(await ServerSocket.bind(InternetAddress.loopbackIPv4, 0), login);
}

void main() {
  const login = (user: 'flint', password: _password);

  test('a request through the local port carries its login', () async {
    final proxy = await _Proxy.start('flint:$_password');
    addTearDown(proxy.socket.close);
    final client = HttpClient()
      ..findProxy = (_) => localProxy(proxy.port, login);
    addTearDown(client.close);
    final response = await (await client.getUrl(
      Uri.parse('http://sub.example/flint/token'),
    )).close();
    expect(response.statusCode, 200);
    expect(await utf8.decodeStream(response), 'ok');
    expect(proxy.asked.single.line, startsWith('GET http://sub.example/'));
  });

  test('so does the tunnel of an HTTPS one', () async {
    final proxy = await _Proxy.start('flint:$_password');
    addTearDown(proxy.socket.close);
    final client = HttpClient()
      ..findProxy = (_) => localProxy(proxy.port, login);
    addTearDown(client.close);
    // The proxy lets the tunnel in, then has nowhere to send it.
    await expectLater(
      client.getUrl(Uri.parse('https://sub.example/flint/token')),
      throwsA(isA<HttpException>()),
    );
    final asked = proxy.asked.single;
    expect(asked.line, startsWith('CONNECT sub.example:443'));
    expect(
      asked.auth,
      'Basic ${base64Encode(utf8.encode('flint:$_password'))}',
    );
  });

  test('without the login the port refuses, as it did', () async {
    final proxy = await _Proxy.start('flint:$_password');
    addTearDown(proxy.socket.close);
    final client = HttpClient()
      ..findProxy = (_) => localProxy(proxy.port, null);
    addTearDown(client.close);
    final response = await (await client.getUrl(
      Uri.parse('http://sub.example/'),
    )).close();
    expect(response.statusCode, 407);
  });

  test('the login is the first of the core\'s list HttpClient can pass', () {
    FlintHttpOverrides.useLogin(['flint:$_password', 'fl-clash:$_password']);
    expect(FlintHttpOverrides.login, login);
    FlintHttpOverrides.useLogin(['bad;user:x', 'me:p@ss:w0rd']);
    expect(FlintHttpOverrides.login, (user: 'me', password: 'p@ss:w0rd'));
    FlintHttpOverrides.useLogin(null);
    expect(FlintHttpOverrides.login, isNull);
    FlintHttpOverrides.useLogin(['nocolon', ' x:y', 'x: y']);
    expect(FlintHttpOverrides.login, isNull);
    expect(localProxy(7890, null), 'PROXY localhost:7890');
  });
}
