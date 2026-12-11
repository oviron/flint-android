import 'dart:io';

/// The app's own requests take the phone's route: with the VPN on, that is
/// the tunnel, which takes Flint's own app in every mode (the service allows
/// it in a whitelist and never leaves it out), so the core routes them by the
/// rules as any app's. Routes of the person's own choosing (the tunnel's
/// subnets) leave the rest outside it, as for any app. In «Только порт» there
/// is no tunnel and the app goes as without the VPN.
class FlintHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)..findProxy = (_) => 'DIRECT';
}
