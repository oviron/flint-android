import 'package:flint/common/app_localizations.dart';
import 'package:flint/controller.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/iskra/iskra_host.dart';

void main() {
  Future<Future<bool?>> ask(
    WidgetTester tester, {
    bool cancelable = true,
  }) async {
    late Future<bool?> answer;
    await tester.pumpWidget(
      iskraHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => answer = globalState.showMessage(
              context: context,
              title: 'External link',
              message: const TextSpan(text: 'https://example.test'),
              confirmText: 'Go',
              cancelable: cancelable,
            ),
            child: const Text('ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    return answer;
  }

  testWidgets('a message asks in an Iskra dialog and says the answer', (
    tester,
  ) async {
    var answer = await ask(tester);
    expect(find.byType(IskraDialog), findsOneWidget);
    expect(find.text('External link'), findsOneWidget);
    expect(find.text('https://example.test'), findsOneWidget);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(await answer, isTrue);

    answer = await ask(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);
  });

  testWidgets('one that is not to be cancelled has one button', (tester) async {
    await ask(tester, cancelable: false);
    expect(find.byType(IskraButton), findsOneWidget);
  });
  testWidgets('a failed task reports its error with one button to close it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: globalState.navigatorKey,
        localizationsDelegates: const [AppLocalizations.delegate],
        locale: const Locale('en'),
        home: const Scaffold(),
      ),
    );
    await tester.pumpAndSettle();
    await appController.safeRun<bool>(
      () => throw appLocalizations.invalidBackupFile,
      title: 'Restore',
      silence: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Invalid backup file'), findsOneWidget);
    expect(find.byType(IskraButton), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(IskraDialog), findsNothing);
  });
}
