import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Bumped when the app list of the applied config changes: VpnService.Builder
// allow/disallow is baked at establish (not hot-reloadable) and vpnState doesn't
// reflect a per-profile ACL change, so VpnManager watches this to re-establish.
class VpnReestablishSignal extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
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

  @override
  int build() {
    // Another Wi-Fi of the same kind tells only its name.
    ref.listen(currentNetworkSnapshotProvider, (before, now) {
      if (before != now) newConnection();
    });
    return 0;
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

/// The networks the phone is on, under the VPN: its transports but the VPN.
Set<ConnectivityResult> underlyingNetworks(List<ConnectivityResult> results) =>
    {...results}..remove(ConnectivityResult.vpn);
