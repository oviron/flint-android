import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/screens/settings/palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ValueNotifier<Color>> _pump(WidgetTester tester, Color start) async {
  final color = ValueNotifier<Color>(start);
  addTearDown(color.dispose);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      locale: const Locale('en'),
      home: Center(
        child: SizedBox.square(
          dimension: 240,
          child: Palette(controller: color),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return color;
}

HSVColor _hsv(ValueNotifier<Color> color) => HSVColor.fromColor(color.value);

void main() {
  testWidgets('dragging round the wheel and in the square changes the colour', (
    tester,
  ) async {
    final color = await _pump(tester, const Color(0xFFFF0000));
    final box = tester.getRect(find.byType(Palette));
    // On the ring, at the bottom: another hue.
    await tester.dragFrom(
      box.bottomCenter - const Offset(0, 14),
      const Offset(-1, 0),
    );
    await tester.pump();
    final hue = _hsv(color).hue;
    expect(hue, isNot(closeTo(0, 1)));

    // In the square's corner: the hue stays, the shade changes.
    await tester.dragFrom(box.center, const Offset(-30, 30));
    await tester.pump();
    final shade = _hsv(color);
    expect(shade.hue, closeTo(hue, 3));
    expect(shade.value, lessThan(1));
  });

  testWidgets('a screen reader reads and adjusts each of the three values', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final color = await _pump(
      tester,
      const HSVColor.fromAHSV(1, 120, 0.5, 0.5).toColor(),
    );

    final hue = find.bySemanticsLabel('Hue');
    final saturation = find.bySemanticsLabel('Saturation');
    final brightness = find.bySemanticsLabel('Brightness');
    expect(
      tester.getSemantics(hue),
      matchesSemantics(
        label: 'Hue',
        value: '120°',
        increasedValue: '125°',
        decreasedValue: '115°',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        isSlider: true,
      ),
    );
    expect(tester.getSemantics(saturation).value, '50%');
    expect(tester.getSemantics(brightness).value, '50%');

    tester.semantics.increase(find.semantics.byLabel('Hue'));
    await tester.pump();
    expect(_hsv(color).hue, closeTo(125, 1));

    tester.semantics.decrease(find.semantics.byLabel('Saturation'));
    await tester.pump();
    expect(_hsv(color).saturation, closeTo(0.45, 0.01));

    tester.semantics.increase(find.semantics.byLabel('Brightness'));
    await tester.pump();
    expect(_hsv(color).value, closeTo(0.55, 0.01));
    handle.dispose();
  });

  testWidgets('the keys move the shade and the hue', (tester) async {
    final color = await _pump(
      tester,
      const HSVColor.fromAHSV(1, 120, 0.5, 0.5).toColor(),
    );
    Focus.of(tester.element(find.byType(Stack).first)).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_hsv(color).saturation, closeTo(0.55, 0.01));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_hsv(color).value, closeTo(0.45, 0.01));

    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pump();
    expect(_hsv(color).hue, closeTo(125, 1));
  });
}
