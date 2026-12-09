// Who holds our core's local port, and the one way through for the calls
// that make the core open or move it.

import 'dart:async';
import 'dart:io';

import 'package:flint/plugins/app.dart';

/// The claim on the ports our core holds. The core opens its port with every
/// config it takes and keeps it while its process (:remote) lives, the
/// service on or off; a port change while its listeners are down is only
/// taken for their next start, the old port held meanwhile, and the new one
/// becomes ours when that start opens it. Kept on the Android side, keyed to
/// that process, where the tile reads and writes it too; only
/// [throughPortGate] writes it here, and the process's death clears it.
abstract interface class CorePortStore {
  /// The ports our running core holds; none when none is known.
  Future<Set<int>> owned();

  /// The core holds [ports] now.
  Future<void> record(Set<int> ports);
}

class _AppCorePort implements CorePortStore {
  const _AppCorePort();

  @override
  Future<Set<int>> owned() async => {...?await app?.getCorePorts()};

  @override
  Future<void> record(Set<int> ports) async => await app?.setCorePorts(ports);
}

/// Where the claim is kept; a test hands its own.
CorePortStore corePort = const _AppCorePort();

/// The ports our core holds by the claim; none when it cannot be read.
Future<Set<int>> ownedCorePorts() async {
  try {
    return await corePort.owned();
  } on Exception {
    return const {};
  }
}

/// Whether our core may open [port]: ours by the claim, or free
/// ([portUsable]). Asks only; [throughPortGate] makes a port ours.
Future<bool> claimPort(
  int port, {
  bool lan = false,
  String bindAddress = '*',
  int tries = 4,
  Duration wait = const Duration(milliseconds: 400),
}) async =>
    (await ownedCorePorts()).contains(port) ||
    await portUsable(
      port,
      lan: lan,
      bindAddress: bindAddress,
      tries: tries,
      wait: wait,
    );

/// How a call makes our core open its port: [port] (0: none), on every
/// address when the LAN may use it ([lan]); whether a port another program
/// holds stops the call ([refuse], «Только порт») or the call goes on
/// without it (the VPN, a config); and whether the call opens it at once
/// ([moves]) or only hands it to the core for the next start of its
/// listeners, which opens it and tries it again then: the claim stays as it
/// is meanwhile.
class PortUse {
  final int port;
  final bool lan;
  final String bindAddress;
  final bool refuse;
  final bool moves;

  const PortUse(
    this.port, {
    this.lan = false,
    this.bindAddress = '*',
    this.refuse = false,
    this.moves = true,
  });
}

/// The one way through for a call that makes our core open or move its
/// port: the port is tried first unless ours; taken, a call that [PortUse]
/// says to refuse is not made (`result` null); once the call went through
/// ([ok]), the claim says what the core holds now. A failed call that leaves
/// the core on its default config ([clearsOnFailure]) leaves none.
Future<({T? result, bool taken})> throughPortGate<T>(
  PortUse use, {
  required Future<T> Function() call,
  required bool Function(T result) ok,
  bool clearsOnFailure = false,
  int tries = 4,
  Duration wait = const Duration(milliseconds: 400),
}) async {
  final owned = await ownedCorePorts();
  final port = use.port;
  final taken =
      port > 0 &&
      !owned.contains(port) &&
      !await portUsable(
        port,
        lan: use.lan,
        bindAddress: use.bindAddress,
        tries: tries,
        wait: wait,
      );
  if (taken && use.refuse) return (result: null, taken: true);
  final result = await call();
  if (ok(result)) {
    if (use.moves) await _record({if (port > 0 && !taken) port});
  } else if (clearsOnFailure) {
    await _record(const {});
  }
  return (result: result, taken: taken);
}

Future<void> _record(Set<int> ports) async {
  try {
    await corePort.record(ports);
  } on Exception {
    // Unkept, the next call tries its port again.
  }
}

