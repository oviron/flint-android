import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'iskra_host.dart';

void main() {
  testWidgets('a FAB with a long label keeps both side margins', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      iskraHost(
        SizedBox.expand(
          child: IskraScaffold(
            body: const SizedBox(),
            fab: IskraFab(
              label: 'Проверить задержку · Proxy group with a long name',
              icon: IskraIcons.bolt,
              onPressed: () {},
              onMenu: () {},
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(IskraFab));
    expect(rect.left, greaterThanOrEqualTo(kFloatingActionButtonMargin));
    expect(rect.right, lessThanOrEqualTo(360 - kFloatingActionButtonMargin));
    expect(tester.takeException(), isNull);
  });
}
