import 'dart:async';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_harness.dart';

// The disclaimer's «Exit» leaves the app: nothing connects or starts after it,
// and the next launch asks again.
void main() {
  setUpHome();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('declining the disclaimer exits without connecting the core', (
    tester,
  ) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    final h = harness(settings: const AppSettingProps(crashReports: false));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: h.container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          localizationsDelegates: const [AppLocalizations.delegate],
          locale: const Locale('en'),
          theme: buildIskraTheme(brightness: Brightness.dark),
          home: const Scaffold(),
        ),
      ),
    );

    var settled = false;
    unawaited(h.controller.launch().whenComplete(() => settled = true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();

    expect(exits, 1);
    expect(calls, ['core.destroy']);
    expect(h.read(appSettingProvider).disclaimerAccepted, isFalse);
    expect(h.read(initProvider), isFalse);
    expect(settled, isTrue);
  });
}
