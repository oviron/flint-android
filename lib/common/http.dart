import 'dart:io';

/// The app's own requests take the phone's route: with the VPN on, that is
/// the tunnel, which takes Flint's own app in every mode (the service allows
/// it in a whitelist and never leaves it out), so the core routes them by the
/// rules as any app's. No local port, no login of it to keep from a site.
class FlintHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)..findProxy = (_) => 'DIRECT';
}
