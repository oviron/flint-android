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
}
