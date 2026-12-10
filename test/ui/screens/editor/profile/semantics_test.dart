import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/node_form_screen.dart';
import 'package:material_ui/material_ui.dart';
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
    for (final label in ['Save', 'Duplicate']) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
      tester.semantics.tap(find.semantics.byLabel(label));
    }
    tester.semantics.tap(find.semantics.byLabel('Manual'));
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

  testWidgets('a chip and a field are read once', (tester) async {
    final done = <String>[];
    await tester.pumpWidget(
      iskraHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IskraChip.choice(
              label: 'Block',
              selected: true,
              onTap: () => done.add('Block'),
            ),
            IskraChip.removable(
              label: 'Clause',
              onRemove: () => done.add('-Clause'),
            ),
            IskraChip.add(label: 'More', onTap: () => done.add('More')),
            SizedBox(
              width: 340,
              child: IskraTextField(
                label: 'Address',
                typeChip: 'Domain',
                onTypeChipTap: () => done.add('Domain'),
              ),
            ),
            SelectField(
              label: 'Type',
              value: 'VLESS',
              onTap: () => done.add('Type'),
            ),
          ],
        ),
      ),
    );
    expect(labelsWith('Block'), ['Block']);
    expect(labelsWith('Clause'), unorderedEquals(['Clause', 'Delete Clause']));
    expect(labelsWith('More'), ['More']);
    expect(labelsWith('Domain'), ['Domain']);
    expect(labelsWith('Type'), ['Type']);
    expect(labelsWith('VLESS'), isEmpty);
    expect(
      tester.getSemantics(find.byType(SelectField)),
      matchesSemantics(
        label: 'Type',
        value: 'VLESS',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      pressables().keys,
      containsAll(['Block', 'Delete Clause', 'More', 'Domain', 'Type']),
    );
    for (final label in ['Block', 'Delete Clause', 'More', 'Domain', 'Type']) {
      tester.semantics.tap(find.semantics.byLabel(label));
    }
    expect(done, ['Block', '-Clause', 'More', 'Domain', 'Type']);
  });
}
