import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/ui/screens/settings/net_rule_draft.dart';
import 'package:flint/ui/screens/settings/net_rules.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import 'settings_host.dart';
import '../../finders.dart';

const _home = NetworkRule(
  id: 1,
  conditions: [WifiNamed('HOME'), AnyCellular()],
  matchMode: NetworkMatchMode.any,
  action: NetworkAction.turnOff,
  priority: 0,
);

class _FakeRepo extends NetworkRulesRepo {
  final added = <NetworkRule>[];
  final updated = <NetworkRule>[];
  final reorders = <List<int>>[];

  /// Holds [add] until completed, like a slow database.
  Completer<void>? gate;

  @override
  Future<void> reorder(List<int> idsInNewOrder) async {
    reorders.add(idsInNewOrder);
  }

  @override
  List<NetworkRule> build() => const [];

  @override
  Future<int> add(NetworkRule rule) async {
    added.add(rule);
    await gate?.future;
    return 1;
  }

  @override
  Future<int> update(NetworkRule rule) async {
    updated.add(rule);
    return 1;
  }
}

NetworkRulesNow _now({NetworkManualOverride? manual, bool location = false}) =>
    NetworkRulesNow(
      enabled: true,
      snapshot: location
          ? const NetworkSnapshot.wifi()
          : const NetworkSnapshot.wifi(ssid: 'HOME'),
      decision: NetworkDecision.stop,
      rule: location ? null : _home,
      ruleNumber: location ? null : 1,
      manualOverride: manual,
      needsLocationPermission: location,
    );

// Location granted and on, as permission_handler reports it.
void _grantLocation() {
  const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => 1);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

