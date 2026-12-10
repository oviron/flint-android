import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/shell/shell.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/shell/tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// The pages are placeholders naming their label, so the shell runs without
// the app's screens.
final _tabs = [
  for (final tab in shellTabs)
    ShellTab(
      page: tab.page,
      icon: tab.icon,
      title: tab.title,
      keep: tab.keep,
      builder: (_) => Center(child: Text('page:${tab.page.name}')),
    ),
];

Future<ProviderContainer> _pumpShell(WidgetTester tester) async {
  final container = ProviderContainer();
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
        home: AppShell(tabs: _tabs),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  test('the shell keeps exactly Home, Servers and Settings as tabs', () {
    expect(shellTabs.map((tab) => tab.page), [
      PageLabel.dashboard,
      PageLabel.proxies,
      PageLabel.tools,
    ]);
    // Servers is a tab even before any profile exists.
    expect(shellTabs.map((tab) => tab.keep), [false, true, true]);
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
