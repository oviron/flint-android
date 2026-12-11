import 'dart:convert';

import 'package:flint/network_rules/now.dart';
import 'package:flint/network_rules/plugin.dart';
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
      return {
        'decision': 'STOP',
        'ruleId': 2,
        'order': [
          {'id': 2, 'tier': 2},
        ],
      };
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

  // The rules page lists them in the engine's order, on or off.
  test('with the rules off the engine is asked for the order alone', () async {
    final c = container();
    final preview = await c.read(networkRulesPreviewProvider.future);
    expect(preview?.order, [(id: 2, tier: 2)]);
    final now = c.read(networkRulesNowProvider);
    expect(now.enabled, isFalse);
    expect(now.decision, NetworkDecision.leaveAsIs);
    expect(now.rule, isNull);
  });

  test('the order is asked for while the service reports', () async {
    final c = container();
    c.read(networkRulesSettingsProvider.notifier).setEnabled(true);
    c
        .read(lastNetworkRuleStatusProvider.notifier)
        .update(
          const NetworkRuleStatus(
            snapshot: NetworkSnapshot.wifi(ssid: 'Home'),
            decision: NetworkDecision.stop,
            reason: '',
            ruleId: 2,
          ),
        );
    await c.read(networkRulesPreviewProvider.future);
    final now = c.read(networkRulesNowProvider);
    expect(now.rule, _homeOff);
    expect(now.ruleNumber, 1);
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
