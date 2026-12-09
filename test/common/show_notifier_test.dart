import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A page with a control at the top and a dock at the bottom, as the
  // app's settings pages have them.
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: globalState.navigatorKey,
        localizationsDelegates: const [AppLocalizations.delegate],
        locale: const Locale('en'),
        theme: buildIskraTheme(brightness: Brightness.dark),
        home: IskraScaffold(
          appBar: const IskraAppBar(title: 'Apps'),
          body: ListView(
            children: [
              IskraSegmented<int>(
                segments: const [
                  IskraSegment(value: 0, label: 'All'),
                  IskraSegment(value: 1, label: 'Selected'),
                ],
                value: 0,
                onChanged: (_) {},
              ),
            ],
          ),
          bottom: IskraDock(
            children: [IskraButton.primary(label: 'Update', onPressed: () {})],
          ),
        ),
      ),
    );
  }

  testWidgets('a notice covers neither the controls at the top nor the dock', (
    tester,
  ) async {
    await pumpPage(tester);
    globalState.showNotifier('Profile updated');
    await tester.pumpAndSettle();
    final toast = tester.getRect(find.byType(SnackBar));
    expect(
      toast.overlaps(tester.getRect(find.byType(IskraSegmented<int>))),
      isFalse,
    );
    expect(toast.overlaps(tester.getRect(find.byType(IskraAppBar))), isFalse);
    expect(toast.overlaps(tester.getRect(find.byType(IskraDock))), isFalse);
  });

  testWidgets('notices show in turn, and go by themselves', (tester) async {
    await pumpPage(tester);
    globalState
      ..showNotifier('first')
      ..showNotifier('second');
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
    expect(find.text('second'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
  });

  testWidgets('its action runs and takes the notice away', (tester) async {
    await pumpPage(tester);
    var undone = 0;
    globalState.showNotifier(
      'Rule deleted',
      actionState: MessageActionState(
        actionText: 'Undo',
        action: () => undone++,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Rule deleted'), findsNothing);
  });
}
