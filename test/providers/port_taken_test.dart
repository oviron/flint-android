import 'dart:io';

import 'package:flint/providers/config.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/socket_port_probe.dart';

void main() {
  test('the wide probe binds where the core does', () {
    final v4 = InternetAddress('192.0.2.10');
    for (final (lan, bind, addresses) in [
      (false, '*', [InternetAddress.loopbackIPv4]),
      // Without the LAN the bind address is not used.
      (false, '0.0.0.0', [InternetAddress.loopbackIPv4]),
      (true, '*', [InternetAddress.anyIPv4, InternetAddress.anyIPv6]),
      // Go listens on a wildcard for both stacks.
      (true, '0.0.0.0', [InternetAddress.anyIPv4, InternetAddress.anyIPv6]),
      (true, '::', [InternetAddress.anyIPv4, InternetAddress.anyIPv6]),
      (true, '192.0.2.10', [v4]),
      (true, '127.0.0.1', [InternetAddress.loopbackIPv4]),
      // A name is not looked up: tried as the wildcard.
      (true, 'lan.example', [InternetAddress.anyIPv4, InternetAddress.anyIPv6]),
    ]) {
      expect(
        coreBindAddresses(lan: lan, bindAddress: bind),
        addresses,
        reason: '$lan $bind',
      );
    }
    expect(bindAddressOf(null), '*');
    expect(bindAddressOf(const {'bind-address': ''}), '*');
    expect(bindAddressOf(const {'bind-address': '0.0.0.0'}), '0.0.0.0');
    expect(
      bindAddressOfYaml('mixed-port: 7890\nbind-address: 127.0.0.1\n'),
      '127.0.0.1',
    );
    expect(bindAddressOfYaml("bind-address: '*'\n"), '*');
    expect(bindAddressOfYaml('proxies: []\n'), '*');
  });

  test('the taken port is forgotten once the port is another', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(portTakenProvider.notifier).set(7890);
    expect(container.read(portTakenProvider), 7890);
    container
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(mixedPort: 7891));
    expect(container.read(portTakenProvider), isNull);
  });

  test('a taken port refused while it runs keeps the one that runs', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final config = container.read(patchClashConfigProvider.notifier);
    config.update((c) => c.copyWith(mixedPort: 7890));
    // The setting was changed to a port another program holds.
    config.update((c) => c.copyWith(mixedPort: 7891));
    container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
    expect(container.read(patchClashConfigProvider).mixedPort, 7890);
    expect(container.read(portTakenProvider), 7891);
    // Another port later is a new try.
    config.update((c) => c.copyWith(mixedPort: 7892));
    expect(container.read(portTakenProvider), isNull);
  });

  test('a change the core lost goes back to the port and LAN that worked', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final config = container.read(patchClashConfigProvider.notifier);
    config.update((c) => c.copyWith(mixedPort: 7890, allowLan: false));
    config.update((c) => c.copyWith(mixedPort: 7891, allowLan: true));
    container
        .read(portTakenProvider.notifier)
        .lose(7891, listened: 7890, lan: false);
    final now = container.read(patchClashConfigProvider);
    expect(now.mixedPort, 7890);
    expect(now.allowLan, isFalse);
    expect(container.read(portTakenProvider), 7891);
  });

  test('the report goes once its cause does', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    corePort = _Claim({});
    final taken = container.read(portTakenProvider.notifier);
    final held = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    taken.set(held.port);
    // Still held: it stays.
    await taken.recheck();
    expect(container.read(portTakenProvider), held.port);
    // The other program let go of it.
    await held.close();
    await taken.recheck();
    expect(container.read(portTakenProvider), isNull);
    // Held for UDP alone, which a start does not refuse for: the report
    // stays until it is let go of too.
    final udp = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      reuseAddress: false,
    );
    taken.set(udp.port);
    await taken.recheck();
    expect(container.read(portTakenProvider), udp.port);
    udp.close();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await taken.recheck();
    expect(container.read(portTakenProvider), isNull);
    // A start or a change on the port goes through: its report goes, not
    // another port's.
    taken.set(7891);
    taken.worked(7890);
    expect(container.read(portTakenProvider), 7891);
    taken.worked(7891);
    expect(container.read(portTakenProvider), isNull);
    // The LAN turned is another try.
    taken.set(7891);
    container
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(allowLan: !c.allowLan));
    expect(container.read(portTakenProvider), isNull);
  });

  test('a late refusal leaves a newer pick to its own try', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final config = container.read(patchClashConfigProvider.notifier);
    config.update((c) => c.copyWith(mixedPort: 7891));
    // 7892 was picked while 7891 was still being tried.
    config.update((c) => c.copyWith(mixedPort: 7892));
    container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
    expect(container.read(patchClashConfigProvider).mixedPort, 7892);
    expect(container.read(portTakenProvider), isNull);
  });

  group('a port «Только порт» may take', () {
    setUp(() => portProbe = const SocketPortProbe());

    test('our own core holds it: a switch from the VPN keeps it', () async {
      final ours = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(ours.close);
      expect(await claimPortWith({ours.port}, ours.port), isTrue);
    });

    test('another program holds it: refused', () async {
      final foreign = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(foreign.close);
      expect(await portUsable(foreign.port), isFalse);
      // Ours was another port.
      expect(await claimPortWith({foreign.port + 1}, foreign.port), isFalse);
    });
  });
}

class _Claim implements CorePortStore {
  final Set<int> ports;

  _Claim(this.ports);

  @override
  Future<Set<int>> owned() async => ports;

  @override
  Future<void> record(Set<int> ports) async {}
}

// [claimPort] with our core holding [owned].
Future<bool> claimPortWith(Set<int> owned, int port) {
  corePort = _Claim(owned);
  return claimPort(port);
}
