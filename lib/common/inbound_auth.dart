import 'dart:math';

import 'package:flint/core/port_gate.dart';

import 'preferences.dart';

const inboundAuthUser = 'flint';

// The login before it was named after the app. It still works, with the same
// password, where v0.2.8 or older made that password: other programs may have
// it saved. It can go once no such install is left to upgrade.
const legacyInboundAuthUser = 'fl-clash';
const _kInboundAuthAlphabet =
    'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz0123456789';
const _kInboundAuthLength = 24;

String _generateInboundPassword() {
  final r = Random.secure();
  final buf = StringBuffer();
  for (var i = 0; i < _kInboundAuthLength; i++) {
    buf.write(_kInboundAuthAlphabet[r.nextInt(_kInboundAuthAlphabet.length)]);
  }
  return buf.toString();
}

// The port's password, made on first use. One made now is stored with its
// login, `flint:<password>`; a bare password is what v0.2.8 and older stored
// ([legacy]), which other programs may have saved under the old login. The
// alphabet has no colon, so the two cannot be mistaken.
Future<({String password, bool legacy})> _ensureInboundPassword() async {
  final existing = await preferences.getInboundAuth();
  if (existing != null && existing.isNotEmpty) {
    const own = '$inboundAuthUser:';
    return existing.startsWith(own)
        ? (password: existing.substring(own.length), legacy: false)
        : (password: existing, legacy: true);
  }
  final pwd = _generateInboundPassword();
  await preferences.setInboundAuth('$inboundAuthUser:$pwd');
  return (password: pwd, legacy: false);
}

// The logins of [auth] to show: the old name of Flint's own one is left out
// where the new one is there.
List<String> shownInboundAuth(List<String> auth) {
  const legacy = '$legacyInboundAuthUser:';
  return [
    for (final entry in auth)
      if (!entry.startsWith(legacy) ||
          !auth.contains('$inboundAuthUser:${entry.substring(legacy.length)}'))
        entry,
  ];
}

/// Whether [config] opens a local port: mixed, HTTP or SOCKS.
bool hasInbound(Map<String, dynamic> config) =>
    ((config['mixed-port'] as num?)?.toInt() ?? 0) > 0 ||
    ((config['port'] as num?)?.toInt() ?? 0) > 0 ||
    ((config['socks-port'] as num?)?.toInt() ?? 0) > 0;

/// Whether the local port may go without a login: only for the system proxy,
/// whose apps cannot give one, and only while the port listens on loopback
/// alone ([coreBindAddresses]), which keeps the LAN out. LAN and system
/// proxy are separate settings; with both on, the port keeps its login.
bool inboundAuthExempt({
  required bool systemProxy,
  required bool lan,
  String bindAddress = '*',
}) =>
    systemProxy &&
    coreBindAddresses(
      lan: lan,
      bindAddress: bindAddress,
    ).every((address) => address.isLoopback);

/// Whether a hot update to [lan] would leave the port open to more than
/// loopback without a login: the config that runs ([running], null when not
/// known) was built for the system proxy without one. The full apply that
/// such a change brings gives it one; the update waits for it.
bool updateOpensUnauthenticated({
  required Map<String, dynamic>? running,
  required bool systemProxy,
  required bool lan,
  required String bindAddress,
}) {
  if (!systemProxy) return false;
  if (inboundAuthExempt(
    systemProxy: systemProxy,
    lan: lan,
    bindAddress: bindAddress,
  )) {
    return false;
  }
  final auth = running?['authentication'];
  return auth is! Iterable || auth.isEmpty;
}

// Closes a side-channel: an unauthenticated local inbound is reachable from
// any app on the device and would leak the exit IP. Skipped only where
// [inboundAuthExempt] allows it.
Future<void> ensureInboundAuth(
  Map<String, dynamic> config, {
  required bool systemProxy,
}) async {
  if (inboundAuthExempt(
    systemProxy: systemProxy,
    lan: config['allow-lan'] == true,
    bindAddress: bindAddressOf(config),
  )) {
    return;
  }
  if (!hasInbound(config)) return;

  final existing = config['authentication'];
  if (existing is Iterable && existing.isNotEmpty) return;

  final (password: pwd, :legacy) = await _ensureInboundPassword();
  config['authentication'] = [
    '$inboundAuthUser:$pwd',
    if (legacy) '$legacyInboundAuthUser:$pwd',
  ];
}
