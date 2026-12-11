import 'dart:convert';

import 'package:flint/network_rules/now.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _homeOff = NetworkRule(
  id: 2,
  name: 'Home',
  conditions: [WifiNamed('Home')],
  action: NetworkAction.turnOff,
  priority: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.oviron.flint/network_rules');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return {'decision': 'STOP', 'ruleId': 2};
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        networkRulesStreamProvider.overrideWithValue(
          const AsyncData([_homeOff]),
        ),
        currentProfileIdProvider.overrideWithBuild((_, _) => 3),
        locationPermissionProvider.overrideWithBuild(
          (_, _) => LocationPermissionState.granted,
        ),
      ],
    );
    addTearDown(c.dispose);
    c.listen(networkRulesNowProvider, (_, _) {});
    return c;
  }

  test('before the service reports, Now shows its engine\'s answer', () async {
    final c = container();
    c.read(networkRulesSettingsProvider.notifier).setEnabled(true);
    c
        .read(currentNetworkSnapshotProvider.notifier)
        .update(const NetworkSnapshot.wifi(ssid: 'Home'));
    await c.read(networkRulesPreviewProvider.future);

    final now = c.read(networkRulesNowProvider);
    expect(now.decision, NetworkDecision.stop);
    expect(now.rule, _homeOff);
    // The engine got the rules as the service reads them, and the network.
    final args = (calls.last.arguments as Map).cast<String, Object?>();
    expect(args['type'], 'WIFI');
    expect(args['ssid'], 'Home');
    final mirror = jsonDecode(args['mirror']! as String) as Map;
    expect(mirror['enabled'], true);
    expect(mirror['activeProfileId'], 3);
    expect((mirror['rules'] as List).single['id'], 2);
  });

  test('the engine is not asked while the rules are off', () async {
    final c = container();
    expect(await c.read(networkRulesPreviewProvider.future), isNull);
    expect(calls, isEmpty);
  });

  test('while the engine thinks, Now says it is waiting', () async {
    final c = container();
    c.read(networkRulesSettingsProvider.notifier).setEnabled(true);
    final now = c.read(networkRulesNowProvider);
    expect(now.answer, NetworkRulesAnswer.waiting);
    expect(now.rule, isNull);
    await c.read(networkRulesPreviewProvider.future);
    expect(c.read(networkRulesNowProvider).answer, NetworkRulesAnswer.known);
  });

  test('no service to ask leaves Now saying so', () async {
    messenger.setMockMethodCallHandler(channel, null);
    final c = container();
    c.read(networkRulesSettingsProvider.notifier).setEnabled(true);
    await expectLater(
      c.read(networkRulesPreviewProvider.future),
      throwsA(isA<MissingPluginException>()),
    );
    final now = c.read(networkRulesNowProvider);
    expect(now.answer, NetworkRulesAnswer.unavailable);
    expect(now.decision, NetworkDecision.leaveAsIs);
  });
}