/// The `bind-address` of [config] as the core takes it: `*` unless set.
String bindAddressOf(Map<String, dynamic>? config) =>
    switch (config?['bind-address']) {
      final String address when address.trim().isNotEmpty => address.trim(),
      _ => '*',
    };

final _topLevelBind = RegExp(
  r'''^bind-address:\s*['"]?([^'"\s#]+)''',
  multiLine: true,
);

/// The `bind-address` of a config file the core loads ([yaml], as the app
/// writes it): `*` unless set.
String bindAddressOfYaml(String yaml) =>
    _topLevelBind.firstMatch(yaml)?.group(1) ?? '*';

/// Where the core binds its mixed port, as mihomo's `genAddr` has it:
/// without the LAN ([lan]) 127.0.0.1 alone; with it, a `bind-address` of
/// `*` or a wildcard (`0.0.0.0`, `::`, which Go listens on for both stacks
/// where the system has IPv6) is the wildcard of both stacks, and any other
/// address is that address alone. One the probe cannot read is tried as the
/// wildcard. TCP and UDP (SOCKS UDP) on each.
List<InternetAddress> coreBindAddresses({
  required bool lan,
  String bindAddress = '*',
}) {
  if (!lan) return [InternetAddress.loopbackIPv4];
  final explicit = InternetAddress.tryParse(bindAddress);
  final wildcard =
      explicit == null ||
      explicit == InternetAddress.anyIPv4 ||
      explicit == InternetAddress.anyIPv6;
  return wildcard
      ? [InternetAddress.anyIPv4, InternetAddress.anyIPv6]
      : [explicit];
}

/// Whether [port] is free to listen on where the core binds it
/// ([coreBindAddresses]), for TCP and UDP both. The probe lets go of each
/// socket before it goes on, so the core does not meet it. The core reports
/// a port it could not take only in its log, and runs on all the same.
Future<bool> portFree(
  int port, {
  bool lan = false,
  String bindAddress = '*',
}) async {
  for (final address in coreBindAddresses(lan: lan, bindAddress: bindAddress)) {
    try {
      // IPv6 apart from IPv4, each checked on its own address.
      final tcp = await ServerSocket.bind(address, port, v6Only: true);
      await tcp.close();
      // Not shared: a port another program holds for UDP is taken.
      final udp = await RawDatagramSocket.bind(
        address,
        port,
        reuseAddress: false,
      );
      await _closed(udp);
    } on SocketException catch (e) {
      // A system without IPv6: the core binds IPv4 alone.
      if (address.type == InternetAddressType.IPv6 && _noIPv6(e)) continue;
      return false;
    }
  }
  return true;
}

// close() only queues the close; it is done when the socket says so.
Future<void> _closed(RawDatagramSocket socket) async {
  final done = Completer<void>();
  socket.listen(
    (event) {
      if (event == RawSocketEvent.closed && !done.isCompleted) done.complete();
    },
    onDone: () {
      if (!done.isCompleted) done.complete();
    },
  );
  socket.close();
  await done.future.timeout(const Duration(seconds: 1), onTimeout: () {});
}

// EAFNOSUPPORT and EADDRNOTAVAIL on Linux and Android, macOS, Windows: the
// system has no IPv6. Anything else on it is a port taken.
bool _noIPv6(SocketException e) => const {
  97, 99, //
  47, 49,
  10047, 10049,
}.contains(e.osError?.errorCode);

/// Whether «Только порт» may listen on [port]: yes when our own core holds
/// it already ([owned], the port its running listener took), which no probe
/// could tell from another program's; else when it is free, tried a few
/// times ([tries], [wait]) for a core that stopped a moment ago to let go.
Future<bool> portUsable(
  int port, {
  bool lan = false,
  String bindAddress = '*',
  int? owned,
  int tries = 4,
  Duration wait = const Duration(milliseconds: 400),
}) async {
  if (owned == port) return true;
  for (var i = 0; i < tries; i++) {
    if (i > 0) await Future<void>.delayed(wait);
    if (await portFree(port, lan: lan, bindAddress: bindAddress)) return true;
  }
  return false;
}
