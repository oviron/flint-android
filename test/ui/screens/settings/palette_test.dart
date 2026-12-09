import 'package:flint/ui/screens/settings/palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dragging round the wheel and in the square changes the colour', (
    tester,
  ) async {
    final color = ValueNotifier<Color>(const Color(0xFFFF0000));
    addTearDown(color.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 240,
            child: Palette(controller: color),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(Palette));
    // On the ring, at the bottom: another hue.
    await tester.dragFrom(
      box.bottomCenter - const Offset(0, 14),
      const Offset(-1, 0),
    );
    await tester.pump();
    final hue = HSVColor.fromColor(color.value).hue;
    expect(hue, isNot(closeTo(0, 1)));

    // In the square's corner: the hue stays, the shade changes.
    await tester.dragFrom(box.center, const Offset(-30, 30));
    await tester.pump();
    final shade = HSVColor.fromColor(color.value);
    expect(shade.hue, closeTo(hue, 3));
    expect(shade.value, lessThan(1));
  });
}
