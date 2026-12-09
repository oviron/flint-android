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
