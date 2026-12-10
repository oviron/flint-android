import 'package:flint/telemetry/providers.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';

class _FailingCrashes extends PendingCrashesNotifier {
  @override
  Future<List<PendingCrash>> build() async => [
    PendingCrash(
      id: 'c1',
      process: 'app',
      kind: 'dart',
      time: DateTime(2026, 12, 8),
      summary: 'StateError',
    ),
  ];

  @override
  Future<int> send() async => throw StateError('offline');
}

void main() {
  testWidgets('a crash report that does not go says so and logs why', (
    tester,
  ) async {
    final logged = <String>[];
    final print = debugPrint;
    debugPrint = (text, {wrapWidth}) => logged.add(text ?? '');
    addTearDown(() => debugPrint = print);
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(),
        pendingCrashesProvider.overrideWith(_FailingCrashes.new),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отправить'));
    await tester.pump();
    expect(logged.where((line) => line.contains('crash reports not sent')), [
      contains('offline'),
    ]);
    expect(find.textContaining('Не удалось отправить'), findsOneWidget);
  });
}
