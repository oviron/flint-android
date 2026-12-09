import 'dart:io';

import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The local port another program holds, which «Только порт» could not take;
/// null when there is none. Gone once the port is another.
class PortTaken extends Notifier<int?> {
  @override
  int? build() {
    ref.listen(patchClashConfigProvider.select((c) => c.mixedPort), (a, b) {
      if (a != b) state = null;
    });
    return null;
  }

  void set(int? port) => state = port;

  /// A new [port] for «Только порт» while it runs, which another program
  /// holds: the setting goes back to the port the core listens on
  /// ([listened]), so what is kept and shown is what runs, and [port] is
  /// reported.
  ///
  /// A newer pick made while [port] was being tried is left to its own try.
  void refuse(int port, {required int listened}) {
    if (ref.read(patchClashConfigProvider).mixedPort != port) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(mixedPort: listened));
    state = port;
  }
}

final portTakenProvider = NotifierProvider<PortTaken, int?>(PortTaken.new);

/// Whether [port] is free to listen on: on the loopback, and on every
/// address too when the LAN may use it ([lan]). The core reports a port it
/// could not take only in its log, and runs on all the same.
Future<bool> portFree(int port, {bool lan = false}) async {
  for (final address in [
    InternetAddress.loopbackIPv4,
    if (lan) InternetAddress.anyIPv4,
  ]) {
    try {
      final socket = await ServerSocket.bind(address, port);
      await socket.close();
    } on SocketException {
      return false;
    }
  }
  return true;
}

/// Whether «Только порт» may listen on [port]: yes when our own core holds
/// it already ([owned], the port its running listener took), which no probe
/// could tell from another program's; else when it is free, tried a few
/// times ([tries], [wait]) for a core that stopped a moment ago to let go.
Future<bool> portUsable(
  int port, {
  bool lan = false,
  int? owned,
  int tries = 4,
  Duration wait = const Duration(milliseconds: 400),
}) async {
  if (owned == port) return true;
  for (var i = 0; i < tries; i++) {
    if (i > 0) await Future<void>.delayed(wait);
    if (await portFree(port, lan: lan)) return true;
  }
  return false;
}
