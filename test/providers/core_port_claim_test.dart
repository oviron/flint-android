import 'dart:io';

import 'package:flint/providers/port_taken.dart';
import 'package:flutter_test/flutter_test.dart';

/// The claim as Kotlin keeps it: for the life of the core's process.
class _Claim implements CorePortStore {
  int? port;

  @override
  Future<int?> owned() async => port;

  @override
  Future<void> record(int? port) async => this.port = port;

  // The core's process died: whatever it claimed is gone with it.
  void processDied() => port = null;
}

void main() {
  late _Claim claim;
  final sockets = <ServerSocket>[];

  setUp(() {
    claim = _Claim();
    corePort = claim;
  });

  tearDown(() async {
    for (final s in sockets) {
      await s.close();
    }
    sockets.clear();
  });

  // Something listens on a port: our core, or another program.
  Future<int> listen([int port = 0]) async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    sockets.add(socket);
    return socket.port;
  }

  Future<int> freePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  Future<bool> claimed(int port) =>
      claimPort(port, tries: 1, wait: Duration.zero);

  // The core takes a config holding [port] after its claim passed: it opens
  // the port and the port is ours.
  Future<void> coreTakes(int port) async {
    expect(await claimed(port), isTrue);
    await listen(port);
    await claim.record(port);
  }

  test('a fresh launch opens the port, and «Подключить» takes it', () async {
    final port = await freePort();
    // The launch applies the profile: the core opens the port, service off.
    await coreTakes(port);
    // «Подключить» in «Только порт»: the port is ours, not taken.
    expect(await claimed(port), isTrue);
  });

  test('the VPN keeps the port for «Только порт»', () async {
    final port = await freePort();
    await coreTakes(port); // with the VPN
    // Switched to «Только порт»: the VPN stops, the core keeps the port.
    expect(await claimed(port), isTrue);
  });

  test('after a tile start the app takes the port as ours, and a taken '
      'one is refused on the first try', () async {
    final port = await freePort();
    // The tile without the app: Kotlin found it free, the core took it and
    // the claim was kept.
    await listen(port);
    claim.port = port;
    // The app opens onto the running core.
    expect(await claimed(port), isTrue);
    // A port another program holds.
    final foreign = await listen();
    expect(await claimed(foreign), isFalse);
  });

  test('once the core process died the port is tried again', () async {
    final port = await freePort();
    await coreTakes(port);
    claim.processDied();
    // Its port went with it, and another program took it meanwhile.
    await sockets.removeLast().close();
    await listen(port);
    expect(await claimed(port), isFalse);
  });

  test('an unreadable claim is no claim', () async {
    corePort = _Broken();
    final foreign = await listen();
    expect(await ownedCorePort(), isNull);
    expect(await claimed(foreign), isFalse);
  });
}

class _Broken implements CorePortStore {
  @override
  Future<int?> owned() async => throw Exception('no channel');

  @override
  Future<void> record(int? port) async {}
}
