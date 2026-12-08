import 'dart:typed_data';

import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/servers/providers_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'servers_fixtures.dart';

final _blanc = ExternalProvider(
  name: 'blanc',
  type: 'Proxy',
  count: 56,
  vehicleType: 'HTTP',
  path: '/data/providers/blanc',
  updateAt: DateTime.now().subtract(const Duration(hours: 1)),
  subscriptionInfo: const SubscriptionInfo(
    upload: 1 << 30,
    download: 3 << 30,
    total: 100 << 30,
  ),
);

final _buzz = ExternalProvider(
  name: 'buzz',
  type: 'Proxy',
  count: 11,
  vehicleType: 'File',
  path: '/data/providers/buzz',
  updateAt: DateTime.now().subtract(const Duration(hours: 1)),
);

final _rules = ExternalProvider(
  name: 'ru-blocked-domains',
  type: 'Rule',
  count: 72946,
  vehicleType: 'HTTP',
  updateAt: DateTime.now().subtract(const Duration(hours: 5)),
);

void main() {
  late FakeServersActions actions;

  setUp(() => actions = FakeServersActions());

  Future<void> pump(WidgetTester tester, List<ExternalProvider> providers) =>
      pumpServers(
        tester,
        const ProvidersPage(),
        actions: actions,
        providers: providers,
        profile: const Profile(
          id: 7,
          label: 'Mobile.yaml',
          autoUpdateDuration: Duration(hours: 1),
        ),
      );

  testWidgets('node and rule providers with size, age and quota', (
    tester,
  ) async {
    await pump(tester, [_blanc, _buzz, _rules]);

    expect(find.text('Providers'), findsOneWidget);
    expect(find.text('Mobile.yaml'), findsOneWidget);
    expect(find.text('NODES'), findsOneWidget);
    expect(find.text('RULES'), findsOneWidget);
    expect(find.text('56 nodes · updated 1 hour ago'), findsOneWidget);
    expect(find.text('72,946 rules · updated 5 hours ago'), findsOneWidget);
    expect(find.text('4GB of 100GB · 96GB left · 4 %'), findsOneWidget);
    expect(find.text('↑ 1GB · ↓ 3GB · Long term effective'), findsOneWidget);
    // A file provider has nothing to download; the core loads a file into a
    // node provider only.
    expect(find.text('Update'), findsNWidgets(2));
    expect(find.text('From file'), findsNWidgets(2));
  });

  testWidgets('update and load from a file report back', (tester) async {
    await pump(tester, [_blanc]);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['update blanc']);
    expect(find.text('blanc updated'), findsOneWidget);

    actions.picked = Uint8List.fromList([1, 2, 3]);
    actions.sideLoadResult = 'bad yaml';
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls.skip(1), ['pick', 'sideLoad blanc 3 profile 7']);
    expect(find.text('blanc: bad yaml'), findsOneWidget);
  });

  testWidgets('a cancelled file pick loads nothing', (tester) async {
    await pump(tester, [_buzz]);
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['pick']);
  });

  testWidgets('update all names every provider that failed', (tester) async {
    actions.updateResults['ru-blocked-domains'] = 'timeout';
    await pump(tester, [_blanc, _rules]);

    await tester.tap(find.text('Update all'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['updateAll blanc,ru-blocked-domains']);
    expect(find.byType(IskraDialog), findsOneWidget);
    expect(find.text('Some providers did not update'), findsOneWidget);
    expect(find.text('ru-blocked-domains: timeout'), findsOneWidget);
  });

  testWidgets('update all says so when every provider updated', (tester) async {
    await pump(tester, [_blanc]);
    await tester.tap(find.text('Update all'));
    await tester.pumpAndSettle();
    expect(find.text('Providers updated'), findsOneWidget);
  });

  testWidgets('a profile without providers says where they come from', (
    tester,
  ) async {
    await pump(tester, const []);
    expect(find.text('This profile has no providers'), findsOneWidget);
    expect(find.text('Update all'), findsNothing);
  });

  testWidgets('a file picker failure is reported, not swallowed', (
    tester,
  ) async {
    actions.pickError = StateError('no storage');
    await pump(tester, [_buzz]);
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(find.text('buzz: Bad state: no storage'), findsOneWidget);
  });

  testWidgets('many refusals scroll inside the dialog', (tester) async {
    final many = [
      for (var i = 0; i < 40; i++) _blanc.copyWith(name: 'provider-$i'),
    ];
    for (final p in many) {
      actions.updateResults[p.name] = 'a long refusal from the server ' * 3;
    }
    await pump(tester, many);
    await tester.tap(find.text('Update all'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Close'), findsOneWidget);
    expect(tester.getRect(find.text('Close')).bottom, lessThan(844));
  });
}
