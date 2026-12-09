import 'package:flint/enum/enum.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('openServers closes what is open and shows the Servers tab', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (sheet) => TextButton(
                  onPressed: () => IskraRoutes.openServers(sheet),
                  child: const Text('all servers'),
                ),
              ),
              child: const Text('open sheet'),
            ),
          ),
        ),
      ),
    );
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);

    await tester.tap(find.text('open sheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('all servers'));
    await tester.pumpAndSettle();

    expect(find.text('all servers'), findsNothing);
    expect(container.read(currentPageLabelProvider), PageLabel.proxies);
  });
}
