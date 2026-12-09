import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/state.dart';

class FlintHttpOverrides extends HttpOverrides {
  static String handleFindProxy(Uri url) {
    if ([localhost].contains(url.host)) return 'DIRECT';
    final config = appController.config;
    final viaPort = useLocalPort(
      started: appController.isStart,
      bootstrapping: globalState.bootstrappingConfig,
      vpn: config.vpnProps.enable,
      systemProxy: config.vpnProps.systemProxy,
    );
    commonPrint.log('find ${url.host} proxy:$viaPort');
    if (!viaPort) return 'DIRECT';
    return 'PROXY localhost:${config.patchClashConfig.mixedPort}';
  }

  /// Whether the app's own requests go through the core's local port.
  ///
  /// Only with the system proxy on: then the port takes requests without a
  /// password, and a profile's `IN-TYPE` rules may expect them there. Anywhere
  /// else the port carries a password (`ensureInboundAuth`) the app does not
  /// send, so the core would answer 407. With the VPN up, Flint itself is
  /// inside the tunnel (`VpnService` never excludes its own package), so a
  /// direct connection is still routed by the core's rules. While a profile
  /// apply rebuilds the config, the port may be defined by proxies that are
  /// not up yet, so requests go direct then too.
  static bool useLocalPort({
    required bool started,
    required bool bootstrapping,
    required bool vpn,
    required bool systemProxy,
  }) => started && !bootstrapping && vpn && systemProxy;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = handleFindProxy;
    return client;
  }
}
