import 'package:flint/l10n/l10n.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flint/ui/screens/editor/a/scenario_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('rules show type words, routes and «Всё остальное»', (
    tester,
  ) async {
    await pumpEditor(tester, const RulesPage(profileId: profileId));

    expect(find.text('Mobile.yaml · 3 правила'), findsOneWidget);
    expect(
      find.text('Проверяются сверху вниз до первого совпадения.'),
      findsOneWidget,
    );
    expect(find.text('Домен'), findsOneWidget);
    expect(find.text('Домен и поддомены'), findsOneWidget);
    expect(find.text('Диапазон IP'), findsOneWidget);
    expect(find.text('Всё остальное'), findsOneWidget);
    expect(find.text('Если ничего не подошло'), findsOneWidget);
    expect(find.text('Новое правило'), findsOneWidget);
  });

  testWidgets('a swipe deletes a rule and undo puts it back', (tester) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.drag(find.text('Диапазон IP'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, hasLength(2));
    expect(find.text('Правило удалено'), findsOneWidget);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('the rule sheet changes the route or deletes', (tester) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(find.text('Домен'));
    await tester.pumpAndSettle();
    // Scenarios are offered from the main chain.
    expect(find.text('browser-route'), findsOneWidget);
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(ruleDestination(io.model.globalRules.first), toBlock);
    expect(find.text('qde.example.us → Блокировать'), findsOneWidget);
    // Let the toast go.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Диапазон IP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить правило'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, hasLength(2));
  });

  testWidgets('«Всё остальное» changes the terminal MATCH', (tester) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(find.text('Всё остальное'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(io.model.fallback, toBlock);
    expect(io.model.toYaml('rules: []\n'), contains('MATCH,REJECT'));

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.fallback, toVpn);
  });

  testWidgets('a MATCH to a group shows the group and undoes to it', (
    tester,
  ) async {
    final raw = RoutingModel.fromYaml(
      'proxy-groups:\n'
      '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
      '  - {name: video, type: select, proxies: [DIRECT]}\n'
      'rules:\n'
      '  - DOMAIN,a.example,DIRECT\n'
      '  - MATCH,video\n',
    );
    final io = await pumpEditor(
      tester,
      const RulesPage(profileId: profileId),
      model: raw,
    );
    expect(find.text('video'), findsOneWidget);
    await tester.tap(find.text('Всё остальное'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Через VPN'));
    await tester.pumpAndSettle();
    expect(io.model.fallback, toVpn);
    expect(io.model.terminalRaw, isNull);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.fallbackTarget, 'video');
  });

  testWidgets('search narrows the rules', (tester) async {
    await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(find.byTooltip('Поиск'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'static');
    await tester.pumpAndSettle();
    expect(find.text('Домен и поддомены'), findsOneWidget);
    expect(find.text('Диапазон IP'), findsNothing);
  });

  testWidgets('a refused change comes back and says why', (tester) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    io.refuseNext = 'port in use';
    await tester.tap(find.text('Домен'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло: port in use'), findsOneWidget);
    expect(ruleDestination(io.model.globalRules.first), toBypass);
    expect(find.text('Мимо VPN'), findsNWidgets(3));
  });

  testWidgets('scenarios list their users and open a scenario', (tester) async {
    await pumpEditor(
      tester,
      const RulesPage(profileId: profileId, initial: RulesSegment.scenarios),
    );
    expect(find.text('Mobile.yaml · 1 сценарий'), findsOneWidget);
    expect(
      find.text(
        'Сценарий — свой набор правил. Его назначают приложению или правилу как «Куда».',
      ),
      findsOneWidget,
    );
    expect(find.text('2 правила · используют Chrome'), findsOneWidget);
    expect(find.text('Новый сценарий'), findsOneWidget);
    await tester.tap(find.text('browser-route'));
    await tester.pumpAndSettle();
    expect(find.byType(ScenarioPage), findsOneWidget);
  });

  testWidgets('a new scenario is created and opened', (tester) async {
    final io = await pumpEditor(
      tester,
      const RulesPage(profileId: profileId, initial: RulesSegment.scenarios),
    );
    await tester.tap(find.text('Новый сценарий'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Work apps');
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(io.model.scenarios.last.name, 'work-apps');
    expect(find.text('work-apps'), findsOneWidget);
    expect(find.text('Ни одно приложение не использует'), findsOneWidget);
  });

  testWidgets('lists show their kind and where they are used', (tester) async {
    await pumpEditor(
      tester,
      const RulesPage(profileId: profileId, initial: RulesSegment.lists),
      model: sampleModel.copyWith(
        globalRules: [
          ...sampleModel.globalRules,
          const ListRule(listId: 'blocked', dest: toBlock),
        ],
      ),
    );
    expect(find.text('Mobile.yaml · 1 список'), findsOneWidget);
    expect(find.text('blocked-domains'), findsOneWidget);
    expect(
      find.text('Домены\nСвоя ссылка · используется в правилах, browser-route'),
      findsOneWidget,
    );
    expect(find.text('Новый список'), findsOneWidget);
  });

  test('a pasted list without users says so', () async {
    final l10n = await AppLocalizations.load(const Locale('ru'));
    const m = RoutingModel(
      exitGroup: 'PROXY',
      lists: [
        RoutingList(
          id: 'x',
          name: 'x',
          kind: ListKind.paste,
          behavior: 'ipcidr',
        ),
      ],
      scenarios: [],
      apps: [],
    );
    expect(
      listLines(l10n, m, m.lists.single, 12),
      'IP · 12 правил\nВставленный · не используется',
    );
  });
}
