import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/providers/provider_quota.dart';
import 'package:flint/ui/screens/servers/providers_page.dart';
import 'package:flint/ui/screens/servers/servers_logic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<void> pump(
    WidgetTester tester,
    List<ExternalProvider> providers, {
    Map<String, RuleSetSpec> ruleSets = const {},
  }) => pumpServers(
    tester,
    const ProvidersPage(),
    actions: actions,
    providers: providers,
    ruleSets: ruleSets,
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
    expect(find.text('72,946 entries · updated 5 hours ago'), findsOneWidget);
    expect(find.text('4 GB of 100 GB · 96 GB left · 4 %'), findsOneWidget);
    expect(find.text('↑ 1 GB · ↓ 3 GB · Long term effective'), findsOneWidget);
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

    actions.importResult = 'bad yaml';
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls.skip(1), ['import Proxy blanc profile 7']);
    expect(find.text('blanc: bad yaml'), findsOneWidget);
  });

  testWidgets('a cancelled file pick says nothing', (tester) async {
    actions.importResult = null;
    await pump(tester, [_buzz]);
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['import Proxy buzz profile 7']);
    expect(find.textContaining('loaded from file'), findsNothing);
  });

  testWidgets('a rule list with a file loads from a file too', (tester) async {
    await pump(
      tester,
      [_rules.copyWith(path: '/data/rules/ru')],
      ruleSets: const {
        'ru-blocked-domains': (behavior: 'domain', format: 'text', fallback: 0),
      },
    );
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['import Rule ru-blocked-domains profile 7']);
    expect(find.text('ru-blocked-domains loaded from file'), findsOneWidget);
  });

  testWidgets('a binary mrs list loads from a file too', (tester) async {
    await pump(
      tester,
      [_rules.copyWith(path: '/data/rules/ru', vehicleType: 'File')],
      ruleSets: const {
        'ru-blocked-domains': (behavior: 'domain', format: 'mrs', fallback: 0),
      },
    );
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['import Rule ru-blocked-domains profile 7']);
  });

  testWidgets('an mrs list whose load cannot be confirmed offers none', (
    tester,
  ) async {
    await pump(
      tester,
      [_rules.copyWith(path: '/data/rules/ru')],
      ruleSets: const {
        'ru-blocked-domains': (behavior: 'domain', format: 'mrs', fallback: 0),
      },
    );
    expect(find.text('From file'), findsNothing);
  });

  testWidgets('a rule list does not take the quota of a node provider', (
    tester,
  ) async {
    final shared = _rules.copyWith(name: 'shared');
    await pump(tester, [shared]);
    ProviderScope.containerOf(tester.element(find.byType(ProvidersPage)))
        .read(providerQuotaProvider.notifier)
        .set(7, 'shared', const SubscriptionInfo(total: 100 << 30));
    await tester.pumpAndSettle();
    expect(find.textContaining('of 100 GB'), findsNothing);
  });

  testWidgets('a node and a rule provider of one name are two cards', (
    tester,
  ) async {
    final proxy = _blanc.copyWith(name: 'shared');
    final rules = _rules.copyWith(name: 'shared', path: '/data/rules/shared');
    await pump(tester, [proxy, rules]);
    expect(find.text('shared'), findsNWidgets(2));
    await tester.tap(find.text('Update all'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['updateAll shared,shared']);
    expect(proxy.updatingKey, isNot(rules.updatingKey));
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

  testWidgets('update all with nothing to fetch says so', (tester) async {
    final inline = _rules.copyWith(name: 'ads', vehicleType: 'Inline');
    final file = _rules.copyWith(name: 'local', vehicleType: 'File');
    await pump(tester, [inline, file]);
    await tester.tap(find.text('Update all'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Nothing to update: these providers are built in or local files',
      ),
      findsOneWidget,
    );
    expect(find.text('Providers updated'), findsNothing);
    expect(actions.calls.where((c) => c.startsWith('updateAll')), isEmpty);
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
    actions.importError = StateError('no storage');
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

  testWidgets('a card imports for the profile its list came from', (
    tester,
  ) async {
    // A network rule selected Home.yaml; the providers on screen were read
    // while Mobile.yaml ran, so their cards and imports are Mobile.yaml's.
    await pumpServers(
      tester,
      const ProvidersPage(),
      actions: actions,
      providers: [_blanc],
      profile: const Profile(
        id: 8,
        label: 'Home.yaml',
        autoUpdateDuration: Duration(hours: 1),
      ),
      applied: const Profile(
        id: 7,
        label: 'Mobile.yaml',
        autoUpdateDuration: Duration(hours: 1),
      ),
    );
    expect(find.text('Mobile.yaml'), findsOneWidget);
    expect(find.text('Home.yaml'), findsNothing);
    await tester.tap(find.text('From file'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['import Proxy blanc profile 7']);
  });

  testWidgets('an inline list says there is nothing to update', (tester) async {
    final inline = _rules.copyWith(name: 'ads', vehicleType: 'Inline');
    await pump(tester, [_blanc, inline]);
    expect(find.text('built in, nothing to update'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('local file, nothing to update'), findsNothing);
  });
}
