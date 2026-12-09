import 'dart:async';
import 'dart:io';

import 'package:flint/ingest/init.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flint/ui/screens/init_error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application.dart';
import 'common/common.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    initIngest();
    final version = await system.version;
    final container = await globalState.init(version);
    HttpOverrides.global = FlintHttpOverrides();
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const Application(),
      ),
    );
  } catch (e, s) {
    return runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildIskraTheme(brightness: Brightness.dark),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: InitErrorScreen(error: e, stack: s),
      ),
    );
  }
}
