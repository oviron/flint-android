import 'dart:io';

import 'package:flint/common/accepted.dart' show tunnelAppsFileName;
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// The app set a tunnel that just came up was established with, read from
// what the Android side wrote, and the rebuild it may need for an apply
// that landed before the read.
void main() {
  late ProviderContainer container;
  late List<String> logged;
  late List<AccessControlProps> checked;
  TunnelRunNotifier tunnel() => container.read(tunnelRunProvider.notifier);
  AccessControlProps? apps() => container.read(tunnelRunProvider).apps;

  final start = DateTime(2026, 12, 11, 9);
  const onlyFlint = AccessControlProps(
    enable: true,
    mode: AccessControlMode.acceptSelected,
    acceptList: ['io.github.oviron.flint.dev'],
  );
  const everyApp = AccessControlProps();

  setUp(() {
    container = ProviderContainer();
    logged = [];
    checked = [];
    final print = debugPrint;
    debugPrint = (text, {wrapWidth}) => logged.add(text ?? '');
    addTearDown(() => debugPrint = print);
    tunnel().up(start);
  });
  tearDown(() => container.dispose());

  Future<void> read(
    Future<AccessControlProps?> Function() read, {
    AccessControlProps? accepted,
  }) => readTunnelRunApps(
    tunnel(),
    start,
    read: read,
    accepted: () => accepted,
    check: checked.add,
  );

  test('an apply that landed first is compared with the set read', () async {
    await read(() async => onlyFlint, accepted: everyApp);

    expect(apps(), onlyFlint);
    expect(checked, [everyApp]);
    expect(logged, isEmpty);
  });

  test('with no config accepted yet, the apply to come compares', () async {
    await read(() async => onlyFlint);

    expect(apps(), onlyFlint);
    expect(checked, isEmpty);
  });

  test('a set that was not written or does not read is logged', () async {
    await read(() async => null, accepted: everyApp);

    expect(apps(), isNull);
    expect(checked, isEmpty);
    expect(logged, [contains(tunnelAppsFileName)]);
  });

  test('a read that fails is logged, not swallowed', () async {
    await read(() async => throw const FileSystemException('denied'));

    expect(apps(), isNull);
    expect(checked, isEmpty);
    expect(logged, [contains('denied')]);
  });

  test('a set read for a tunnel replaced meanwhile is dropped', () async {
    await readTunnelRunApps(
      tunnel(),
      start,
      read: () async {
        tunnel().up(start.add(const Duration(seconds: 1)));
        return onlyFlint;
      },
      accepted: () => everyApp,
      check: checked.add,
    );

    expect(apps(), isNull);
    expect(checked, isEmpty);
  });
}
