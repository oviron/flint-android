import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'iskra_host.dart';

void main() {
  testWidgets('a lone switch takes taps over the touch height, once each', (
    tester,
  ) async {
    final taps = <bool>[];
    await tester.pumpWidget(
      iskraHost(
        IskraSwitch(
          value: false,
          onChanged: taps.add,
          touchTarget: true,
          targetPadding: const EdgeInsets.only(right: 16),
        ),
      ),
    );
    final area = tester.getRect(find.byType(IskraSwitch));
    expect(area.height, IskraSize.touch);
    expect(area.width, 52 + 16);

    // Above the 32 dp track, and in the padding after it.
    await tester.tapAt(area.topCenter + const Offset(0, 4));
    await tester.tapAt(area.centerRight - const Offset(4, 0));
    await tester.tap(find.byType(IskraSwitch));
    expect(taps, [true, true, true]);
  });

  testWidgets('a switch in a row keeps to its track', (tester) async {
    await tester.pumpWidget(
      iskraHost(IskraSwitch(value: false, onChanged: (_) {})),
    );
    expect(tester.getSize(find.byType(IskraSwitch)), const Size(52, 32));
  });

  testWidgets('a lone switch meets the tap target guideline', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      iskraHost(
        IskraSwitch(
          value: true,
          onChanged: (_) {},
          semanticLabel: 'HTTP',
          touchTarget: true,
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