void main() {
  late _FakeRepo repo;

  setUp(() => repo = _FakeRepo());

  Future<dynamic> pump(
    WidgetTester tester, {
    NetworkRulesNow? now,
    bool enabled = true,
    Map<Object, Override> overrides = const {},
    List<NetworkRule> rules = const [_home],
  }) async {
    final container = await pumpSettings(
      tester,
      const NetRulesView(),
      profile: testProfile,
      rules: rules,
      overrides: {
        networkRulesNowProvider: networkRulesNowProvider.overrideWithValue(
          now ?? _now(),
        ),
        networkRulesRepoProvider: networkRulesRepoProvider.overrideWith(
          () => repo,
        ),
        ...overrides,
      },
    );
    if (enabled) {
      container.read(networkRulesSettingsProvider.notifier).setEnabled(true);
      await tester.pumpAndSettle();
    }
    return container;
  }

  testWidgets('the «Now» card names the network and the matched rule', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Now: Wi-Fi HOME'), findsOneWidget);
    expect(find.text('Rule 1: turn the VPN off'), findsOneWidget);
    expect(find.textContaining('matched', findRichText: true), findsOneWidget);
  });

  for (final (answer, text) in const [
    (NetworkRulesAnswer.waiting, 'Checking the rules…'),
    (NetworkRulesAnswer.unavailable, 'No answer from the rules service'),
  ]) {
    testWidgets('«Now» claims no decision while ${answer.name}', (
      tester,
    ) async {
      await pump(
        tester,
        now: NetworkRulesNow(
          enabled: true,
          snapshot: const NetworkSnapshot.wifi(ssid: 'HOME'),
          decision: NetworkDecision.leaveAsIs,
          answer: answer,
        ),
      );
      expect(find.text(text), findsOneWidget);
      expect(find.textContaining('Nothing matched'), findsNothing);
    });
  }

  testWidgets('a rule reads as its conditions joined by «or» and the action', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('or'), findsOneWidget);
    expect(find.text('Cellular'), findsOneWidget);
    expect(find.text('VPN off'), findsOneWidget);
  });

  testWidgets('the switch of a rule is stored through the repository', (
    tester,
  ) async {
    await pump(tester);
    // The first switch is the master one; the second belongs to rule 1.
    await tester.tap(find.byType(IskraSwitch).at(1));
    await tester.pumpAndSettle();
    expect(repo.updated.single.id, 1);
    expect(repo.updated.single.enabled, isFalse);
  });

  testWidgets('manual until the network changes offers to resume', (
    tester,
  ) async {
    const channel = MethodChannel('io.github.oviron.flint/network_rules');
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return true;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    await pump(tester, now: _now(manual: NetworkManualOverride.vpnOn));
    expect(find.text('Manual until the network changes'), findsOneWidget);
    expect(find.text('The VPN was turned on by hand'), findsOneWidget);
    await tester.tap(find.text('Resume automation'));
    await tester.pumpAndSettle();
    // The page also asks the engine for the order of the rules.
    expect(calls.where((m) => m != 'preview'), ['resumeAutomation']);
  });

  testWidgets('an unnamed Wi-Fi asks for location access instead', (
    tester,
  ) async {
    await pump(tester, now: _now(location: true));
    expect(
      find.text('Location access is needed to see the Wi-Fi name'),
      findsOneWidget,
    );
    expect(find.text('Allow'), findsOneWidget);
  });

  testWidgets('a screen reader tells the banner from «Now»', (tester) async {
    await pump(tester, now: _now(location: true));
    expect(
      find.bySemanticsLabel('Location access is needed to see the Wi-Fi name'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('^Now: ')), findsOneWidget);
    expect(pressables().keys, contains('Allow'));
  });

  for (final rules in const [
    <NetworkRule>[],
    [_home],
  ]) {
    testWidgets('the hint stands off ${rules.length} rules', (tester) async {
      await pump(tester, rules: rules);
      final hint = find.textContaining('An exact network beats');
      final card = find.byType(IskraCard).last;
      expect(
        tester.getTopLeft(hint).dy - tester.getBottomLeft(card).dy,
        IskraSpace.s2,
      );
    });
  }

  testWidgets('«If nothing matches» is a segment', (tester) async {
    final container = await pump(tester);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(
      container.read(networkRulesSettingsProvider).defaultAction,
      DefaultNetworkAction.turnOn,
    );
  });

  testWidgets('switched off, there is no «Now» card', (tester) async {
    await pump(tester, enabled: false);
    expect(find.text('Now: Wi-Fi HOME'), findsNothing);
    expect(find.text('Rule 1'), findsOneWidget);
  });

  group('rule sheet', () {
    testWidgets('a new rule needs a condition; «this network» adds one', (
      tester,
    ) async {
      final container = await pump(tester);
      container
          .read(currentNetworkSnapshotProvider.notifier)
          .update(const NetworkSnapshot.cellular());
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('New rule'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.added, isEmpty);

      await tester.tap(find.text('This network: Cellular'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.added.single.conditions, [const AnyCellular()]);
      expect(repo.added.single.action.vpn, NetworkVpnMode.turnOn);
      expect(repo.added.single.matchMode, NetworkMatchMode.any);
    });

    testWidgets('editing keeps the rule and stores the new action', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.textContaining('Rule 1 · ', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave as is').last);
      await tester.pumpAndSettle();
      expect(
        find.text('The rule changes nothing: pick a VPN action or a profile.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Turn on').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.updated.single.id, 1);
      expect(repo.updated.single.action.vpn, NetworkVpnMode.turnOn);
      expect(repo.updated.single.conditions, _home.conditions);
    });

    testWidgets('a condition is added from its own page', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Condition'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Any Wi-Fi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.added.single.conditions, [const AnyWifi()]);
    });
  });

  testWidgets('without location access «Resume automation» stays in reach', (
    tester,
  ) async {
    await pump(
      tester,
      now: _now(manual: NetworkManualOverride.vpnOff),
      overrides: {
        locationPermissionProvider: locationPermissionProvider
            .overrideWithBuild((_, _) => LocationPermissionState.denied),
      },
    );
    expect(
      find.text('Location access is needed to see the Wi-Fi name'),
      findsOneWidget,
    );
    expect(find.text('Resume automation'), findsOneWidget);
  });

  group('condition pages', () {
    testWidgets('a Wi-Fi by name is added through its page', (tester) async {
      _grantLocation();
      await pump(tester);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Condition'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inverted'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wi-Fi by name'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'OFFICE');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.added.single.conditions, [const Not(WifiNamed('OFFICE'))]);
    });

    testWidgets('the active profile is added through its page', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Condition'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Active profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mobile.yaml'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.added.single.conditions, [const ProfileIs(1)]);
    });
  });

  testWidgets('a condition can be removed by TalkBack', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await tester.tap(find.textContaining('Rule 1 · ', findRichText: true));
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.bySemanticsLabel('Delete Cellular'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  group('rules of equal specificity', () {
    const prefix = NetworkRule(
      id: 1,
      conditions: [WifiNamed('Office', match: WifiMatch.prefix)],
      action: NetworkAction.turnOff,
      priority: 0,
    );
    const exact = NetworkRule(
      id: 2,
      conditions: [WifiNamed('Office-Guest')],
      action: NetworkAction.turnOn,
      priority: 1,
    );
    const general = NetworkRule(
      id: 3,
      conditions: [AnyWifi()],
      action: NetworkAction.turnOn,
      priority: 2,
    );

    // As the engine ranks them (NetworkRulesPreview.kt).
    const order = [(id: 1, tier: 2), (id: 2, tier: 2), (id: 3, tier: 1)];

    test('trade places; a general rule cannot pass an exact one', () {
      final ordered = rankNetworkRules([general, exact, prefix], order);
      expect(ordered.map((r) => r.rule.id), [1, 2, 3]);
      expect(moveAmongEqual(ordered, 0, 1), [2, 1, 3]);
      expect(moveAmongEqual(ordered, 1, -1), [2, 1, 3]);
      expect(moveAmongEqual(ordered, 1, 1), isNull);
      expect(moveAmongEqual(ordered, 0, -1), isNull);
      expect(equalNeighbourOf(ordered, 0), 1);
      expect(equalNeighbourOf(ordered, 1), 0);
      expect(equalNeighbourOf(ordered, 2), isNull);
    });

    // Until the engine has answered, or for a rule added since, the stored
    // order shows and nothing moves.
    test('rules the engine has not ranked follow, and do not move', () {
      final ordered = rankNetworkRules(
        [general, exact, prefix],
        const [
          (id: 2, tier: 2),
          (id: 9, tier: 2), // removed meanwhile
        ],
      );
      expect(ordered.map((r) => r.rule.id), [2, 3, 1]);
      expect(ordered.map((r) => r.tier), [2, null, null]);
      expect(moveAmongEqual(ordered, 1, 1), isNull);
      expect(equalNeighbourOf(ordered, 0), isNull);
      expect(rankNetworkRules([general, exact], null).map((r) => r.rule.id), [
        3,
        2,
      ]);
    });

    testWidgets('the order of a tie is set on the card and explained', (
      tester,
    ) async {
      await pump(
        tester,
        // Stored in another order: the engine's goes.
        rules: const [general, exact, prefix],
        overrides: {
          networkRulesPreviewProvider: networkRulesPreviewProvider.overrideWith(
            (_) async => const NetworkRulePreview(
              decision: NetworkDecision.leaveAsIs,
              order: order,
            ),
          ),
        },
      );
      expect(
        find.text('As specific as rule 2: this one is above and checked first'),
        findsOneWidget,
      );
      expect(
        find.text('As specific as rule 1: that one is above and checked first'),
        findsOneWidget,
      );
      expect(findTooltip('Check later'), findsOneWidget);
      expect(findTooltip('Check earlier'), findsOneWidget);
      await tester.tap(findTooltip('Check later'));
      await tester.pumpAndSettle();
      expect(repo.reorders.single, [2, 1, 3]);
    });
  });

  testWidgets('a second tap on «Save» does not add the rule twice', (
    tester,
  ) async {
    final container = await pump(tester);
    container
        .read(currentNetworkSnapshotProvider.notifier)
        .update(const NetworkSnapshot.cellular());
    repo.gate = Completer<void>();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This network: Cellular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pump();
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(repo.added, hasLength(1));
  });

  testWidgets('while saving, no page of the sheet can save again', (
    tester,
  ) async {
    final container = await pump(tester);
    container
        .read(currentNetworkSnapshotProvider.notifier)
        .update(const NetworkSnapshot.cellular());
    repo.gate = Completer<void>();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This network: Cellular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    // The profile page does not open while the rule is written.
    await tester.tap(find.text('Profile'));
    // A spinner turns on «Save», so time is pumped, not settled.
    await tester.pump(const Duration(milliseconds: 500));
    // Only the row's value, no picker with the profiles.
    expect(find.text('Do not switch'), findsOneWidget);
    expect(find.text('Mobile.yaml'), findsNothing);
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('New rule'), findsNothing);
    expect(repo.added, hasLength(1));
  });
}
