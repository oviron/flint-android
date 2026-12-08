import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/home.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/views/navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Every page the app knows, each a placeholder naming its label.
List<NavigationItem> _allPages() => [
  for (final label in PageLabel.values)
    NavigationItem(
      icon: const Icon(Icons.circle),
      label: label,
      builder: (_) => Center(child: Text('page:${label.name}')),
      isMore: const {
        PageLabel.requests,
        PageLabel.connections,
        PageLabel.dnsQueries,
        PageLabel.logs,
      }.contains(label),
    ),
];

Future<ProviderContainer> _pumpShell(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [
      navigationItemsStateProvider.overrideWithValue(
        NavigationItemsState(value: _allPages()),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        locale: const Locale('en'),
        theme: buildIskraTheme(brightness: Brightness.dark),
        home: const HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  test('the shell keeps exactly Home, Servers and Settings as tabs', () {
    expect(homeTabs, [PageLabel.dashboard, PageLabel.proxies, PageLabel.tools]);
    final container = ProviderContainer(
      overrides: [
        navigationItemsStateProvider.overrideWithValue(
          NavigationItemsState(value: _allPages()),
        ),
      ],
    );
    addTearDown(container.dispose);
    final tabs = container
        .read(currentNavigationItemsStateProvider)
        .value
        .map((e) => e.label);
    expect(tabs, homeTabs);
  });

  test('Servers is a tab even before any profile exists', () {
    final items = navigation.getItems();
    final proxies = items.singleWhere((e) => e.label == PageLabel.proxies);
    expect(proxies.visible, isTrue);
    expect(items.map((e) => e.label), containsAll(homeTabs));
    expect(items.map((e) => e.label), contains(PageLabel.profiles));
  });

  test('pages off the bar are pushed, tabs and hidden pages are not', () {
    final items = navigation.getItems();
    expect(pushedPageFor(items, PageLabel.profiles)?.label, PageLabel.profiles);
    expect(pushedPageFor(items, PageLabel.requests)?.label, PageLabel.requests);
    for (final tab in homeTabs) {
      expect(pushedPageFor(items, tab), isNull, reason: tab.name);
    }
    expect(pushedPageFor(items, PageLabel.logs), isNull);
    final withLogs = navigation.getItems(inAppLogsEnabled: true);
    expect(pushedPageFor(withLogs, PageLabel.logs)?.label, PageLabel.logs);
  });

  testWidgets('the bottom bar shows three tabs and switches between them', (
    tester,
  ) async {
    final container = await _pumpShell(tester);

    final bar = find.byType(IskraNavBar);
    expect(bar, findsOneWidget);
    expect(
      find.descendant(of: bar, matching: find.byType(NavigationDestination)),
      findsNWidgets(3),
    );
    for (final label in ['Home', 'Servers', 'Settings']) {
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.text('Profiles'), findsNothing);
    expect(find.text('page:dashboard'), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.text('Servers')));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.proxies);
    expect(find.text('page:proxies'), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.text('Settings')));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.tools);
    expect(find.text('page:tools'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(find.descendant(of: bar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    expect(find.text('page:dashboard'), findsOneWidget);
  });
}
