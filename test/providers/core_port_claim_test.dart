import 'dart:io';

import 'package:flint/common/start_config.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/socket_port_probe.dart';

/// The claim as Kotlin keeps it: for the life of the core's process.
class _Claim implements CorePortStore {
  Set<int> ports = {};

  @override
  Future<Set<int>> owned() async => ports;

  @override
  Future<void> record(Set<int> ports) async => this.ports = ports;
}

/// Our core as the reports found it: a config opens its port whether the
/// service runs or not and keeps it after a stop; an update while its
/// listeners are down only takes the port for their next start.
class _Core {
  ServerSocket? socket;
  int configPort = 0;
  bool listening = false;

  /// Its next bind fails for a reason the probe does not try (UDP, IPv6,
  /// the LAN's addresses): mihomo then closes its TCP listener too.
  bool failsBind = false;

  Future<void> _bind(int port) async {
    if (socket?.port == port && !failsBind) return;
    await socket?.close();
    socket = null;
    if (port > 0 && !failsBind) {
      try {
        socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
      } on SocketException {
        // As mihomo: the bind error goes to the log, the core runs on.
      }
    }
  }

  Future<String> setup(int port) async {
    configPort = port;
    await _bind(port);
    return '';
  }

  Future<String> update(int port) async {
    configPort = port;
    if (listening) await _bind(port);
    return '';
  }

  Future<bool> startListener() async {
    listening = true;
    await _bind(configPort);
    return true;
  }

  void stop() => listening = false;

  Future<void> close() async => socket?.close();
}

