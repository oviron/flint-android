import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/rules_page.dart';
import 'package:flint/ui/screens/editor/routing/scenario_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';
import '../../../finders.dart';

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

  for (final edited in [false, true]) {
    testWidgets('undoing a deletion leaves the file as it was, '
        '${edited ? 'but for an edit since' : 'byte for byte'}', (
      tester,
    ) async {
      const file = '''
# mine
proxy-groups: [{name: Proxy, type: select, proxies: [DIRECT]}]
rules:
  # wide
  - DOMAIN-SUFFIX,example.com,REJECT # ads
  - PROCESS-NAME,org.example,Proxy
  -   "GEOIP, private, DIRECT, no-resolve, src"
  - MATCH,Proxy
''';
      final io = FakeEditorIo(RoutingModel.fromYaml(file))..yaml = file;
      await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
      await tester.drag(find.text('Домен и поддомены'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(
        io.yaml,
        file.replaceFirst('  - DOMAIN-SUFFIX,example.com,REJECT # ads\n', ''),
      );
      const edit = 'log-level: debug\n';
      if (edited) io.yaml = '$edit${io.yaml}';

      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();
      if (edited) {
        expect(io.yaml, startsWith(edit));
        expect(
          ProfileRulesDocument(io.yaml!).ruleLines,
          ProfileRulesDocument(file).ruleLines,
        );
      } else {
        expect(io.yaml, file);
      }
    });
  }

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
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Диапазон IP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить правило'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, hasLength(2));
  });

  group('a rule to a group', () {
    const yaml =
        'proxy-groups:\n'
        '  - {name: Proxy, type: select, proxies: [DIRECT]}\n'
        '  - {name: Auto, type: url-test, proxies: [DIRECT]}\n'
        '  - {name: Media, type: select, proxies: [DIRECT]}\n'
        'rule-providers:\n'
        '  tg: {type: http, behavior: ipcidr, url: "https://l.example/tg", path: ./tg}\n'
        'sub-rules:\n'
        '  browser: ["MATCH,Proxy"]\n'
        'rules:\n'
        '  - DOMAIN-SUFFIX,a.example,Auto\n'
        '  - RULE-SET,tg,Auto,no-resolve\n'
        '  - MATCH,Proxy\n';

    Future<FakeEditorIo> open(WidgetTester tester, [String file = yaml]) async {
      final io = FakeEditorIo(RoutingModel.fromYaml(file))..yaml = file;
      await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
      return io;
    }

    List<String> rules(FakeEditorIo io) =>
        serializeRoutingRules(ProfileRulesDocument(io.yaml!).rules);

    for (final (label, line) in const [
      ('Через VPN', 'DOMAIN-SUFFIX,a.example,Proxy'),
      ('Мимо VPN', 'DOMAIN-SUFFIX,a.example,DIRECT'),
      ('Media', 'DOMAIN-SUFFIX,a.example,Media'),
      ('browser', 'SUB-RULE,(DOMAIN-SUFFIX,a.example),browser'),
    ]) {
      testWidgets('goes to «$label» from its pill, and back', (tester) async {
        final io = await open(tester);
        await tester.tap(find.widgetWithText(RoutePill, 'Auto').first);
        await tester.pumpAndSettle();
        // Every route a new rule has; the one in use is chosen.
        for (final route in ['Блокировать', 'Media', 'browser']) {
          expect(find.widgetWithText(IskraRow, route), findsOneWidget);
        }
        final auto = find.widgetWithText(IskraRow, 'Auto').last;
        expect(tester.widget<IskraRow>(auto).selected, isTrue);

        await tester.tap(find.widgetWithText(IskraRow, label).last);
        await tester.pumpAndSettle();
        expect(rules(io), contains(line));
        expect(find.text('a.example → $label'), findsOneWidget);

        await tester.tap(find.text('Отменить'));
        await tester.pumpAndSettle();
        expect(rules(io), rules(FakeEditorIo(io.model)..yaml = yaml));
      });
    }

    testWidgets('a list keeps its no-resolve wherever it goes', (tester) async {
      final io = await open(tester);
      await tester.tap(find.widgetWithText(RoutePill, 'Auto').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(IskraRow, 'Мимо VPN').last);
      await tester.pumpAndSettle();
      expect(rules(io), contains('RULE-SET,tg,DIRECT,no-resolve'));
      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();
      expect(rules(io), contains('RULE-SET,tg,Auto,no-resolve'));
    });

    testWidgets('an ordinary rule goes to a group, and back', (tester) async {
      final file = yaml.replaceFirst('a.example,Auto', 'a.example,DIRECT');
      final io = await open(tester, file);
      await tester.tap(find.widgetWithText(RoutePill, 'Мимо VPN'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(IskraRow, 'Media').last);
      await tester.pumpAndSettle();
      expect(rules(io), contains('DOMAIN-SUFFIX,a.example,Media'));
      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();
      expect(rules(io), contains('DOMAIN-SUFFIX,a.example,DIRECT'));
    });

    testWidgets('a profile of many groups offers them in a list', (
      tester,
    ) async {
      final more = [
        for (var i = 0; i < 8; i++)
          '  - {name: G$i, type: select, proxies: [DIRECT]}\n',
      ].join();
      final io = await open(
        tester,
        yaml.replaceFirst('rule-providers:', '${more}rule-providers:'),
      );
      await tester.tap(find.widgetWithText(RoutePill, 'Auto').first);
      await tester.pumpAndSettle();
      expect(find.text('G5'), findsNothing);
      await tester.tap(find.widgetWithText(IskraRow, 'Группы'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('G5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('G5'));
      await tester.pumpAndSettle();
      expect(rules(io), contains('DOMAIN-SUFFIX,a.example,G5'));
    });
  });

  testWidgets('«Всё остальное» changes the terminal MATCH', (tester) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(find.text('Всё остальное'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(io.model.defaultRoute, toBlock);
    expect(io.model.patchOnto('rules: []\n'), contains('MATCH,REJECT'));

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.defaultRoute, toVpn);
  });

  // A MATCH to a group makes that group the exit (`exitGroupOf`), which
  // reads as «Через VPN»; a MATCH to a node keeps its name.
  testWidgets('a MATCH to a node shows the node and undoes to it', (
    tester,
  ) async {
    final raw = RoutingModel.fromYaml(
      'proxies:\n'
      '  - {name: video, type: socks5, server: v.example, port: 1080}\n'
      'proxy-groups:\n'
      '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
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
    expect(io.model.defaultRoute, toVpn);
    expect(io.model.terminalRaw, isNull);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.fallbackTarget, 'video');
  });

  testWidgets('search narrows the rules', (tester) async {
    await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(findTooltip('Поиск'));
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

  testWidgets('a blank scenario name creates nothing', (tester) async {
    final io = await pumpEditor(
      tester,
      const RulesPage(profileId: profileId, initial: RulesSegment.scenarios),
    );
    await tester.tap(find.text('Новый сценарий'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '   ');
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(io.writes, isEmpty);
    expect(io.model.scenarios, sampleModel.scenarios);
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
          payload: ['192.0.2.0/24', '198.51.100.0/24'],
        ),
      ],
      scenarios: [],
      apps: [],
    );
    expect(
      listLines(l10n, m, m.lists.single, null),
      'IP · 2 записи\nВставленный · не используется',
    );
  });

  test('a list read from a file does not pass for a link', () async {
    final l10n = await AppLocalizations.load(const Locale('ru'));
    const l = RoutingList(id: 'x', name: 'x', kind: ListKind.url);
    expect(listLines(l10n, sampleModel, l, null), contains('Файл · '));
  });

  testWidgets('the search keeps what is typed letter by letter', (
    tester,
  ) async {
    await pumpEditor(tester, const RulesPage(profileId: profileId));
    await tester.tap(findTooltip('Поиск'));
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    for (final text in ['s', 'st', 'stx', 'st']) {
      tester.testTextInput.enterText(text);
      await tester.pumpAndSettle();
      final state = tester.widget<EditableText>(field);
      expect(state.controller.text, text);
      expect(state.focusNode.hasFocus, isTrue);
    }
    expect(find.text('Домен и поддомены'), findsOneWidget);
    expect(find.text('Диапазон IP'), findsNothing);
  });

  testWidgets('«Отменить» is offered after a swipe the core takes time over', (
    tester,
  ) async {
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    final gate = Completer<void>();
    io.writeGate = gate.future;
    await tester.drag(find.text('Диапазон IP'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Диапазон IP'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('of two equal rules the swiped one goes', (tester) async {
    const a = MatchRule(
      action: RuleAction.DOMAIN_SUFFIX,
      value: 'a.example',
      dest: toBypass,
    );
    final block = ruleWithDestination(a, toBlock);
    final io = await pumpEditor(
      tester,
      const RulesPage(profileId: profileId),
      model: sampleModel.copyWith(globalRules: [a, block, a, a]),
    );
    await tester.drag(
      find.text('Домен и поддомены').at(2),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(io.model.globalRules, [a, block, a]);
    await tester.drag(
      find.text('Домен и поддомены').at(2),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(io.model.globalRules, [a, block]);
  });

  testWidgets('a rule is moved by a big enough handle or by actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final io = await pumpEditor(tester, const RulesPage(profileId: profileId));
    final handle = find.byType(ReorderableDragStartListener).first;
    expect(tester.getSize(handle).shortestSide, greaterThanOrEqualTo(48));

    final row = tester.getSemantics(find.text('Диапазон IP'));
    final actions = {
      for (final id in row.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label: id,
    };
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        viewId: tester.view.viewId,
        nodeId: row.id,
        arguments: actions['Переместить в начало'],
      ),
    );
    await tester.pumpAndSettle();
    expect(io.model.globalRules.first, sampleModel.globalRules.last);
    semantics.dispose();
  });

  testWidgets('a drag moves the rule by the order on the screen', (
    tester,
  ) async {
    final io = FakeEditorIo(sampleModel);
    io.yaml = 'rules: []\n';
    io.model = RoutingModel.fromYaml(io.yaml = sampleModel.patchOnto(io.yaml!));
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    await tester.tap(find.text('Новое правило'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Локальная сеть'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    final before = io.model.globalRules;
    final handles = find.byType(ReorderableDragStartListener);
    final last = before.length - 1;
    final gesture = await tester.startGesture(
      tester.getTopLeft(handles.at(last)) + const Offset(3, 3),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final up =
        tester.getCenter(handles.at(last - 1)).dy -
        tester.getCenter(handles.at(last)).dy;
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, up / 10 - 3));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(io.model.globalRules, [
      ...before.take(last - 1),
      before[last],
      before[last - 1],
    ]);
  });

  testWidgets('undo brings back a profile without MATCH', (tester) async {
    const none = RoutingModel(
      exitGroup: 'PROXY',
      lists: [],
      scenarios: [Scenario(name: 'browser', rules: [])],
      apps: [],
    );
    final io = await pumpEditor(
      tester,
      const RulesPage(profileId: profileId),
      model: none,
    );
    Future<void> blockAndUndo() async {
      await tester.tap(find.text('Всё остальное'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Блокировать'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();
    }

    await blockAndUndo();
    expect(io.writes.first.defaultRoute, toBlock);
    expect(io.model.defaultRoute, isNull);

    await pumpEditor(
      tester,
      const ScenarioPage(profileId: profileId, name: 'browser'),
      io: io,
    );
    await blockAndUndo();
    expect(io.writes[2].scenarios.single.defaultDest, toBlock);
    expect(io.model.scenarios.single.defaultDest, isNull);
    expect(find.text('Дальше по общим правилам'), findsOneWidget);
  });

  testWidgets('undo works after the page is closed', (tester) async {
    final io = await pumpEditor(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const RulesPage(profileId: profileId),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Диапазон IP'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(findTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(io.model.globalRules, sampleModel.globalRules);
  });

  testWidgets('a scenario only rules use is not called unused', (tester) async {
    await pumpEditor(
      tester,
      const RulesPage(profileId: profileId, initial: RulesSegment.scenarios),
      model: sampleModel.copyWith(
        apps: const [],
        globalRules: const [
          ListRule(listId: 'blocked', dest: ToScenario('browser-route')),
        ],
      ),
    );
    expect(find.text('2 правила · используют 1 правило'), findsOneWidget);
  });

  testWidgets('a rule that outranks app routes says so', (tester) async {
    await pumpEditor(
      tester,
      const RulesPage(profileId: profileId),
      model: sampleModel.copyWith(
        globalRules: const [
          MatchRule(
            action: RuleAction.DOMAIN,
            value: 'ads.example.org',
            dest: toBlock,
            priority: true,
          ),
        ],
      ),
    );
    expect(find.text('Домен · выше приложений'), findsOneWidget);
  });

  testWidgets('found rules offer a screen reader no moves', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpEditor(tester, const RulesPage(profileId: profileId));
    List<int> moves(String text) =>
        tester
            .getSemantics(find.text(text))
            .getSemanticsData()
            .customSemanticsActionIds ??
        const [];
    expect(moves('Домен и поддомены'), isNotEmpty);
    await tester.tap(findTooltip('Поиск'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 's');
    await tester.pumpAndSettle();
    expect(moves('Домен и поддомены'), isEmpty);
    semantics.dispose();
  });

  testWidgets('a drag above the safety rules is taken back whole', (
    tester,
  ) async {
    const file =
        'proxy-groups:\n'
        '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
        'rules:\n'
        '  - GEOIP,private,DIRECT\n'
        '  - DOMAIN-SUFFIX,a.example,DIRECT\n'
        '  - DOMAIN-SUFFIX,b.example,DIRECT\n'
        '  - MATCH,PROXY\n';
    final semantics = tester.ensureSemantics();
    final io = FakeEditorIo(RoutingModel.fromYaml(file))..yaml = file;
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    final before = io.model.globalRules;
    final row = tester.getSemantics(find.text('b.​example'));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        viewId: tester.view.viewId,
        nodeId: row.id,
        arguments: row.getSemanticsData().customSemanticsActionIds!.firstWhere(
          (id) =>
              CustomSemanticsAction.getAction(id)!.label ==
              'Переместить в начало',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(io.model.globalRules, [before[0], before[2], before[1]]);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(io.model.globalRules, before);
    semantics.dispose();
  });

  testWidgets('a spare MATCH is mentioned and left alone', (tester) async {
    const file =
        'proxy-groups:\n'
        '  - {name: PROXY, type: select, proxies: [DIRECT]}\n'
        'rules:\n'
        '  - MATCH,PROXY\n'
        '  - MATCH,DIRECT\n';
    final io = FakeEditorIo(RoutingModel.fromYaml(file))..yaml = file;
    await pumpEditor(tester, const RulesPage(profileId: profileId), io: io);
    expect(
      find.text('Если ничего не подошло\nесть запасной MATCH: DIRECT'),
      findsOneWidget,
    );
    await tester.tap(find.text('Всё остальное'));
    await tester.pumpAndSettle();
    expect(find.textContaining('меняется в YAML'), findsOneWidget);
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    expect(io.yaml, contains('MATCH,REJECT'));
    expect(io.yaml, contains('MATCH,DIRECT'));
  });
}
