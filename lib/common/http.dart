import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/state.dart';

typedef ProxyLogin = ({String user, String password});

class FlintHttpOverrides extends HttpOverrides {
  /// The login of the local port as the core runs it, which requests through
  /// the port need: without it the core answers 407.
  static ProxyLogin? login;

  /// Takes the first login of [authentication], the core's `authentication`
  /// list; none when it has none.
  static void useLogin(Object? authentication) {
    login = authentication is Iterable
        ? authentication
              .whereType<String>()
              .map(parseProxyLogin)
              .nonNulls
              .firstOrNull
        : null;
  }

  static String handleFindProxy(Uri url) {
    if ([localhost].contains(url.host)) {
      return 'DIRECT';
    }
    final port = appController.config.patchClashConfig.mixedPort;
    // A profile apply replaces the very config that would carry this request —
    // fetching a subscription through the proxies it is still defining fails,
    // and a failed fetch then writes an empty provider that kills routing.
    final useProxy = appController.isStart && !globalState.bootstrappingConfig;
    commonPrint.log('find ${url.host} proxy:$useProxy');
    if (!useProxy) return 'DIRECT';
    return localProxy(port, login);
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = handleFindProxy;
    return client;
  }
}

/// `user:password` as the core's `authentication` lists it; null for an
/// entry HttpClient could not pass on.
ProxyLogin? parseProxyLogin(String entry) {
  final colon = entry.indexOf(':');
  if (colon <= 0) return null;
  final user = entry.substring(0, colon);
  final password = entry.substring(colon + 1);
  // HttpClient reads `user:password@host` up to the last `@`, splits the
  // list at `;` and trims each part.
  bool fits(String part) =>
      part.isNotEmpty &&
      part.trim() == part &&
      !part.contains(';') &&
      !part.contains('\n');
  return fits(user) && !user.contains('@') && fits(password)
      ? (user: user, password: password)
      : null;
}

/// The proxy setting of HttpClient for the local port, with [login] in it:
/// sent with the request, and with the CONNECT of an HTTPS one, which
/// HttpClient otherwise never authenticates.
String localProxy(int port, ProxyLogin? login) => login == null
    ? 'PROXY localhost:$port'
    : 'PROXY ${login.user}:${login.password}@localhost:$port';
