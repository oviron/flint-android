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
}) async =>
    (await ownedCorePorts()).contains(port) ||
    await portUsable(port, lan: lan, bindAddress: bindAddress);

/// How a call makes our core open its port: [port] (0: none), where the LAN
/// and the `bind-address` say ([coreBindAddresses]); whether a port another
/// program holds stops the call ([refuse], "Port only") or the call goes
/// on without it (the VPN, a config); whether the call opens it at once
/// ([moves]) or only hands it to the core for the next start of its
/// listeners, which opens it and tries it again then, the claim as it is
/// meanwhile; and, for a start, whether the core must then answer on it
/// ([verify]).
class PortUse {
  final int port;
  final bool lan;
  final String bindAddress;
  final bool refuse;
  final bool moves;
  final bool verify;

  const PortUse(
    this.port, {
    this.lan = false,
    this.bindAddress = '*',
    this.refuse = false,
    this.moves = true,
    this.verify = false,
  });
}

/// The one way through for a call that makes our core open or move its
/// port: what it would open is tried first where it is not ours; taken, a
/// call that [PortUse] says to refuse is not made (`result` null); once the
/// call went through ([ok]), the claim says what the core holds now. A call
/// that must leave the core answering ([PortUse.verify]) is checked: the
/// core not answering on the port is a port taken, `result` null, and the
/// claim holds none (`lost`: the call was made). A failed call leaves the
/// claim as it is: the core keeps what it ran, its port included. [call] is
/// told the claim it leaves once it went through, null when it would not
/// change it ([PortUse.moves]), so a call whose answer is lost can have it
/// kept for when the core turns out to have taken it. [tries] as
/// [PortProbe.usable].
Future<({T? result, bool taken, bool lost})> throughPortGate<T>(
  PortUse use, {
  required Future<T> Function(Set<int>? portsIfRan) call,
  required bool Function(T result) ok,
  int? tries,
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
      );
  if (taken && use.refuse) return (result: null, taken: true, lost: false);
  final portsIfRan = use.moves ? {if (port > 0 && !taken) port} : null;
  final result = await call(portsIfRan);
  if (ok(result)) {
    if (use.verify && port > 0 && !await coreAnswers(use)) {
      await _record(const {});
      return (result: null, taken: true, lost: true);
    }
    if (portsIfRan != null) await _record(portsIfRan);
  }
  return (result: result, taken: taken, lost: false);
}

Future<void> _record(Set<int> ports) async {
  try {
    await corePort.record(ports);
  } on Exception {
    // Unkept, the next call tries its port again.
  }
}

/// The check of the port our core listens on. It is made on the Android
/// side (LocalPort), where a start without the app (the tile) makes it
/// too, so the two cannot disagree on where the core binds, how long a
/// port is waited for, or whether the core answers.
abstract interface class PortProbe {
  /// Free where the core serves this device, for TCP, now or within a few
  /// tries for a program that lets go of it a moment later. Only TCP there:
  /// it is the one refusal sure enough to make before a start, as a false
  /// one would keep "Port only" from starting at all. A port taken for
  /// UDP, on IPv6 or on the LAN's addresses fails the core's bind, which
  /// closes its TCP listener too: [answers] sees it. [tries] null is
  /// Android's own count; a call that goes on with the port taken needs one.
  Future<bool> usable(
    int port, {
    required bool lan,
    required String bindAddress,
    int? tries,
  });

  /// Whether the core answers on [port] where this device reaches it,
  /// within a second.
  Future<bool> answers(
    int port, {
    required bool lan,
    required String bindAddress,
  });
}

/// [PortProbe] through the app's channel (PortCalls.kt); without one (not
/// on Android) nothing is refused.
class AppPortProbe implements PortProbe {
  final App? _app;

  const AppPortProbe(this._app);

  @override
  Future<bool> usable(
    int port, {
    required bool lan,
    required String bindAddress,
    int? tries,
  }) async =>
      await _app?.portUsable(
        port,
        lan: lan,
        bindAddress: bindAddress,
        tries: tries,
      ) ??
      true;

  @override
  Future<bool> answers(
    int port, {
    required bool lan,
    required String bindAddress,
  }) async =>
      await _app?.portAnswers(port, lan: lan, bindAddress: bindAddress) ?? true;
}

/// Where the port is checked; a test hands its own.
PortProbe portProbe = AppPortProbe(app);

/// Whether "Port only" may listen on [port] ([PortProbe.usable]). Our own
/// core's port is told apart by the claim, not here. A check that did not
/// answer refuses nothing: a false refusal would keep "Port only" from
/// starting at all.
Future<bool> portUsable(
  int port, {
  bool lan = false,
  String bindAddress = '*',
  int? tries,
}) async {
  try {
    return await portProbe.usable(
      port,
      lan: lan,
      bindAddress: bindAddress,
      tries: tries,
    );
  } on Exception {
    return true;
  }
}

/// Whether the core answers on its port ([PortProbe.answers]). What a check
/// beforehand cannot see (a bind that failed for a reason it did not meet)
/// shows here. A check that did not answer is not taken for a port lost,
/// as [portUsable] does not take it for one taken.
Future<bool> coreAnswers(PortUse use) async {
  try {
    return await portProbe.answers(
      use.port,
      lan: use.lan,
      bindAddress: use.bindAddress,
    );
  } on Exception {
    return true;
  }
}

extension on InternetAddress {
  bool get isAny =>
      this == InternetAddress.anyIPv4 || this == InternetAddress.anyIPv6;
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
/// wildcard. TCP and UDP (SOCKS UDP) on each. For the wide probe
/// ([portFreeEverywhere]) and the login rule; a start's own check is
/// [PortProbe]'s.
List<InternetAddress> coreBindAddresses({
  required bool lan,
  String bindAddress = '*',
}) {
  if (!lan) return [InternetAddress.loopbackIPv4];
  final explicit = InternetAddress.tryParse(bindAddress);
  return explicit == null || explicit.isAny
      ? [InternetAddress.anyIPv4, InternetAddress.anyIPv6]
      : [explicit];
}

/// Whether [port] is free everywhere the core binds it ([coreBindAddresses]),
/// for TCP and UDP both, IPv6 tried on its own. Too wary to refuse a start
/// with (one false "taken" would keep "Port only" from starting at all),
/// it only decides whether a report of a taken port may go: a conflict for
/// UDP, on IPv6 or on the LAN's addresses keeps it.
Future<bool> portFreeEverywhere(
  int port, {
  bool lan = false,
  String bindAddress = '*',
}) async {
  for (final address in coreBindAddresses(lan: lan, bindAddress: bindAddress)) {
    final v6 = address.type == InternetAddressType.IPv6;
    try {
      final tcp = await ServerSocket.bind(address, port, v6Only: true);
      await tcp.close();
      final udp = await RawDatagramSocket.bind(
        address,
        port,
        reuseAddress: false,
      );
      await _closed(udp);
    } on SocketException catch (e) {
      // A system without IPv6: the core binds IPv4 alone.
      if (v6 && _noIPv6(e)) continue;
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
