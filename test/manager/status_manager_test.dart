import 'package:flint/manager/status_manager.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/iskra/iskra_host.dart';

void main() {
  Future<StatusManagerState> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: iskraHost(const StatusManager(child: SizedBox.expand())),
      ),
    );
    return tester.state<StatusManagerState>(find.byType(StatusManager));
  }

  testWidgets('above the navigator, as the app has it, text is plain', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildIskraTheme(brightness: Brightness.dark),
          // No Scaffold or Material above it: the app's error text style
          // (a yellow double underline) is what it would inherit.
          builder: (_, child) => StatusManager(child: child!),
          home: const SizedBox.expand(),
        ),
      ),
    );
    tester
        .state<StatusManagerState>(find.byType(StatusManager))
        .message('Profile updated');
    await tester.pumpAndSettle();
    final style = tester
        .widget<RichText>(
          find.descendant(
            of: find.text('Profile updated'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;
    expect(style.decoration ?? TextDecoration.none, TextDecoration.none);
    expect(style.decorationStyle, isNot(TextDecorationStyle.double));
  });

  testWidgets('a message shows in turn, and goes by itself', (tester) async {
    final status = await pump(tester);
    status
      ..message('first')
      ..message('second');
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

  testWidgets('its action runs and takes the message away', (tester) async {
    final status = await pump(tester);
    var undone = 0;
    status.message(
      'Rule deleted',
      actionState: MessageActionState(
        actionText: 'Undo',
        action: () => undone++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(IskraButton, 'Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Rule deleted'), findsNothing);
  });

  testWidgets('a swipe dismisses it', (tester) async {
    final status = await pump(tester);
    status.message('swipe me');
    await tester.pumpAndSettle();
    await tester.drag(find.text('swipe me'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('swipe me'), findsNothing);
  });
}
