import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

/// What a screen reader can press, by label. Fails when one thing to press
/// covers more than a control does: it has merged with what is around it.
Map<String, Size> pressables([double tallest = 240]) {
  final found = <String, Size>{};
  for (final node in find.semantics.byAction(SemanticsAction.tap).evaluate()) {
    final label = node.getSemanticsData().label;
    expect(node.rect.height, lessThanOrEqualTo(tallest), reason: label);
    found[label] = node.rect.size;
  }
  return found;
}
