import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/screens/editor/routing/apps_page.dart';
import 'package:flint/ui/screens/editor/routing/scenario_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';
import '../../../finders.dart';

const _page = ScenarioPage(profileId: profileId, name: 'browser-route');

void main() {
  testWidgets('a scenario shows its users and rules', (tester) async {
    await pumpEditor(tester, _page);
    expect(find.text('browser-route'), findsOneWidget);
    expect(find.text('Сценарий · 2 правила'), findsOneWidget);
    expect(find.text('Используют: Chrome'), findsOneWidget);
    expect(find.text('Изменить в «Приложениях»'), findsOneWidget);
    expect(find.text('blocked-domains'), findsOneWidget);
    expect(find.text('Список'), findsOneWidget);
    expect(find.text('Гео-категория'), findsOneWidget);
    expect(find.text('Всё остальное'), findsOneWidget);
    expect(find.text('Новое правило'), findsOneWidget);
  });

  testWidgets('scenario rules route without scenarios of their own', (
    tester,
  ) async {
    final io = await pumpEditor(tester, _page);
    await tester.tap(find.text('Гео-категория'));
    await tester.pumpAndSettle();
    expect(find.text('Через VPN'), findsWidgets);
    // No scenario inside a scenario.
    expect(find.text('browser-route'), findsOneWidget);
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(ruleDestination(io.model.rulesIn('browser-route').last), toBlock);
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('the users card opens the apps', (tester) async {
    await pumpEditor(tester, _page);
    await tester.tap(find.text('Используют: Chrome'));
    await tester.pumpAndSettle();
    expect(find.byType(AppsRoutingPage), findsOneWidget);
  });

  testWidgets('a scenario in use is not deleted', (tester) async {
    final io = await pumpEditor(tester, _page);
    await tester.tap(findTooltip('Ещё: переименовать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить сценарий'));
    await tester.pumpAndSettle();
    expect(find.text('Нельзя удалить: им пользуются Chrome'), findsOneWidget);
    expect(io.model.scenarios, hasLength(1));
  });

  testWidgets('an unused scenario is renamed and deleted', (tester) async {
    final io = await pumpEditor(
      tester,
      _page,
      model: sampleModel.copyWith(apps: const []),
    );
    await tester.tap(findTooltip('Ещё: переименовать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Переименовать'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Web');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.model.scenarios.single.name, 'web');
    expect(find.text('web'), findsOneWidget);

    await tester.tap(findTooltip('Ещё: переименовать, удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить сценарий'));
    await tester.pumpAndSettle();
    expect(
      find.text('Сценарий «web» и его правила будут удалены.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(io.model.scenarios, isEmpty);
  });
}
