import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_rule_presets.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/rule_new_sheet.dart';
import 'package:flint/ui/screens/editor/routing/rules_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../iskra/iskra_host.dart';
import 'harness.dart';
import '../../../finders.dart';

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

String _groupsYaml(List<String> groups) => [
  'proxy-groups:',
  '  - {name: Proxy, type: select, proxies: [DIRECT]}',
  for (final g in groups) '  - {name: $g, type: select, proxies: [DIRECT]}',
  '  - {name: Hidden, type: select, hidden: true, proxies: [DIRECT]}',
  'rules:',
  '  - MATCH,Proxy',
  '',
].join('\n');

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

  testWidgets('presets have icons and the source in use a ✓', (tester) async {
    await _openSheet(tester);
    IskraIcons? icon(String label) =>
        tester.widget<IskraChip>(_chip(label)).icon;
    expect(icon('Локальная сеть'), IskraIcons.direct);
    expect(icon('QUIC, STUN, DoT'), IskraIcons.block);
    expect(icon('Адрес'), IskraIcons.check);
    expect(icon('IP'), isNull);
    await _tap(tester, _chip('IP'));
    await tester.pumpAndSettle();
    expect(icon('Адрес'), isNull);
    expect(icon('IP'), IskraIcons.check);
  });

  testWidgets('a rule can go to a group of the profile', (tester) async {
    final yaml = _groupsYaml(['Auto', 'Media']);
    final io = FakeEditorIo.file(yaml);
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    // The exit group is «Через VPN», and a hidden one is not for picking.
    expect(_chip('Proxy'), findsNothing);
    expect(_chip('Hidden'), findsNothing);
    expect(_chip('Media'), findsOneWidget);

    await tester.enterText(_field, 'example.space');
    await tester.pumpAndSettle();
    await _tap(tester, _chip('Auto'));
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Auto'), isTrue);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.yaml, contains('DOMAIN-SUFFIX,example.space,Auto'));
    // The list reads it back as a rule, not as a line of the file.
    expect(find.text('example.\u200Bspace'), findsOneWidget);
    expect(find.text('Домен и поддомены'), findsOneWidget);
    expect(find.widgetWithText(RoutePill, 'Auto'), findsOneWidget);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('the sheet fits 360 dp, text x$scale', (tester) async {
      await pumpEditor(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNewRuleSheet(context, profileId: profileId),
              child: const Text('open'),
            ),
          ),
        ),
        size: const Size(360, 800),
        textScale: scale,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await _tap(tester, _chip('browser-route'));
      await tester.pumpAndSettle();
      expect(_chipOn(tester, 'browser-route'), isTrue);
    });
  }

  testWidgets('a screen reader gets the sheet part by part', (tester) async {
    await _openSheet(tester);
    final titles = find.semantics
        .byPredicate((n) => n.label.contains('Новое правило'))
        .evaluate();
    expect(titles.single.label, 'Новое правило');
    expect(titles.single.rect.height, lessThan(64));
    expect(pressables().keys, containsAll(['Закрыть', 'Адрес', 'Мимо VPN']));
  });

  testWidgets('many groups are picked from a list', (tester) async {
    final yaml = _groupsYaml([for (var i = 1; i <= 8; i++) 'Group $i']);
    final io = FakeEditorIo.file(yaml);
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    expect(_chip('Group 1'), findsNothing);
    await _tap(tester, _chip('Группы'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Group 5'));
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Group 5'), isTrue);
    expect(_chip('Group 1'), findsNothing);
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
    expect(io.models, isEmpty);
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
      const ListRule(listId: 'blocked-domains', dest: toBlock),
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
    await _tap(tester, findTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await _tap(tester, find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.text('ГОТОВЫЕ'), findsNothing);
    expect(io.models, isEmpty);
  });

  testWidgets('an incomplete draft is never reported as saved', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'a..com');
    await tester.pumpAndSettle();
    await _tap(tester, findTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти без сохранения?'), findsOneWidget);
    expect(find.text('Сохранить изменения?'), findsNothing);
    await _tap(tester, find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('a..com'), findsOneWidget);

    await _tap(tester, findTooltip('Закрыть'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.text('Правило добавлено'), findsNothing);
    expect(io.models, isEmpty);
  });

  testWidgets('a swipe down with a draft asks, without one closes', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    Future<void> swipe() async {
      await tester.fling(
        find.text('Новое правило').last,
        const Offset(0, 300),
        1200,
      );
      await tester.pumpAndSettle();
    }

    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await swipe();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // stay
    await tester.pumpAndSettle();
    expect(find.text('example.org'), findsOneWidget);

    await tester.enterText(_field, '');
    await tester.pumpAndSettle();
    await swipe();
    expect(find.text('КУДА'), findsNothing);
    expect(io.models, isEmpty);
  });

  testWidgets('a preset over a draft asks about the draft first', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, _chip('Локальная сеть'));
    await tester.pumpAndSettle();
    expect(find.text('Сохранить изменения?'), findsOneWidget);
    await _tap(tester, find.text('Сохранить').last);
    await tester.pumpAndSettle();
    const draft = MatchRule(
      action: RuleAction.DOMAIN_SUFFIX,
      value: 'example.org',
      dest: toVpn,
    );
    // Both are kept, each where the file places it.
    final rules = io.model.globalRules;
    expect(
      rules,
      unorderedEquals([
        ...sampleModel.globalRules,
        draft,
        ...RulePreset.lanDirect.rules,
      ]),
    );
    expect(
      rules.indexOf(draft),
      greaterThan(rules.indexOf(sampleModel.globalRules.last)),
    );
  });

  testWidgets('a pasted link becomes a rule for its host', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'https://example.org/path');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.patchOnto('rules: []\n'),
      contains('DOMAIN-SUFFIX,example.org,PROXY'),
    );
  });

  testWidgets('a package pasted before the apps load is still an app', (
    tester,
  ) async {
    final gate = Completer<void>();
    final io = FakeEditorIo(sampleModel, apps: sampleApps)
      ..appsGate = gate.future;
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'org.example.claude');
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Адрес'), isTrue);
    gate.complete();
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Приложение'), isTrue);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.model.appRoute('org.example.claude'), toVpn);
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('a combined rule keeps the condition still in the field', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Составное'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'udp');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Добавить условие'));
    await tester.pumpAndSettle();
    // A bad condition says so and is not dropped.
    await tester.enterText(_field, 'a..com');
    await tester.pumpAndSettle();
    expect(
      find.text('Не похоже на адрес, IP, страну или приложение'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(io.models, isEmpty);

    await tester.enterText(_field, '443');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Порт').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Порт источника'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    final rule = io.model.globalRules.last as LogicRule;
    expect(rule.clauses.map((c) => c.serialize()), [
      'NETWORK,UDP',
      'SRC-PORT,443',
    ]);
  });

  testWidgets('any type can be picked by hand', (tester) async {
    final io = await _openSheet(tester);
    await _tap(tester, find.text('Тип'));
    await tester.pumpAndSettle();
    expect(find.text('Что сравнивать'), findsOneWidget);
    await _tap(tester, find.text('Приложение по regex'));
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Приложение'), isTrue);
    await tester.enterText(_field, '.*chrome.*');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.globalRules.last,
      const MatchRule(
        action: RuleAction.PROCESS_NAME_REGEX,
        value: '.*chrome.*',
        dest: toVpn,
      ),
    );
  });

  testWidgets('a country and a geo category are chosen from a list', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    io.categories = ['category-ads', 'youtube'];
    await _tap(tester, find.text('Тип'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Гео-категория'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Выбрать категорию'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'you');
    await tester.pumpAndSettle();
    expect(find.text('category-ads'), findsNothing);
    await tester.tap(find.text('youtube'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.globalRules.last,
      const MatchRule(
        action: RuleAction.GEOSITE,
        value: 'youtube',
        dest: toVpn,
      ),
    );

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Тип'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Страна источника'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Выбрать страну'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('RU'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.globalRules.last,
      const MatchRule(action: RuleAction.SRC_GEOIP, value: 'RU', dest: toVpn),
    );
  });

  testWidgets('a bad port says why; «Точнее» folds back', (tester) async {
    await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, _chip('browser-route'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Точнее'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(1), '99999');
    await tester.pumpAndSettle();
    expect(find.text('От 1 до 65535'), findsOneWidget);
    // The scenario cannot take a combined rule: another route is chosen.
    expect(_chipOn(tester, 'Через VPN'), isTrue);

    // Folded, it still counts and says so, until it is dropped.
    await _tap(tester, find.text('Точнее'));
    await tester.pumpAndSettle();
    expect(find.text('Порт: 99999 — От 1 до 65535'), findsOneWidget);
    await _tap(tester, findTooltip('Убрать порт и сеть'));
    await tester.pumpAndSettle();
    expect(find.text('Порт, сеть, способ сравнения'), findsOneWidget);
    expect(_chipOn(tester, 'browser-route'), isTrue);
  });

  testWidgets('a folded «Точнее» is saved with the rule', (tester) async {
    final io = await _openSheet(tester);
    await tester.enterText(_field, 'example.org');
    await tester.pumpAndSettle();
    await _tap(tester, _chip('Блокировать'));
    await _tap(tester, find.text('Точнее'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(1), '443');
    await _tap(tester, find.text('TCP'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Точнее'));
    await tester.pumpAndSettle();
    expect(find.text('TCP · Порт: 443'), findsOneWidget);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      io.model.patchOnto('rules: []\n'),
      contains(
        'AND,((DOMAIN-SUFFIX,example.org),(DST-PORT,443),(NETWORK,TCP)),REJECT',
      ),
    );
  });

  testWidgets('a combined rule takes an app picked by its name', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Составное'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'tcp');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Добавить условие'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Тип'));
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(IskraRow, 'Приложение'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Выбрать приложение'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'chro');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chrome'));
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Составное'), isTrue);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    final rule = io.model.globalRules.last as LogicRule;
    expect(rule.clauses.map((c) => c.serialize()), [
      'NETWORK,TCP',
      'PROCESS-NAME,org.example.chrome',
    ]);
  });

  testWidgets('typing a name finds the app for a condition too', (
    tester,
  ) async {
    final io = await _openSheet(tester);
    await _tap(tester, _chip('Составное'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Тип'));
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(IskraRow, 'Приложение'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'clau');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('org.example.claude'));
    await tester.pumpAndSettle();
    expect(_chipOn(tester, 'Составное'), isTrue);
    await _tap(tester, find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      (io.model.globalRules.last as LogicRule).clauses.single.params,
      'org.example.claude',
    );
  });

  testWidgets('an app rule names the routes as the apps page does', (
    tester,
  ) async {
    await _openSheet(
      tester,
      model: sampleModel.copyWith(tunnelMode: TunnelMode.all),
    );
    expect(_chip('Мимо VPN'), findsOneWidget);
    await _tap(tester, _chip('Приложение'));
    await tester.pumpAndSettle();
    expect(_chip('Мимо VPN'), findsNothing);
    expect(_chip('Напрямую'), findsOneWidget);
  });
}
