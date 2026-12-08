import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
