import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../iskra/iskra_host.dart';

void main() {
  testWidgets('buttons, icon buttons and segments can be pressed by TalkBack', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    var segment = 'a';
    await tester.pumpWidget(
      iskraHost(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IskraButton.primary(label: 'Save', onPressed: () => taps++),
              IskraIconButton(
                icon: IskraIcons.copy,
                tooltip: 'Duplicate',
                onPressed: () => taps++,
              ),
              SizedBox(
                width: 300,
                child: IskraSegmented<String>(
                  segments: const [
                    IskraSegment(value: 'a', label: 'Auto'),
                    IskraSegment(value: 'b', label: 'Manual'),
                  ],
                  value: segment,
                  onChanged: (v) => setState(() => segment = v),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final owner = tester.binding.pipelineOwner.semanticsOwner!;
    for (final label in ['Save', 'Duplicate']) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
      owner.performAction(node.id, SemanticsAction.tap);
    }
    final manual = tester.getSemantics(find.bySemanticsLabel('Manual'));
    owner.performAction(manual.id, SemanticsAction.tap);
    await tester.pump();
    expect(taps, 2);
    expect(segment, 'b');
    expect(
      tester.getSize(find.bySemanticsLabel('Auto')).height,
      greaterThanOrEqualTo(48),
    );
    handle.dispose();
  });

  testWidgets('the type chip of a field has a 48 px touch area', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      iskraHost(
        SizedBox(
          width: 340,
          child: IskraTextField(
            label: 'Value',
            typeChip: 'Domain',
            onTypeChipTap: () => taps++,
          ),
        ),
      ),
    );
    final chip = tester.getRect(find.text('Domain'));
    // Just under the 32 px chip, still inside its touch area.
    await tester.tapAt(Offset(chip.center.dx, chip.center.dy + 21));
    expect(taps, 1);
  });
}
