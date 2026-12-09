import 'dart:math';

import 'preferences.dart';

const inboundAuthUser = 'flint';

// The login before it was named after the app. It still works, with the same
// password: other programs may have it saved.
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

Future<String> _ensureInboundPassword() async {
  final existing = await preferences.getInboundAuth();
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }
  final pwd = _generateInboundPassword();
  await preferences.setInboundAuth(pwd);
  return pwd;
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

// Closes a side-channel: an unauthenticated local inbound is reachable from
// any app on the device and would leak the exit IP. Skipped in system-proxy
// mode, where the port must serve every app (loopback stays the boundary).
Future<void> ensureInboundAuth(
  Map<String, dynamic> config, {
  required bool systemProxy,
}) async {
  if (systemProxy) return;
  if (!hasInbound(config)) return;

  final existing = config['authentication'];
  if (existing is Iterable && existing.isNotEmpty) return;

  final pwd = await _ensureInboundPassword();
  config['authentication'] = [
    '$inboundAuthUser:$pwd',
    '$legacyInboundAuthUser:$pwd',
  ];
}
