import 'package:flutter_riverpod/flutter_riverpod.dart';

// Bumped when the app list of the applied config changes: VpnService.Builder
// allow/disallow is baked at establish (not hot-reloadable) and vpnState doesn't
// reflect a per-profile ACL change, so VpnManager watches this to re-establish.
class VpnReestablishSignal extends Notifier<int> {
  /// The network rule's switch the last bump came from, whose number the
  /// stop and start echo; null for any other change.
  int? request;

  @override
  int build() => 0;

  void bump({int? request}) {
    this.request = request;
    state = state + 1;
  }
}

final vpnReestablishSignalProvider =
    NotifierProvider<VpnReestablishSignal, int>(VpnReestablishSignal.new);

/// A tunnel up that passes nothing: set up once more, whatever its settings,
/// at most once a connection, so a tunnel that stays dead is not set up over
/// and over. A connection is what the person started, or the network the
/// phone is on: setting the tunnel up again, and the stop it makes, which
/// the service may report late, start none.
class TunnelRecreate extends Notifier<int> {
  int _connection = 0;
  int? _usedIn;

  String? _underlying;

  @override
  int build() => 0;

  /// The networks under the VPN are now [id] (their identity, not their
  /// kind): another one is a new connection; the VPN's own coming and going,
  /// as when the tunnel is set up again, leaves it as it is. True for
  /// another one.
  bool underlying(String id) {
    final moved = _underlying != null && _underlying != id;
    if (moved) newConnection();
    _underlying = id;
    return moved;
  }

  /// Asks for it; false when this connection had its one already.
  bool ask() {
    if (_usedIn == _connection) return false;
    _usedIn = _connection;
    state = state + 1;
    return true;
  }

  /// The person started the VPN, or the phone moved to another network.
  void newConnection() => _connection++;
}

final tunnelRecreateProvider = NotifierProvider<TunnelRecreate, int>(
  TunnelRecreate.new,
);
