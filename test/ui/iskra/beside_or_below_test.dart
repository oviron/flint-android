import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'iskra_host.dart';

// Fixed boxes stand in for text: a Wrap of two 30 px words has a longest word
// of 30 and is 60 wide on one line.
Widget _word(String key) => SizedBox(key: ValueKey(key), width: 30, height: 10);

Widget _words() => Wrap(children: [_word('a'), _word('b')]);

const _end = SizedBox(key: ValueKey('end'), width: 40, height: 20);
const _dot = SizedBox(
  key: ValueKey('dot'),
  width: 10,
  height: 10,
  child: ColoredBox(color: Color(0xFF000000)),
);

void main() {
  Future<void> pump(WidgetTester tester, double width, Widget child) =>
      tester.pumpWidget(
        iskraHost(
          SizedBox(
            width: width,
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  Rect rect(WidgetTester tester, String key) => tester
      .getRect(find.byKey(ValueKey(key)))
      .shift(-tester.getTopLeft(find.byType(IskraBesideOrBelow)));

  group('IskraBesideOrBelow', () {
    testWidgets('keeps the end at the far edge, centred, while it fits', (
      tester,
    ) async {
      await pump(
        tester,
        200,
        IskraBesideOrBelow(gap: 10, below: 6, main: _words(), end: _end),
      );
      expect(tester.getSize(find.byType(IskraBesideOrBelow)).width, 200);
      expect(rect(tester, 'a').top, 5);
      expect(rect(tester, 'end'), const Rect.fromLTWH(160, 0, 40, 20));
    });

    testWidgets('lets the main part wrap while its longest word fits', (
      tester,
    ) async {
      // 80 - 40 - 10 leaves 30: «b» goes to a second line beside the end.
      await pump(
        tester,
        80,
        IskraBesideOrBelow(gap: 10, below: 6, main: _words(), end: _end),
      );
      expect(rect(tester, 'b').top, 10);
      expect(rect(tester, 'end').left, 40);
    });

    testWidgets('puts the end under a word it would break', (tester) async {
      await pump(
        tester,
        79,
        IskraBesideOrBelow(gap: 10, below: 6, main: _words(), end: _end),
      );
      expect(
        tester.getSize(find.byType(IskraBesideOrBelow)),
        const Size(79, 36),
      );
      expect(rect(tester, 'end'), const Rect.fromLTWH(0, 16, 40, 20));
    });

    testWidgets('a whole main part packs the end after its separator', (
      tester,
    ) async {
      await pump(
        tester,
        200,
        IskraBesideOrBelow(
          wholeMain: true,
          endAtEdge: false,
          main: _words(),
          separator: _dot,
          end: _end,
        ),
      );
      expect(tester.getSize(find.byType(IskraBesideOrBelow)).width, 110);
      expect(rect(tester, 'dot'), const Rect.fromLTWH(60, 5, 10, 10));
      expect(rect(tester, 'end').left, 70);
    });

    testWidgets('a whole main part that does not fit drops the separator', (
      tester,
    ) async {
      // 109 leaves 59 for a main part 60 wide on one line.
      await pump(
        tester,
        109,
        IskraBesideOrBelow(
          wholeMain: true,
          endAtEdge: false,
          main: _words(),
          separator: _dot,
          end: _end,
        ),
      );
      expect(rect(tester, 'a').top, 0);
      expect(rect(tester, 'b').top, 0);
      expect(rect(tester, 'end'), const Rect.fromLTWH(0, 10, 40, 20));
      expect(
        tester.getSize(find.byType(IskraBesideOrBelow)),
        const Size(60, 30),
      );
      // The separator is laid out but not drawn or hit; there it would cover
      // the point right after the main part.
      final hits = tester.hitTestOnBinding(
        tester.getTopLeft(find.byType(IskraBesideOrBelow)) + const Offset(5, 5),
      );
      expect(
        hits.path.any(
          (entry) =>
              entry.target ==
              tester.renderObject(find.byKey(const ValueKey('dot'))),
        ),
        isFalse,
      );
    });

    testWidgets('asks for the height of the arrangement it would choose', (
      tester,
    ) async {
      await pump(
        tester,
        79,
        IntrinsicHeight(
          child: IskraBesideOrBelow(
            gap: 10,
            below: 6,
            main: _words(),
            end: _end,
          ),
        ),
      );
      expect(tester.getSize(find.byType(IskraBesideOrBelow)).height, 36);
    });

    testWidgets('with no width to fill, the end sits after the main part', (
      tester,
    ) async {
      // A Row gives an unbounded width to a child that is not Flexible.
      await tester.pumpWidget(
        iskraHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [IskraBesideOrBelow(gap: 10, main: _words(), end: _end)],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(IskraBesideOrBelow)).width, 110);
      expect(rect(tester, 'end').left, 70);
    });
  });
}
