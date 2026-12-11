import 'package:flint/controllers/config_updater.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_harness.dart';

// A hot update of the settings: when it goes through the port gate, and
// what it waits for.
void main() {
  setUpHome();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the port gate of an update', () {
    PortUse? use({
      bool changed = false,
      bool running = false,
      bool vpn = true,
    }) => updatePortUse(
      port: 7891,
      changed: changed,
      running: running,
      vpn: vpn,
      lan: false,
      bindAddress: '*',
    );

    test('stopped, the same port goes as it is', () {
      expect(use(), isNull);
    });

    test('stopped, a new port is tried, refused when taken only for the '
        'port alone', () {
      expect(use(changed: true, vpn: false)!.refuse, isTrue);
      expect(use(changed: true)!.refuse, isFalse);
      expect(use(changed: true)!.moves, isFalse);
    });

    test('running, any update moves the port; the port alone must answer '
        'on it', () {
      final port = use(running: true, vpn: false)!;
      expect((port.moves, port.verify, port.refuse), (true, true, false));
      final vpn = use(running: true)!;
      expect((vpn.moves, vpn.verify), (true, false));
    });
  });

  test('a LAN opened on the system proxy\'s port without a login waits for '
      'the apply that gives it one', () async {
    final h = harness(
      vpn: const VpnProps(systemProxy: true),
      patch: const ClashConfig(allowLan: true),
    );
    h.transactions.acceptedNow = const AcceptedConfig(
      generation: 1,
      yaml: 'mixed-port: 7890\n',
      snapshot: null,
      unknownOp: null,
    );

    await h.read(configUpdaterProvider).updateConfigNow();

    expect(h.transactions.updates, isEmpty);
  });

  test('an update the core takes is what runs: its port and LAN', () async {
    final h = harness();
    await h.controller.launch();
    h.transactions.acceptedNow = const AcceptedConfig(
      generation: 1,
      yaml: 'mixed-port: 7890\nauthentication: [flint:made-up]\n',
      snapshot: null,
      unknownOp: null,
    );

    await h.read(configUpdaterProvider).updateConfigNow();

    expect(h.transactions.updates, hasLength(1));
    expect(h.read(appliedCoreProvider).port, 7890);
  });
}
