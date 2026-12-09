import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/state.dart';

class FlintHttpOverrides extends HttpOverrides {
  /// The local port the app's own requests go through now; null for none.
  static LocalPort? portFor(Uri url) {
    if ([localhost].contains(url.host)) return null;
    // A profile apply replaces the very config that would carry this request —
    // fetching a subscription through the proxies it is still defining fails,
    // and a failed fetch then writes an empty provider that kills routing.
    final useProxy = appController.isStart && !globalState.bootstrappingConfig;
    commonPrint.log('find ${url.host} proxy:$useProxy');
    return useProxy ? ConfirmedLocalPort.value : null;
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    connectThroughLocalPort(client, portFor, context: context);
    return client;
  }
}
