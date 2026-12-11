import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NetworkRulesPlugin.parseStatus', () {
    test('wifi + start carries ssid, reason, rule and override', () {
      final s = NetworkRulesPlugin.parseStatus(const {
        'type': 'WIFI',
        'ssid': 'Home',
        'decision': 'START',
        'reason': 'matched',
        'ruleId': 4,
        'override': 'VPN_OFF',
        'number': 12,
      });
      expect(s.snapshot.type.name, 'wifi');
      expect(s.snapshot.ssid, 'Home');
      expect(s.decision, NetworkDecision.start);
      expect(s.reason, 'matched');
      expect(s.ruleId, 4);
      expect(s.manualOverride, NetworkManualOverride.vpnOff);
      expect(s.overridden, true);
      // The engine's decision number orders it against a switch's start.
      expect(s.number, 12);
      expect(s.held, isFalse);
    });

    // A start the service holds back: the rule's profile has no config.
    test('a held start names its profile', () {
      final s = NetworkRulesPlugin.parseStatus(const {
        'decision': 'START',
        'number': 13,
        'profileId': 8,
        'held': true,
      });
      expect(s.decision, NetworkDecision.start);
      expect(s.held, isTrue);
      expect(s.profileId, 8);
    });

    test('override direction maps each wire value', () {
      NetworkManualOverride? parse(String? value) =>
          NetworkRulesPlugin.parseStatus({'override': value}).manualOverride;
      expect(parse('VPN_ON'), NetworkManualOverride.vpnOn);
      expect(parse('VPN_OFF'), NetworkManualOverride.vpnOff);
      expect(parse('PROFILE'), NetworkManualOverride.profile);
      expect(parse(null), isNull);
      expect(parse('FUTURE'), isNull);
    });

    test('cellular + stop', () {
      final s = NetworkRulesPlugin.parseStatus(const {
        'type': 'CELLULAR',
        'decision': 'STOP',
      });
      expect(s.snapshot.type.name, 'cellular');
      expect(s.decision, NetworkDecision.stop);
    });

    test('ethernet + unknown decision defaults to leaveAsIs', () {
      final s = NetworkRulesPlugin.parseStatus(const {
        'type': 'ETHERNET',
        'decision': 'WHAT',
      });
      expect(s.snapshot.type.name, 'ethernet');
      expect(s.decision, NetworkDecision.leaveAsIs);
    });

    test('unknown type maps to none, missing fields default', () {
      final s = NetworkRulesPlugin.parseStatus(const {});
      expect(s.snapshot.type.name, 'none');
      expect(s.snapshot.ssid, isNull);
      expect(s.decision, NetworkDecision.leaveAsIs);
      expect(s.reason, '');
      expect(s.overridden, false);
      expect(s.ruleId, isNull);
      expect(s.manualOverride, isNull);
    });
  });

  group('NetworkRulesPlugin.resumeAutomation', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('io.github.oviron.flint/network_rules');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('asks the resident service to resume automation', () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return true;
          });
      await const NetworkRulesPlugin().resumeAutomation();
      expect(calls, ['resumeAutomation']);
    });
  });

  group('NetworkRulesPlugin.preview', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('io.github.oviron.flint/network_rules');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('hands the mirror and the network to the service engine', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return {
              'decision': 'STOP',
              'ruleId': 7,
              'order': [
                {'id': 7, 'tier': 2},
                {'id': 3, 'tier': 1},
              ],
            };
          });
      final preview = await const NetworkRulesPlugin().preview(
        mirror: '{"enabled":true}',
        snapshot: const NetworkSnapshot.wifi(ssid: 'Home'),
      );
      expect(calls.single.method, 'preview');
      expect(calls.single.arguments, {
        'mirror': '{"enabled":true}',
        'type': 'WIFI',
        'ssid': 'Home',
      });
      expect(preview?.decision, NetworkDecision.stop);
      expect(preview?.ruleId, 7);
      // The engine's order is the app's.
      expect(preview?.order, [(id: 7, tier: 2), (id: 3, tier: 1)]);
    });

    test('the default action comes with no rule', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => {'decision': 'START', 'ruleId': null},
          );
      final preview = await const NetworkRulesPlugin().preview(
        mirror: '{}',
        snapshot: const NetworkSnapshot.cellular(),
      );
      expect(preview?.decision, NetworkDecision.start);
      expect(preview?.ruleId, isNull);
    });
  });

  group('a profile switch the resident service hands over', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('io.github.oviron.flint/network_rules');
    const plugin = NetworkRulesPlugin();

    tearDown(() {
      plugin.clearHandlers();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('comes with the number the switch is named by', () async {
      final switches = <(int, int, bool, int?)>[];
      plugin.setHandlers(
        onStatus: (_) {},
        onSwitchProfile: (profileId, request, start, number) =>
            switches.add((profileId, request, start, number)),
      );
      Future<void> push(Map<String, Object> arguments) =>
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .handlePlatformMessage(
                channel.name,
                const StandardMethodCodec().encodeMethodCall(
                  MethodCall('switchProfile', arguments),
                ),
                (_) {},
              );
      await push({'profileId': 4, 'request': 9, 'start': false});
      // The tunnel down, the rule wants it up with the profile: the start
      // goes with the switch.
      // With the number of the decision it belongs to.
      await push({'profileId': 5, 'request': 10, 'start': true, 'number': 7});
      expect(switches, [(4, 9, false, null), (5, 10, true, 7)]);
    });

    test('is said to have ended with its number and the profile', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return true;
          });
      await plugin.switchSettled(9, 2);
      await plugin.switchSettled(10, null);
      expect(calls.map((c) => c.method), ['switchSettled', 'switchSettled']);
      expect(calls.map((c) => c.arguments), [
        {'request': 9, 'profileId': 2},
        {'request': 10, 'profileId': null},
      ]);
    });

    // A switch dropped in its turn is told apart from one that ended.
    test('is said to have been dropped with its number', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return true;
          });
      await plugin.switchDropped(11, 1);
      expect(calls.single.method, 'switchDropped');
      // With the profile that runs, which the service then expects.
      expect(calls.single.arguments, {'request': 11, 'profileId': 1});
    });
  });
}
