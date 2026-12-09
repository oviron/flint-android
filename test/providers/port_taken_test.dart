import 'dart:async';
import 'dart:io';

import 'package:flint/providers/config.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a port another program holds is not free', () async {
    final held = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(held.close);
    expect(await portFree(held.port), isFalse);
    final free = held.port;
    await held.close();
    expect(await portFree(free), isTrue);
  });

  test('the probe binds where the core does', () {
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

  test('a specific IPv4 bind is free though IPv6 holds the port, a '
      'wildcard one is not', () async {
    final held = await ServerSocket.bind(
      InternetAddress.anyIPv6,
      0,
      v6Only: true,
    );
    addTearDown(held.close);
    expect(
      await portFree(held.port, lan: true, bindAddress: '127.0.0.1'),
      isTrue,
    );
    // The core binds IPv6 too for a wildcard: taken.
    expect(
      await portFree(held.port, lan: true, bindAddress: '0.0.0.0'),
      isFalse,
    );
    expect(await portFree(held.port, lan: true), isFalse);
  });

  // Another program holds the port: (where, for what) -> (loopback, LAN).
  for (final (holder, address, loopbackFree, lanFree) in [
    ('TCP', InternetAddress.loopbackIPv4, false, null),
    ('UDP', InternetAddress.loopbackIPv4, false, null),
    ('TCP', InternetAddress.anyIPv4, null, false),
    ('UDP', InternetAddress.anyIPv4, null, false),
    ('TCP', InternetAddress.anyIPv6, true, false),
    ('UDP', InternetAddress.anyIPv6, null, false),
  ]) {
    test('held for $holder on ${address.address}', () async {
      final int port;
      if (holder == 'TCP') {
        final held = await ServerSocket.bind(address, 0, v6Only: true);
        addTearDown(held.close);
        port = held.port;
      } else {
        final held = await RawDatagramSocket.bind(
          address,
          0,
          reuseAddress: false,
        );
        addTearDown(held.close);
        port = held.port;
      }
      if (loopbackFree != null) {
        expect(await portFree(port), loopbackFree, reason: 'loopback');
      }
      if (lanFree != null) {
        expect(await portFree(port, lan: true), lanFree, reason: 'LAN');
      }
    });
  }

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
    const wait = Duration(milliseconds: 20);

    test('our own core holds it: a switch from the VPN keeps it', () async {
      final ours = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(ours.close);
      expect(await portUsable(ours.port, owned: ours.port, wait: wait), isTrue);
    });

    test('another program holds it: refused', () async {
      final foreign = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(foreign.close);
      expect(await portUsable(foreign.port, wait: wait), isFalse);
      // Ours was another port.
      expect(
        await portUsable(foreign.port, owned: foreign.port + 1, wait: wait),
        isFalse,
      );
    });

    test('a core that stopped a moment ago lets go of it', () async {
      final stopping = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = stopping.port;
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 30), stopping.close),
      );
      expect(
        await portUsable(
          port,
          tries: 10,
          wait: const Duration(milliseconds: 20),
        ),
        isTrue,
      );
    });
  });
}
