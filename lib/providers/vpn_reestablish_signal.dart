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
/// and over.
class TunnelRecreate extends Notifier<int> {
  bool _used = false;

  @override
  int build() => 0;

  /// Asks for it; false when this connection had its one already.
  bool ask() {
    if (_used) return false;
    _used = true;
    state = state + 1;
    return true;
  }

  /// The connection is over: the next one may ask again.
  void connectionEnded() => _used = false;
}

final tunnelRecreateProvider = NotifierProvider<TunnelRecreate, int>(
  TunnelRecreate.new,
);
