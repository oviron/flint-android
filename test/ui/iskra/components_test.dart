import 'package:flint/dev/iskra_gallery.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'iskra_host.dart';
import '../finders.dart';

void main() {
  for (final scale in const [1.0, 2.0]) {
    testWidgets('the profile row keeps its detail whole, text x$scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(1200, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const name = 'Mobile.yaml';
      const detail = 'обновлён 17 минут';
      Future<(Rect, Rect)> pump(double width) async {
        await tester.pumpWidget(
          iskraHost(
            // Home asks for the height first.
            IntrinsicHeight(
              child: SizedBox(
                width: width,
                child: const ProfileRow(name: name, detail: detail),
              ),
            ),
          ),
        );
        final line = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(detail),
            matching: find.byType(RichText),
          ),
        );
        if (scale == 1) expect(line.didExceedMaxLines, isFalse);
        return (
          tester.getRect(find.text(name)),
          tester.getRect(find.text(detail)),
        );
      }

      final row = find.byType(ProfileRow);
      // Side by side, with a dot between.
      var (first, second) = await pump(1100);
      expect(second.left, greaterThan(first.right));
      expect(row, paintsExactlyCountTimes(#drawParagraph, 3));
      // One under the other, with no dot left hanging.
      (first, second) = await pump(340);
      expect(second.top, first.bottom);
      expect(second.left, first.left);
      expect(row, paintsExactlyCountTimes(#drawParagraph, 2));
    });
  }

  group('IskraSegmented', () {
    testWidgets('reports the tapped option and ignores the current one', (
      tester,
    ) async {
      final picked = <String>[];
      await tester.pumpWidget(
        iskraHost(
          IskraSegmented<String>(
            value: 'rule',
            onChanged: picked.add,
            hint: 'Traffic follows the profile rules.',
            segments: const [
              IskraSegment(value: 'rule', label: 'Rules'),
              IskraSegment(value: 'global', label: 'Global'),
              IskraSegment(value: 'direct', label: 'Direct'),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Global'));
      await tester.tap(find.text('Rules'));
      await tester.tap(find.text('Direct'));
      await tester.pump();

      expect(picked, ['global', 'direct']);
      expect(find.text('Traffic follows the profile rules.'), findsOneWidget);
    });

    testWidgets('marks the selected option for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        iskraHost(
          IskraSegmented<int>(
            value: 2,
            onChanged: (_) {},
            segments: const [
              IskraSegment(value: 1, label: 'One'),
              IskraSegment(value: 2, label: 'Two'),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Two')),
        isSemantics(
          label: 'Two',
          isSelected: true,
          isButton: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('each segment takes a touch 48 px tall', (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(
        iskraHost(
          IskraSegmented<int>(
            value: 1,
            onChanged: picked.add,
            segments: const [
              IskraSegment(value: 1, label: 'One'),
              IskraSegment(value: 2, label: 'Two'),
            ],
          ),
        ),
      );
      final pill = tester.getRect(
        find.ancestor(
          of: find.text('Two'),
          matching: find.byType(GestureDetector),
        ),
      );
      expect(pill.height, greaterThanOrEqualTo(48));
      await tester.tapAt(Offset(pill.center.dx, pill.top + 1));
      expect(picked, [2]);
    });
  });

  group('IskraTextField', () {
    testWidgets('a type chip leaves the field the rest of the row', (
      tester,
    ) async {
      await tester.pumpWidget(
        iskraHost(
          IskraTextField(
            label: 'Value',
            controller: TextEditingController(),
            typeChip: 'A type with a very long name indeed, longer than any',
            onTypeChipTap: () {},
          ),
        ),
      );
      final row = tester.getRect(find.byType(IskraTextField));
      final field = tester.getRect(find.byType(TextField));
      expect(field.width, greaterThan(row.width / 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('IskraSearchField', () {
    testWidgets('hint and typed text sit vertically centered in the bar', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        iskraHost(
          IskraSearchField(hint: 'Search apps', controller: controller),
        ),
      );
      final box = tester.getRect(find.byType(IskraSearchField));
      final hint = tester.getRect(find.text('Search apps'));
      expect(hint.center.dy, moreOrLessEquals(box.center.dy, epsilon: 2));

      await tester.enterText(find.byType(TextField), 'ban');
      await tester.pump();
      final editable = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final caretLocal = editable.getLocalRectForCaret(
        const TextPosition(offset: 3),
      );
      final caretTopLeft = editable.localToGlobal(caretLocal.topLeft);
      final caretCenterY = caretTopLeft.dy + caretLocal.height / 2;
      expect(caretCenterY, moreOrLessEquals(box.center.dy, epsilon: 2));
    });

    testWidgets('meets tap target guidelines empty and with clear button', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        iskraHost(
          IskraSearchField(hint: 'Search apps', controller: controller),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.enterText(find.byType(TextField), 'ban');
      await tester.pump();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('expands cleanly at text scale 2.5', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        iskraHost(
          const SizedBox(
            width: 320,
            child: IskraSearchField(hint: 'Search apps'),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(IskraSearchField)).height,
        greaterThan(48),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('IskraChip', () {
    testWidgets('the chip and its × take a touch 48 px tall', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        iskraHost(
          Center(
            child: IskraChip.removable(
              label: 'Wi-Fi Home',
              onTap: () => events.add('tap'),
              onRemove: () => events.add('remove'),
            ),
          ),
        ),
      );
      final chip = tester.getRect(find.byType(IskraChip));
      expect(chip.height, 48);
      // The transparent band above the 40 px pill still answers.
      await tester.tapAt(Offset(chip.left + 20, chip.top + 1));
      await tester.tapAt(Offset(chip.right - 10, chip.top + 1));
      await tester.tapAt(Offset(chip.right - 10, chip.bottom - 1));
      expect(events, ['tap', 'remove', 'remove']);
    });

    testWidgets('a choice that cannot be made is dimmed, a made one is not', (
      tester,
    ) async {
      double opacityOf(String label) {
        final faded = find.ancestor(
          of: find.text(label),
          matching: find.byType(Opacity),
        );
        return faded.evaluate().isEmpty
            ? 1
            : tester.widget<Opacity>(faded.first).opacity;
      }

      await tester.pumpWidget(
        iskraHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IskraChip.choice(label: 'Open', selected: false, onTap: () {}),
              const IskraChip.choice(
                label: 'Closed',
                selected: false,
                onTap: null,
              ),
              const IskraChip.choice(
                label: 'Made',
                selected: true,
                onTap: null,
              ),
            ],
          ),
        ),
      );
      expect(opacityOf('Open'), 1);
      expect(opacityOf('Closed'), lessThan(1));
      expect(opacityOf('Made'), 1);
    });
  });

  group('PowerButton', () {
    Future<void> pump(WidgetTester tester, PowerState state, VoidCallback f) =>
        tester.pumpWidget(iskraHost(PowerButton(state: state, onPressed: f)));

    Finder ring() => find.descendant(
      of: find.byType(PowerButton),
      matching: find.byType(RotationTransition),
    );

    Color fill(WidgetTester tester) {
      final box = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(PowerButton),
          matching: find.byType(AnimatedContainer),
        ),
      );
      return (box.decoration! as BoxDecoration).color!;
    }

    testWidgets('off is a surface button named Connect', (tester) async {
      var taps = 0;
      await pump(tester, PowerState.off, () => taps++);
      final t = IskraTokens.dark();
      expect(fill(tester), t.surface);
      expect(ring(), findsNothing);
      expect(find.bySemanticsLabel('Connect'), findsOneWidget);
      await tester.tap(find.byType(PowerButton));
      expect(taps, 1);
    });

    testWidgets('connecting spins a ring', (tester) async {
      await pump(tester, PowerState.connecting, () {});
      expect(ring(), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.bySemanticsLabel('Disconnect'), findsOneWidget);
    });

    testWidgets('on fills with the accent and stops the ring', (tester) async {
      await pump(tester, PowerState.connecting, () {});
      await pump(tester, PowerState.on, () {});
      await tester.pumpAndSettle();
      expect(fill(tester), IskraTokens.dark().accent);
      expect(ring(), findsNothing);
      expect(find.bySemanticsLabel('Disconnect'), findsOneWidget);
    });

    testWidgets('no ring when animations are cut', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: iskraHost(
            PowerButton(state: PowerState.connecting, onPressed: () {}),
          ),
        ),
      );
      // The ring still shows the state, but nothing keeps the frame busy.
      expect(ring(), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('MemberRow latency', () {
    Future<void> pump(WidgetTester tester, IskraLatency latency) => tester
        .pumpWidget(iskraHost(MemberRow(name: 'node-1', latency: latency)));

    testWidgets('untested shows a dash', (tester) async {
      await pump(tester, const IskraLatency.untested());
      expect(find.text('—'), findsOneWidget);
      expect(find.bySemanticsLabel('Latency not measured'), findsOneWidget);
    });

    testWidgets('measuring shows the word and a spinner', (tester) async {
      await pump(tester, const IskraLatency.measuring());
      expect(find.text('measuring'), findsOneWidget);
      expect(find.byType(IskraSpinner), findsOneWidget);
    });

    testWidgets('timeout shows the word in the danger colour', (tester) async {
      await pump(tester, const IskraLatency.timeout());
      final text = tester.widget<Text>(find.text('timeout'));
      expect(text.style!.color, IskraTokens.dark().danger);
      expect(text.style!.fontFamily, IskraFonts.body);
    });

    testWidgets('a value shows the number, the unit and its tier colour', (
      tester,
    ) async {
      for (final (ms, color) in [
        (142, IskraTokens.dark().ok),
        (450, IskraTokens.dark().warn),
        (1300, IskraTokens.dark().danger),
      ]) {
        await pump(tester, IskraLatency.ms(ms));
        final rich = tester.widget<RichText>(
          find.descendant(
            of: find.byType(LatencyText),
            matching: find.byType(RichText),
          ),
        );
        expect(rich.text.toPlainText(), '$ms￼ms');
        expect(rich.text.style!.color, color, reason: '$ms ms');
        expect(rich.text.style!.fontFamily, IskraFonts.body);
        expect(rich.text.style!.fontSize, 14);
        expect(find.bySemanticsLabel('$ms ms'), findsOneWidget);
      }
    });

    testWidgets('tapping the latency tests only that member', (tester) async {
      var tests = 0;
      var taps = 0;
      await tester.pumpWidget(
        iskraHost(
          MemberRow(
            name: 'node-1',
            onTap: () => taps++,
            onLatencyTap: () => tests++,
          ),
        ),
      );
      await tester.tap(find.text('—'));
      expect((tests, taps), (1, 0));
    });

    test('fromDelay maps the app delay sentinels', () {
      expect(IskraLatency.fromDelay(null), const IskraLatency.untested());
      expect(IskraLatency.fromDelay(0), const IskraLatency.measuring());
      expect(IskraLatency.fromDelay(-1), const IskraLatency.timeout());
      expect(IskraLatency.fromDelay(87), const IskraLatency.ms(87));
    });
  });

  group('showUndoSnackBar', () {
    Future<BuildContext> pumpHost(WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        iskraHost(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );
      return captured;
    }

    testWidgets('Undo stays long enough to reach it', (tester) async {
      final context = await pumpHost(tester);
      showUndoSnackBar(context, message: 'Rule deleted', onUndo: () {});
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('with a screen reader it stays until dismissed', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final context = await pumpHost(tester);
      showUndoSnackBar(context, message: 'Rule deleted', onUndo: () {});
      await tester.pump();
      await tester.pump(const Duration(minutes: 5));
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('Undo runs the callback once and hides the toast', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      var undone = 0;
      showUndoSnackBar(
        context,
        message: 'Rule deleted',
        onUndo: () => undone++,
      );
      await tester.pumpAndSettle();
      expect(find.text('Rule deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Rule deleted'), findsNothing);
    });

    testWidgets('letting it time out does not undo', (tester) async {
      final context = await pumpHost(tester);
      var undone = 0;
      showUndoSnackBar(
        context,
        message: 'Rule deleted',
        onUndo: () => undone++,
        duration: const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Rule deleted'), findsNothing);
      expect(undone, 0);
    });
  });

  group('IskraSheet', () {
    testWidgets('back goes to the previous page before closing', (
      tester,
    ) async {
      late BuildContext captured;
      await tester.pumpWidget(
        iskraHost(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final closed = showIskraSheet<void>(
        context: captured,
        title: 'New rule',
        builder: (ctx) => TextButton(
          onPressed: () => IskraSheet.of(ctx).push(
            IskraSheetPage(
              title: 'More',
              crumb: 'New rule',
              builder: (_) => const Text('Port'),
            ),
          ),
          child: const Text('Open more'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open more'));
      await tester.pumpAndSettle();
      expect(find.text('Port'), findsOneWidget);

      await tester.tap(findTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Open more'), findsOneWidget);

      await tester.tap(findTooltip('Close'));
      await tester.pumpAndSettle();
      await closed;
      expect(find.text('New rule'), findsNothing);
    });
  });

  group('IskraRow', () {
    testWidgets('a switch row toggles when the row is tapped', (tester) async {
      bool? value;
      await tester.pumpWidget(
        iskraHost(
          IskraRow(
            title: 'Connect on open',
            trailing: IskraTrailing.switcher(
              value: false,
              onChanged: (v) => value = v,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Connect on open'));
      expect(value, isTrue);
    });
  });

  testWidgets('showIskraDialog returns true only on confirm', (tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      iskraHost(
        Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    final first = showIskraDialog(
      context: captured,
      title: 'Restart the core?',
      confirmLabel: 'Restart',
      danger: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await first, isFalse);

    final second = showIskraDialog(
      context: captured,
      title: 'Restart the core?',
      confirmLabel: 'Restart',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    expect(await second, isTrue);
  });

  for (final width in [390.0, 800.0]) {
    testWidgets('a dialog\'s actions sit at its end (width $width)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        iskraHost(
          IskraDialog(
            title: 'Update',
            // Wider than the actions: the row is as wide as the dialog.
            text: List.filled(20, 'What changed in this version.').join(' '),
            actions: [IskraButton.primary(label: 'OK', onPressed: () {})],
          ),
        ),
      );
      final frame = tester.getRect(
        find
            .descendant(
              of: find.byType(IskraDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final ok = tester.getRect(find.text('OK'));
      expect(ok.left, greaterThan(frame.center.dx));
      expect(frame.right - ok.right, lessThan(48));
      // No wider than Material's widest dialog on a wide screen.
      expect(frame.width, lessThanOrEqualTo(560));
    });
  }

  testWidgets('the gallery builds every component', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(iskraHost(const IskraGalleryPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Проверка'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a segment can be activated by a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    var value = 0;
    await tester.pumpWidget(
      iskraHost(
        StatefulBuilder(
          builder: (_, setState) => IskraSegmented<int>(
            segments: const [
              IskraSegment(value: 0, label: 'One'),
              IskraSegment(value: 1, label: 'Two'),
            ],
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    final two = find.bySemanticsLabel('Two');
    expect(tester.getSize(two).height, greaterThanOrEqualTo(48));
    tester.semantics.tap(find.semantics.byLabel('Two'));
    await tester.pumpAndSettle();
    expect(value, 1);
    semantics.dispose();
  });

  group('large text on a narrow screen keeps words whole', () {
    Future<void> pumpAt(
      WidgetTester tester,
      Widget child, {
      required double width,
      required double scale,
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(iskraHost(SizedBox(width: width, child: child)));
    }

    const row = IskraRow(
      icon: IskraIcons.clock,
      title: 'Обновлять сама',
      trailing: IskraTrailing.value('Раз в сутки'),
    );

    testWidgets('a row puts its value under a title it would break', (
      tester,
    ) async {
      await pumpAt(tester, row, width: 360, scale: 1.3);
      final title = tester.getRect(find.text('Обновлять сама'));
      final value = tester.getRect(find.text('Раз в сутки'));
      expect(value.top, greaterThanOrEqualTo(title.bottom - 1));
    });

    testWidgets('a row keeps its value beside the title when it fits', (
      tester,
    ) async {
      await pumpAt(tester, row, width: 700, scale: 1);
      final title = tester.getRect(find.text('Обновлять сама'));
      final value = tester.getRect(find.text('Раз в сутки'));
      expect(value.center.dy, moreOrLessEquals(title.center.dy, epsilon: 2));
      expect(value.left, greaterThan(title.right));
    });

    const pillRow = IskraRow(
      title: 'example.com',
      subtitle: 'Домен и поддомены',
      trailing: IskraTrailing.widget(RoutePill(kind: RouteKind.direct)),
    );

    testWidgets('a row puts its pill under a subtitle it would break', (
      tester,
    ) async {
      await pumpAt(tester, pillRow, width: 300, scale: 1.3);
      final subtitle = tester.getRect(find.text('Домен и поддомены'));
      final pill = tester.getRect(find.byType(RoutePill));
      expect(pill.top, greaterThanOrEqualTo(subtitle.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row keeps its pill beside the text when it fits', (
      tester,
    ) async {
      await pumpAt(tester, pillRow, width: 700, scale: 1);
      final title = tester.getRect(find.text('example.com'));
      final pill = tester.getRect(find.byType(RoutePill));
      expect(pill.left, greaterThan(title.right));
      expect(
        pill.top,
        lessThan(tester.getRect(find.text('Домен и поддомены')).bottom),
      );
    });

    testWidgets('a one-line title is cut and keeps its pill beside', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const IskraRow(
          title: 'a-very-long-subscription-name.example.com',
          wrapTitle: false,
          trailing: IskraTrailing.widget(RoutePill(kind: RouteKind.direct)),
        ),
        width: 300,
        scale: 1.3,
      );
      final title = tester.getRect(
        find.text('a-very-long-subscription-name.example.com'),
      );
      final pill = tester.getRect(find.byType(RoutePill));
      expect(pill.left, greaterThan(title.left));
      expect(pill.top, lessThan(title.bottom));
      expect(tester.takeException(), isNull);
    });

    Widget card() => CheckListCard(
      title: 'Проверка',
      subtitle: 'только что',
      action: IskraButton.secondary(
        label: 'Проверить',
        icon: IskraIcons.refresh,
        onPressed: () {},
      ),
      items: const [],
    );

    testWidgets('a check card puts its action under a title it would break', (
      tester,
    ) async {
      await pumpAt(tester, card(), width: 360, scale: 1.3);
      final title = tester.getRect(find.text('Проверка'));
      final action = tester.getRect(find.text('Проверить'));
      expect(action.top, greaterThan(title.bottom));
    });

    testWidgets('a check card keeps its action beside the title when it fits', (
      tester,
    ) async {
      await pumpAt(tester, card(), width: 700, scale: 1);
      final title = tester.getRect(find.text('Проверка'));
      final action = tester.getRect(find.text('Проверить'));
      expect(action.left, greaterThan(title.right));
      expect(action.top, lessThan(title.bottom));
    });
  });
}