void main() {
  late _Claim claim;
  late _Core core;
  final others = <ServerSocket>[];

  setUp(() {
    claim = _Claim();
    corePort = claim;
    portProbe = const SocketPortProbe();
    core = _Core();
  });

  tearDown(() async {
    await core.close();
    for (final s in others) {
      await s.close();
    }
    others.clear();
  });

  Future<int> freePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  // Another program listens on [port].
  Future<void> another(int port) async =>
      others.add(await ServerSocket.bind(InternetAddress.loopbackIPv4, port));

  Future<({T? result, bool taken, bool lost})> gate<T>(
    PortUse use,
    Future<T> Function() call,
    bool Function(T) ok, {
    bool clearsOnFailure = false,
  }) => throughPortGate(
    use,
    call: call,
    ok: ok,
    clearsOnFailure: clearsOnFailure,
  );

  Future<bool> setup(int port) async => !(await gate(
    PortUse(port),
    () => core.setup(port),
    (m) => m.isEmpty,
  )).taken;

  Future<String?> update(int port, {required bool refuse}) async => (await gate(
    PortUse(port, refuse: refuse, moves: core.listening),
    () => core.update(port),
    (m) => m.isEmpty,
  )).result;

  // A hot change of something else (the log level) while it runs: the core
  // opens its port again if it could not before.
  Future<String?> touch({required bool refuse}) async =>
      update(core.configPort, refuse: refuse);

  // «Только порт» (refused when taken, and checked that the core answers),
  // or the VPN.
  Future<bool> start({
    bool refuse = true,
    bool lan = false,
    String bindAddress = '*',
  }) async =>
      (await gate(
        PortUse(
          core.configPort,
          lan: lan,
          bindAddress: bindAddress,
          refuse: refuse,
          verify: refuse,
        ),
        core.startListener,
        (started) => started,
      )).result ??
      false;

  test('a fresh launch, then «Подключить»', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    expect(core.socket?.port, port);
    expect(await start(), isTrue);
    // The start's own apply after it.
    expect(await setup(port), isTrue);
    expect(claim.ports, {port});
  });

  test('off, a new port, then a start from the app and its apply', () async {
    final old = await freePort();
    expect(await setup(old), isTrue);
    final port = await freePort();
    // Off: the core takes the port for the next start and keeps the old one,
    // which alone is ours until the start opens the new one.
    expect(await update(port, refuse: true), '');
    expect(core.socket?.port, old);
    expect(claim.ports, {old});
    // Back to the old port meanwhile: ours, no try.
    expect(await update(old, refuse: true), '');
    expect(await update(port, refuse: true), '');
    // «Подключить»: the listeners move to the new port, which is ours now.
    expect(await start(), isTrue);
    expect(core.socket?.port, port);
    expect(claim.ports, {port});
    expect(await setup(port), isTrue);
    expect(claim.ports, {port});
  });

  test(
    'off, a new port another program takes before the start: refused',
    () async {
      final old = await freePort();
      expect(await setup(old), isTrue);
      final port = await freePort();
      expect(await update(port, refuse: true), '');
      // Hours later, another program takes it.
      await another(port);
      expect(await start(), isFalse);
      expect(core.listening, isFalse);
      expect(claim.ports, {old});
    },
  );

  test('a port the VPN could not take, freed, is taken by the next hot '
      'change and is ours for «Только порт»', () async {
    final port = await freePort();
    await another(port);
    expect(await setup(port), isFalse);
    expect(await start(refuse: false), isTrue); // the VPN runs without it
    expect(claim.ports, isEmpty);
    // The other program quits; the log level changes.
    await others.removeLast().close();
    expect(await touch(refuse: false), '');
    expect(core.socket?.port, port);
    expect(claim.ports, {port});
    // Switched to «Только порт»: the port is ours.
    core.stop();
    expect(await start(), isTrue);
  });

  test(
    'a port taken at launch and freed later starts, and stays ours',
    () async {
      final port = await freePort();
      await another(port);
      expect(await setup(port), isFalse);
      expect(claim.ports, isEmpty);
      // The other program quits.
      await others.removeLast().close();
      expect(await start(), isTrue);
      expect(core.socket?.port, port);
      // The apply after the start finds the port ours.
      expect(await setup(port), isTrue);
    },
  );

  test('a refused start does not stick: the next one tries again', () async {
    final port = await freePort();
    await another(port);
    core.configPort = port;
    expect(await start(), isFalse);
    // The other program quits; «Подключить» again.
    await others.removeLast().close();
    expect(await start(), isTrue);
    expect(claim.ports, {port});
  });

  test('run 19: the LAN on with IPv6 held elsewhere is refused by the start '
      'check', () async {
    final port = await freePort();
    // The launch opened the port on the loopback: ours.
    expect(await setup(port), isTrue);
    expect(claim.ports, {port});
    // The LAN on, with another program on [::1]: the core's wildcard bind
    // fails and it closes its listener.
    final v6 = await ServerSocket.bind(
      InternetAddress.loopbackIPv6,
      port,
      v6Only: true,
    );
    others.add(v6);
    core.failsBind = true;
    expect(await start(lan: true), isFalse);
    expect(claim.ports, isEmpty);
  });

  test('a port held for UDP alone is refused by the start check', () async {
    final port = await freePort();
    final udp = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      port,
      reuseAddress: false,
    );
    addTearDown(udp.close);
    // TCP is free, so the probe lets it through; the core's UDP bind fails.
    core.configPort = port;
    core.failsBind = true;
    expect(await start(), isFalse);
    expect(claim.ports, isEmpty);
  });

  test('a hot change the core loses goes back to the port that worked, '
      'which a start without the app then loads', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    expect(await start(), isTrue);
    // 7891 held for UDP alone: the probe lets it through, the core's bind
    // fails and it answers on no port.
    final other = await freePort();
    final udp = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      other,
      reuseAddress: false,
    );
    core.failsBind = true;
    final lost = await gate(
      PortUse(other, refuse: true, verify: true),
      () => core.update(other),
      (m) => m.isEmpty,
    );
    expect(lost.result, isNull);
    expect(lost.lost, isTrue);
    expect(claim.ports, isEmpty);
    // The settings go back to the port that worked, which the update that
    // follows hands the core, and writes for a start without the app.
    core.failsBind = false;
    final back = await gate(
      PortUse(port, verify: true),
      () => core.update(port),
      (m) => m.isEmpty,
    );
    expect(back.result, '');
    expect(claim.ports, {port});
    final written = withHotChanges(
      {'mixed-port': other, 'allow-lan': false},
      UpdateParams(
        tun: const Tun(),
        mixedPort: port,
        allowLan: false,
        findProcessMode: null,
        mode: Mode.rule,
        logLevel: LogLevel.info,
        ipv6: false,
        tcpConcurrent: false,
      ),
    );
    expect(written['mixed-port'], port);
    // The holder exits; a start from the tile, on the port the file has.
    udp.close();
    core.stop();
    core.configPort = written['mixed-port'] as int;
    expect(await start(), isTrue);
  });

  test('a start in every mode is not refused', () async {
    for (final (lan, bind) in [
      (false, '*'),
      (true, '*'),
      (true, '0.0.0.0'),
      (true, '::'),
      (true, '127.0.0.1'),
    ]) {
      await core.close();
      core = _Core();
      claim.ports = {};
      final port = await freePort();
      core.configPort = port;
      expect(
        await start(lan: lan, bindAddress: bind),
        isTrue,
        reason: '$lan $bind',
      );
      core.stop();
      // Again on our own listener, idle meanwhile.
      expect(
        await start(lan: lan, bindAddress: bind),
        isTrue,
        reason: '$lan $bind again',
      );
    }
  });

  test('the VPN keeps the port for «Только порт»', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    expect(await start(refuse: false), isTrue); // with the VPN
    core.stop(); // switched: the VPN stops, the core keeps the port
    expect(await start(), isTrue);
  });

  test('a change to a taken port while it runs is refused at once', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    expect(await start(), isTrue);
    final foreign = await freePort();
    await another(foreign);
    expect(await update(foreign, refuse: true), isNull);
    // Not handed to the core: it stays on its port, which stays ours.
    expect(core.configPort, port);
    expect(claim.ports, {port});
  });

  test('with the VPN a taken port goes on, and is not ours', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    expect(await start(refuse: false), isTrue);
    final foreign = await freePort();
    await another(foreign);
    expect(await update(foreign, refuse: false), '');
    expect(claim.ports, isEmpty);
  });

  test('a config the core refuses leaves no port ours', () async {
    final port = await freePort();
    expect(await setup(port), isTrue);
    await gate(
      PortUse(port),
      () async => 'bad config',
      (m) => m.isEmpty,
      clearsOnFailure: true,
    );
    expect(claim.ports, isEmpty);
  });

  test('an unreadable claim is no claim', () async {
    corePort = _Broken();
    expect(await ownedCorePorts(), isEmpty);
    final foreign = await freePort();
    await another(foreign);
    expect(await claimPort(foreign), isFalse);
  });
}

class _Broken implements CorePortStore {
  @override
  Future<Set<int>> owned() async => throw Exception('no channel');

  @override
  Future<void> record(Set<int> ports) async {}
}
