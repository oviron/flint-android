import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';

/// Hosts [child] in a dark Iskra app with English strings.
Widget iskraHost(Widget child, {Brightness brightness = Brightness.dark}) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.delegate.supportedLocales,
    locale: const Locale('en'),
    theme: buildIskraTheme(brightness: brightness),
    home: Scaffold(body: Center(child: child)),
  );
}

/// What a screen reader can press, by label. Fails when one thing to press,
/// or the tooltip of one, covers more than a control does: it has merged with
/// what is around it.
Map<String, Size> pressables([double tallest = 240]) {
  final found = <String, Size>{};
  final nodes = find.semantics.byPredicate((_) => true).evaluate();
  for (final node in nodes) {
    final data = node.getSemanticsData();
    if (data.tooltip.isNotEmpty) {
      expect(
        node.rect.height,
        lessThanOrEqualTo(tallest),
        reason: data.tooltip,
      );
    }
    if (!data.hasAction(SemanticsAction.tap)) continue;
    expect(node.rect.height, lessThanOrEqualTo(tallest), reason: data.label);
    found[data.label] = node.rect.size;
  }
  return found;
}

/// The labels of every node a screen reader stops at that has [text].
List<String> labelsWith(String text) => [
  for (final node
      in find.semantics.byPredicate((n) => n.label.contains(text)).evaluate())
    node.label,
];

/// [child] as a tab of the app, where what is read for a page is read from
/// the top of the screen to the bottom bar.
Widget asTab(Widget child) => PageView(children: [child]);
