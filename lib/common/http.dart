import 'dart:io';

class FlintHttpOverrides extends HttpOverrides {
  // The app's own requests (subscriptions, providers, the IP check) never go
  // through the core's local port: that port carries a password
  // (`ensureInboundAuth`) the client does not send, so the core answered 407.
  // With the VPN up, Flint itself is inside the tunnel (`VpnService` never
  // excludes its own package), so a direct connection is routed by the core's
  // rules anyway; without the tunnel it is a plain direct connection.
  static String handleFindProxy(Uri url) => 'DIRECT';

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = handleFindProxy;
    return client;
  }
}
