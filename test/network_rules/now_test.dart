import 'package:flint/network_rules/now.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const home = NetworkSnapshot.wifi(ssid: 'Home');

  const anyWifiOn = NetworkRule(
    id: 1,
    name: 'Any Wi-Fi',
    conditions: [AnyWifi()],
    action: NetworkAction.turnOn,
    priority: 0,
  );
  const homeOff = NetworkRule(
    id: 2,
    name: 'Home',
    conditions: [WifiNamed('Home')],
    action: NetworkAction.turnOff,
    priority: 5,
  );
  const rules = [anyWifiOn, homeOff];
  // As the engine ranks them: the exact SSID first.
  const order = [(id: 2, tier: 2), (id: 1, tier: 1)];

  NetworkRulesNow describe({
    bool enabled = true,
    List<NetworkRule> rules = rules,
    NetworkSnapshot snapshot = home,
    NetworkRuleStatus? reported,
    NetworkRulePreview? preview,
    bool failed = false,
    bool locationGranted = true,
  }) => describeNetworkRulesNow(
    enabled: enabled,
    rules: rules,
    snapshot: snapshot,
    reported: reported,
    preview: preview,
    failed: failed,
    locationGranted: locationGranted,
  );

  NetworkRuleStatus status({
    NetworkSnapshot snapshot = home,
    NetworkDecision decision = NetworkDecision.stop,
    int? ruleId = 2,
    NetworkManualOverride? manualOverride,
  }) => NetworkRuleStatus(
    snapshot: snapshot,
    decision: decision,
    reason: '',
    ruleId: ruleId,
    manualOverride: manualOverride,
  );

  group('describeNetworkRulesNow', () {
    test('master switch off: no decision, rule or override', () {
      final now = describe(
        enabled: false,
        reported: status(manualOverride: NetworkManualOverride.vpnOn),
      );
      expect(now.enabled, false);
      expect(now.decision, NetworkDecision.leaveAsIs);
      expect(now.rule, isNull);
      expect(now.ruleNumber, isNull);
      expect(now.manualOverride, isNull);
      expect(now.isManual, false);
    });

    test('before the service reports, its engine previews the rule', () {
      final now = describe(
        preview: const NetworkRulePreview(
          decision: NetworkDecision.stop,
          ruleId: 2,
          order: order,
        ),
      );
      expect(now.enabled, true);
      expect(now.snapshot, home);
      expect(now.decision, NetworkDecision.stop);
      expect(now.rule, homeOff);
      // The exact SSID rule is evaluated first, so it is rule 1.
      expect(now.ruleNumber, 1);
      expect(now.isManual, false);
    });

    test('a preview of the default action names no rule', () {
      final now = describe(
        snapshot: const NetworkSnapshot.cellular(),
        preview: const NetworkRulePreview(decision: NetworkDecision.start),
      );
      expect(now.decision, NetworkDecision.start);
      expect(now.rule, isNull);
      expect(now.ruleNumber, isNull);
    });

    test('before any answer nothing is decided, and it says so', () {
      final now = describe();
      expect(now.enabled, true);
      expect(now.snapshot, home);
      expect(now.answer, NetworkRulesAnswer.waiting);
      expect(now.decision, NetworkDecision.leaveAsIs);
      expect(now.rule, isNull);
      expect(describe(failed: true).answer, NetworkRulesAnswer.unavailable);
    });

    test('a report or a preview is a known answer', () {
      expect(describe(reported: status()).answer, NetworkRulesAnswer.known);
      expect(
        describe(
          preview: const NetworkRulePreview(decision: NetworkDecision.start),
        ).answer,
        NetworkRulesAnswer.known,
      );
    });

    test('the service report wins over the preview', () {
      final now = describe(
        snapshot: const NetworkSnapshot.none(),
        preview: const NetworkRulePreview(
          decision: NetworkDecision.stop,
          order: order,
        ),
        reported: status(
          snapshot: home,
          decision: NetworkDecision.start,
          ruleId: 1,
        ),
      );
      expect(now.snapshot, home);
      expect(now.decision, NetworkDecision.start);
      expect(now.rule, anyWifiOn);
      expect(now.ruleNumber, 2);
    });

    // The app keeps no order of its own: whatever the engine says goes.
    test('the rule is numbered in the engine\'s order', () {
      final now = describe(
        reported: status(),
        preview: const NetworkRulePreview(
          decision: NetworkDecision.stop,
          order: [(id: 1, tier: 1), (id: 2, tier: 1)],
        ),
      );
      expect(now.rule, homeOff);
      expect(now.ruleNumber, 2);
    });

    test('a reported rule that no longer exists is no rule', () {
      final now = describe(reported: status(ruleId: 99));
      expect(now.rule, isNull);
      expect(now.ruleNumber, isNull);
    });

    test('manual on over a rule that says off', () {
      final now = describe(
        reported: status(manualOverride: NetworkManualOverride.vpnOn),
      );
      expect(now.manualOverride, NetworkManualOverride.vpnOn);
      expect(now.isManual, true);
      expect(now.decision, NetworkDecision.stop);
      expect(now.rule, homeOff);
    });

    test('manual off over a rule that says on', () {
      final now = describe(
        reported: status(
          decision: NetworkDecision.start,
          ruleId: 1,
          manualOverride: NetworkManualOverride.vpnOff,
        ),
      );
      expect(now.manualOverride, NetworkManualOverride.vpnOff);
      expect(now.isManual, true);
    });

    group('needsLocationPermission', () {
      test('Wi-Fi without a name and no location access', () {
        expect(
          describe(
            snapshot: const NetworkSnapshot.wifi(),
            locationGranted: false,
          ).needsLocationPermission,
          true,
        );
      });

      test('not when access is granted', () {
        expect(
          describe(
            snapshot: const NetworkSnapshot.wifi(),
          ).needsLocationPermission,
          false,
        );
      });

      test('not when the name is known or the network is not Wi-Fi', () {
        expect(describe(locationGranted: false).needsLocationPermission, false);
        expect(
          describe(
            snapshot: const NetworkSnapshot.cellular(),
            locationGranted: false,
          ).needsLocationPermission,
          false,
        );
      });

      test('uses the reported snapshot', () {
        expect(
          describe(
            locationGranted: false,
            reported: status(snapshot: const NetworkSnapshot.wifi()),
          ).needsLocationPermission,
          true,
        );
      });

      test('not while the master switch is off', () {
        expect(
          describe(
            enabled: false,
            snapshot: const NetworkSnapshot.wifi(),
            locationGranted: false,
          ).needsLocationPermission,
          false,
        );
      });
    });
  });
}
