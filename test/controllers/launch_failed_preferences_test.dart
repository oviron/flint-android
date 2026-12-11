import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'controller_harness.dart';

// Settings that cannot be read leave the app after the question about them,
// whatever the answer: nothing connects or starts on them. The preferences
// are left without a store here, which is what fails to open them.
void main() {
  setUpHome();
  // Settled before the widget tests, whose fake time would not let it.
  setUpAll(() => preferences.isInit);

  for (final answer in ['Confirm', 'Cancel']) {
    testWidgets('unreadable settings exit after «$answer»', (tester) async {
      var exits = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exits++;
          return null;
        },
      );
      final h = harness();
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
      // The settings are read in real time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
      // The answer may delete the settings' file: real time for it.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(exits, 1);
      expect(calls, ['core.destroy']);
      expect(h.read(initProvider), isFalse);
      expect(settled, isTrue);
    });
  }
}
