import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The route the app's own requests take, as the service last reported it.
@immutable
class OwnRoute {
  /// The start the service reported; null when it reported a stop.
  final DateTime? started;

  /// The VPN's tunnel is up and takes the app's requests: the service has
  /// confirmed a start, with the VPN and not as «Только порт».
  final bool tunnel;

  const OwnRoute({this.started, this.tunnel = false});
}

class OwnRouteNotifier extends Notifier<OwnRoute> {
  @override
  OwnRoute build() => const OwnRoute();

  /// The service reported [startTime] (null: stopped), with the VPN or not;
  /// true when the route is another than before.
  bool reported(DateTime? startTime, {required bool vpn}) {
    final tunnel = startTime != null && vpn;
    if (startTime == state.started && tunnel == state.tunnel) return false;
    state = OwnRoute(started: startTime, tunnel: tunnel);
    return true;
  }
}

final ownRouteProvider = NotifierProvider<OwnRouteNotifier, OwnRoute>(
  OwnRouteNotifier.new,
);
