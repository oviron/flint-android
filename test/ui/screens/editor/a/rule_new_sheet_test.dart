import 'package:flint/enum/enum.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

Future<FakeEditorIo> _openSheet(
  WidgetTester tester, {
  RoutingModel? model,
}) async {
  final io = await pumpEditor(
    tester,
    const RulesPage(profileId: profileId),
    model: model ?? sampleModel,
  );
  await tester.tap(find.text('Новое правило'));
  await tester.pumpAndSettle();
  return io;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Finder get _field => find.byType(EditableText).first;

Finder _chip(String label) => find.widgetWithText(IskraChip, label);

bool _chipOn(WidgetTester tester, String label) =>
    tester.widget<IskraChip>(_chip(label)).selected;

void main() {
  testWidgets('the sheet offers presets, sources, the value and «Куда»', (
    tester,
  ) async {
    await _openSheet(tester);
    expect(find.text('ГОТОВЫЕ'), findsOneWidget);
    expect(_chip('Локальная сеть'), findsOneWidget);
    expect(_chip('QUIC, STUN, DoT'), findsOneWidget);
    expect(find.text('Адрес, IP, страна или приложение'), findsOneWidget);
    expect(_chip('По списку'), findsOneWidget);
    expect(_chip('Составное'), findsOneWidget);
    expect(find.text('КУДА'), findsOneWidget);
    expect(_chip('browser-route'), findsOneWidget);
    expect(find.text('Точнее'), findsOneWidget);
  });

  testWidgets('a domain is understood and saved with subdomains', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.space');
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Адрес'), isTrue);
    expect(find.text('С поддоменами: static.example.space'), findsOneWidget);

    await _tap(tester, _chip('Мимо VPN'));
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.globalRules.last,
      const MatchRule(
        action: RuleAction.DOMAIN_SUFFIX,
        value: 'example.space',
        dest: toBypass,
      ),
    );
    expect(find.text('Правило добавлено'), findsOneWidget);
  });

  testWidgets('an IP is understood as IP', (tester) async {
    await _openSheet(tester);
    await tester.enterText(_field, '10.0.0.0/8');
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'IP'), isTrue);
    expect(_chipOn(tester, 'Адрес'), isFalse);
  });

  testWidgets('a refusal keeps the draft and says why', (tester) async {
    final io = await _openSheet(tester);
    io.refuseNext = 'bad rule';
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло: bad rule'), findsOneWidget);
    expect(find.text('example.org'), findsOneWidget);
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('nonsense input cannot be saved', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'a..com');
    await tester.pumpAndSettle();
    expect(
      find.text('Не похоже на адрес, IP, страну или приложение'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.writes, isEmpty);
  });

  testWidgets('«Точнее» adds a port and a network', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Точнее'));
    await tester.pumpAndSettle();
    await _tap(tester, _chip('Только этот домен'));
    await tester.enterText(find.byType(EditableText).at(1), '443');
    await _tap(tester, find.text('UDP'));
    await tester.pumpAndSettle();
    // A combined rule cannot go to a scenario.
    expect(_chip('browser-route'), findsNothing);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    final rule = io.model.globalRules.last as LogicRule;
    expect(rule.op, RuleAction.AND);
    expect(rule.clauses.map((c) => '${c.action.value},${c.params}'), [
      'DOMAIN,example.org',
      'DST-PORT,443',
      'NETWORK,UDP',
    ]);
  });

  testWidgets('«По списку» picks a list of the profile', (tester) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('По списку'));
    await tester.pumpAndSettle();
    await _tap(tester, _chip('blocked-domains'));
    await _tap(tester, _chip('Блокировать'));
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.globalRules.last,
      const ListRule(listId: 'blocked', dest: toBlock),
    );
  });

  testWidgets('an app becomes the app route', (tester) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Приложение'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'clau');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('org.example.claude'));
    await tester.pumpAndSettle();
    await _tap(tester, _chip('browser-route'));
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.appRoute('org.example.claude'),
      const ToScenario('browser-route'),
    );
  });

  testWidgets('composite conditions are joined', (tester) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Составное'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Любое условие'));
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Добавить условие'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, '443');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Добавить условие'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    final rule = io.model.globalRules.last as LogicRule;
    expect(rule.op, RuleAction.OR);
    expect(rule.clauses, hasLength(2));
  });

  testWidgets('a preset applies at once and undo takes it out', (tester) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Локальная сеть'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, containsAll(RulePreset.lanDirect.rules));
    expect(find.text('Добавлено: Локальная сеть'), findsOneWidget);
    await _tap(tester, find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('leaving with a draft asks to save', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await _tap(tester, find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(io.model.rulesIn(null).last, isA<MatchRule>());
    expect(find.text('Новое правило'), findsOneWidget);
  });

  testWidgets('× with a draft asks too; «Не сохранять» drops it', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await _tap(tester, find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.text('ГОТОВЫЕ'), findsNothing);
    expect(io.writes, isEmpty);
  });
}
