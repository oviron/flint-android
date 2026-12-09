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

  test('a port another program holds for UDP is not free', () async {
    final held = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      reuseAddress: false,
    );
    addTearDown(held.close);
    expect(await portFree(held.port), isFalse);
    expect(await portUsable(held.port, tries: 1, wait: Duration.zero), isFalse);
  });

  test(
    'held for the LAN only, it is not free for a port the LAN uses',
    () async {
      final held = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
      addTearDown(held.close);
      expect(await portFree(held.port, lan: true), isFalse);
    },
  );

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
