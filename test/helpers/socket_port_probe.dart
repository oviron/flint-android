import 'dart:io';

import 'package:flint/core/port_gate.dart';

/// LocalPort for tests that hold ports with real sockets: TCP where this
/// device reaches the core (the address the config binds alone, else the
/// IPv4 loopback), tried once.
class SocketPortProbe implements PortProbe {
  const SocketPortProbe();

  InternetAddress _at(bool lan, String bindAddress) {
    final explicit = lan ? InternetAddress.tryParse(bindAddress) : null;
    return explicit == null ||
            explicit == InternetAddress.anyIPv4 ||
            explicit == InternetAddress.anyIPv6
        ? InternetAddress.loopbackIPv4
        : explicit;
  }

  @override
  Future<bool> usable(
    int port, {
    required bool lan,
    required String bindAddress,
    int? tries,
  }) async {
    try {
      await (await ServerSocket.bind(_at(lan, bindAddress), port)).close();
      return true;
    } on SocketException {
      return false;
    }
  }

  @override
  Future<bool> answers(
    int port, {
    required bool lan,
    required String bindAddress,
  }) async {
    try {
      (await Socket.connect(
        _at(lan, bindAddress),
        port,
        timeout: const Duration(seconds: 1),
      )).destroy();
      return true;
    } on SocketException {
      return false;
    }
  }
}
