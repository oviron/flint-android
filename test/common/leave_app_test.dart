import 'package:flint/common/leave_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<FocusNode> focusedField(WidgetTester tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(focusNode: node, autofocus: true)),
      ),
    );
    await tester.pump();
    expect(node.hasFocus, isTrue);
    return node;
  }

  testWidgets('the field lets go before another screen opens', (tester) async {
    final node = await focusedField(tester);
    var focusedWhenOpened = true;
    final opened = overFlint(() async {
      focusedWhenOpened = node.hasFocus;
      return 7;
    });
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(await opened, 7);
    expect(focusedWhenOpened, isFalse);
  });

  testWidgets('after a field let go it waits a couple of frames, though '
      'the keyboard has no height yet', (tester) async {
    await focusedField(tester);
    var opened = false;
    final done = overFlint(() async => opened = true);
    // As much as opens at once with nothing focused.
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
    expect(opened, isFalse);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await done;
    expect(opened, isTrue);
  });

  testWidgets('with nothing focused it does not wait', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    var opened = false;
    final done = overFlint(() async => opened = true);
    // One frame, then the turn after it: no 16 ms steps.
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
    expect(opened, isTrue);
    await done;
  });

  testWidgets('a keyboard going down is heard at once, not on the next '
      'look', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    // The frame the keyboard's height asked for, so none is pending.
    await tester.pump();
    var opened = false;
    final done = overFlint(() async => opened = true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opened, isFalse);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump(Duration.zero);
    expect(opened, isTrue);
    await done;
  });

  testWidgets('it waits for the keyboard to go down, but not forever', (
    tester,
  ) async {
    await focusedField(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    var opened = false;
    final done = overFlint(() async => opened = true);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(opened, isFalse);
    tester.view.viewInsets = FakeViewPadding.zero;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await done;
    expect(opened, isTrue);

    // A keyboard height that never clears does not hold the screen back.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    opened = false;
    final late = overFlint(() async => opened = true);
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await late;
    expect(opened, isTrue);
  });
}
