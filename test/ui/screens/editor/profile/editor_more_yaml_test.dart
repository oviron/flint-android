import 'package:flint/profile_routing/group_spec.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/code_editor/find_panel.dart';
import 'package:flint/ui/screens/editor/profile/editor_more_screen.dart';
import 'package:flint/ui/screens/editor/profile/yaml_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

import 'fakes.dart';
import '../../../finders.dart';

CodeLineEditingController _code(WidgetTester tester) =>
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!;

void main() {
  group('Дополнительно', () {
    testWidgets('shows the rare things of a profile', (tester) async {
      await pumpEditorScreen(
        tester,
        const EditorMoreScreen(profileId: sampleProfileId),
        repo: FakeProfileEditRepo(),
      );
      expect(find.text('Дополнительно'), findsOneWidget);
      expect(find.text('Переопределение'), findsOneWidget);
      expect(
        find.text('Свои правила, которые переживут обновление · Стандартный'),
        findsOneWidget,
      );
      expect(find.text('YAML'), findsOneWidget);
      expect(find.text('Просмотр и правка профиля целиком'), findsOneWidget);
      expect(find.text('Экспорт'), findsOneWidget);
      expect(find.text('Сохранить Mobile.yaml в файл'), findsOneWidget);
      expect(find.text('Удалить профиль'), findsOneWidget);
      expect(find.text('Спросит подтверждение'), findsOneWidget);
    });

    testWidgets('deleting the profile asks first', (tester) async {
      final repo = FakeProfileEditRepo();
      await pumpEditorScreen(
        tester,
        const EditorMoreScreen(profileId: sampleProfileId),
        repo: repo,
      );
      await tester.tap(find.text('Удалить профиль'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить Mobile.yaml?'), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(repo.deleted, isFalse);

      await tester.tap(find.text('Удалить профиль'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(repo.deleted, isTrue);
    });
  });

  group('YAML', () {
    testWidgets('warns that an update overwrites edits', (tester) async {
      await pumpEditorScreen(
        tester,
        const ProfileYamlScreen(profileId: sampleProfileId),
        repo: FakeProfileEditRepo(),
      );
      expect(find.text('Mobile.yaml · правка'), findsOneWidget);
      expect(findTooltip('Найти'), findsOneWidget);
      expect(
        find.textContaining('Обновление по ссылке перезапишет правки.'),
        findsOneWidget,
      );
      expect(_code(tester).text, sampleProfile);
    });

    testWidgets('a refusal shows over the code and keeps the draft', (
      tester,
    ) async {
      final repo = FakeProfileEditRepo()..refusal = 'yaml: line 3: bad';
      await pumpEditorScreen(
        tester,
        const ProfileYamlScreen(profileId: sampleProfileId),
        repo: repo,
      );
      _code(tester).text = 'mode: direct\n';
      await tester.pump();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Не сохранено'), findsOneWidget);
      expect(find.text('Ядро не приняло: yaml: line 3: bad'), findsOneWidget);
      expect(_code(tester).text, 'mode: direct\n');
      expect(repo.yaml, sampleProfile);

      repo.refusal = null;
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(repo.yaml, 'mode: direct\n');
      expect(find.text('Не сохранено'), findsNothing);
    });

    group('a search keeps its match in view', () {
      // 400 lines with «needle» in two, the search open; the code's scroll.
      Future<ScrollPosition> open(WidgetTester tester, int at) async {
        await pumpEditorScreen(
          tester,
          const ProfileYamlScreen(profileId: sampleProfileId),
          repo: FakeProfileEditRepo(
            [
              for (var i = 0; i < 400; i++)
                i == at || i == 390 ? 'needle-$i: 1' : 'key-$i: 1',
            ].join('\n'),
          ),
        );
        await tester.tap(findTooltip('Найти'));
        await tester.pump();
        return tester
            .stateList<ScrollableState>(find.byType(Scrollable))
            .map((s) => s.position)
            .firstWhere(
              (p) => p.axis == Axis.vertical && p.maxScrollExtent > 999,
            );
      }

      Future<void> search(WidgetTester tester) async {
        tester
                .widget<CodeEditor>(find.byType(CodeEditor))
                .findController!
                .findInputController
                .text =
            'needle';
        // The search runs in an isolate of its own.
        for (var i = 0; i < 40 && find.text('1/2').evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump();
        }
        expect(find.text('1/2'), findsOneWidget);
        for (var i = 0; i < 12; i++) {
          await tester.pump();
        }
      }

      void expectInView(ScrollPosition position, int line) {
        const height = 18.0;
        // The panel lies over the top of the code, which starts below it.
        final top = 8 + CodeFindPanel.height + line * height - position.pixels;
        expect(top, greaterThanOrEqualTo(CodeFindPanel.height));
        expect(top + height, lessThanOrEqualTo(position.viewportDimension));
      }

      testWidgets('while the field has the focus', (tester) async {
        final position = await open(tester, 300);
        await search(tester);
        expectInView(position, 300);
      });

      testWidgets('while the code has the focus', (tester) async {
        final position = await open(tester, 300);
        await tester.tapAt(
          tester.getCenter(find.byType(CodeEditor)) + const Offset(0, 60),
        );
        await tester.pump(const Duration(seconds: 1));
        await search(tester);
        expectInView(position, 300);
      });

      testWidgets('when the keyboard comes up over it', (tester) async {
        final position = await open(tester, 20);
        await search(tester);
        expect(position.pixels, 0);
        tester.view.viewInsets = const FakeViewPadding(bottom: 900);
        for (var i = 0; i < 12; i++) {
          await tester.pump();
        }
        expectInView(position, 20);
      });
    });

    testWidgets('Отменить brings back what is saved', (tester) async {
      await pumpEditorScreen(
        tester,
        const ProfileYamlScreen(profileId: sampleProfileId),
        repo: FakeProfileEditRepo(),
      );
      _code(tester).text = 'mode: global\n';
      await tester.pump();
      await tester.tap(find.text('Отменить'));
      await tester.pump();
      expect(_code(tester).text, sampleProfile);
    });

    testWidgets('a node YAML must stay a map with a name', (tester) async {
      final repo = FakeProfileEditRepo();
      await pumpEditorScreen(
        tester,
        const NodeYamlScreen(
          profileId: sampleProfileId,
          nodeName: 'ru-up',
          proxy: {'name': 'ru-up', 'type': 'trojan'},
        ),
        repo: repo,
      );
      expect(find.text('Узел · YAML'), findsOneWidget);
      _code(tester).text = '- a\n- b\n';
      await tester.pump();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Нужен YAML-словарь'), findsOneWidget);
      expect(repo.writes, 0);
    });

    for (final (name, from, to, reason) in [
      (
        'a VLESS node without its UUID',
        '    uuid: 00000000-0000-4000-8000-000000000001\n',
        '',
        'узел «qde-xhttp», uuid: Нужно для этого протокола',
      ),
      (
        'a malformed Reality key',
        'A-made_up-Reality-key-of-43-characters-0000',
        'short',
        'узел «qde-xhttp», reality-opts.public-key: '
            'Ключ Reality — 43 символа base64url',
      ),
      (
        'a Shadowsocks cipher the core does not know',
        'type: trojan, server',
        'type: ss, cipher: rot13, server',
        'узел «ru-up», cipher: Ядро не знает такого значения',
      ),
      (
        'a list of the wrong type for DNS',
        'mode: rule\n',
        'mode: rule\n'
            'dns: {fake-ip-filter: ["rule-set:ru-blocked"]}\n',
        'список «ru-blocked» такого типа не подходит для настроек DNS',
      ),
      (
        'a mistyped target',
        'MATCH,VPN',
        'MATCH,VNP',
        'в профиле нет ничего с именем «VNP»',
      ),
      (
        'a group filter with an error',
        'use: [blanc]',
        'use: [blanc], exclude-filter: "(HK"',
        '«Blanc», exclude-filter: ошибка в регулярном выражении',
      ),
      (
        'a subscription filter with an error',
        '    path: ./providers/blanc.yaml\n',
        '    path: ./providers/blanc.yaml\n    filter: "HK`[us"\n',
        '«blanc», filter: ошибка в регулярном выражении',
      ),
      (
        'a circle of groups',
        'proxies: [qde-xhttp], url',
        'proxies: [qde-xhttp, VPN], url',
        'ссылаются друг на друга по кругу: VPN → qde → … → VPN',
      ),
      (
        'a rule without a target',
        'MATCH,VPN',
        'MATCH,',
        'у правила «MATCH,» нет цели',
      ),
    ]) {
      testWidgets('$name is not saved', (tester) async {
        final repo = FakeProfileEditRepo();
        await pumpEditorScreen(
          tester,
          const ProfileYamlScreen(profileId: sampleProfileId),
          repo: repo,
        );
        var text = sampleProfile.replaceFirst(from, to);
        if (name.contains('list')) {
          text = text.replaceFirst('behavior: domain', 'behavior: ipcidr');
        }
        expect(text, isNot(sampleProfile));
        _code(tester).text = text;
        await tester.pump();
        await tester.tap(find.text('Сохранить'));
        await tester.pumpAndSettle();
        expect(find.text('Ядро не приняло: $reason'), findsOneWidget);
        expect(_code(tester).text, text);
        expect(repo.yaml, sampleProfile);
        expect(repo.writes, 0);
      });
    }

    testWidgets('a node YAML the core would not load is not saved', (
      tester,
    ) async {
      final repo = FakeProfileEditRepo();
      await pumpEditorScreen(
        tester,
        const NodeYamlScreen(
          profileId: sampleProfileId,
          nodeName: 'ru-up',
          proxy: {'name': 'ru-up', 'type': 'trojan'},
        ),
        repo: repo,
      );
      _code(tester).text =
          'name: ru-up\ntype: trojan\nserver: ru.example.com\nport: 443\n';
      await tester.pump();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('узел «ru-up», password: Нужно'),
        findsOneWidget,
      );
      expect(repo.yaml, sampleProfile);
    });
  });

  testWidgets('saving on the way out of a node YAML closes only that screen', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await openFromHost(
      tester,
      const NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'ru-up',
        proxy: {'name': 'ru-up', 'type': 'trojan', 'server': 'ru.example.com'},
      ),
      repo,
    );
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: " ru-up "\ntype: trojan\nserver: ru.example.com\nport: 8443\n'
        'password: fake\n';
    await tester.pump();
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();

    expect(find.text('host'), findsOneWidget);
    final node = repo.model.servers.whereType<NodeSource>().singleWhere(
      (s) => s.name == 'ru-up',
    );
    expect(node.proxy['port'], 8443);
    expect(node.proxy['name'], 'ru-up');
  });

  testWidgets('a group the form does not model can be deleted from its YAML', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo(
      sampleProfile.replaceFirst(
        'proxy-groups:\n',
        'proxy-groups:\n  - {name: lb, type: load-balance, proxies: [ru-up]}\n',
      ),
    );
    final lb = repo.model.groups.whereType<RawGroup>().single;
    await openFromHost(
      tester,
      GroupYamlScreen(
        profileId: sampleProfileId,
        group: lb,
        raw: GroupSpec(lb.spec.raw).raw,
      ),
      repo,
    );
    await tester.tap(findTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(repo.model.groups.map((g) => g.name), isNot(contains('lb')));
    expect(find.text('host'), findsOneWidget);
    expect(find.text('Удалено: lb'), findsOneWidget);
  });

  testWidgets('the profile YAML is not saved over a file changed meanwhile', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    repo.yaml = 'mode: rule\nupdated: true\n';
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'mode: direct\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(repo.yaml, 'mode: rule\nupdated: true\n');
    expect(
      find.text(
        'Профиль изменился, пока шло сохранение. Откройте его заново и '
        'повторите правку',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a node YAML is not saved over a node changed since', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    final stored = repo.model.servers
        .whereType<NodeSource>()
        .singleWhere((s) => s.name == 'ru-up')
        .proxy;
    await pumpEditorScreen(
      tester,
      NodeYamlScreen(
        profileId: sampleProfileId,
        nodeName: 'ru-up',
        proxy: stored,
        stored: stored,
      ),
      repo: repo,
    );
    repo.yaml = repo.yaml.replaceFirst('password: fake}', 'password: new}');
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        'name: ru-up\ntype: trojan\nserver: ru.example.com\nport: 1\n'
        'password: fake\n';
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Узел изменился, пока был открыт (обновилась подписка?). '
        'Откройте его заново',
      ),
      findsOneWidget,
    );
    expect(repo.yaml, contains('password: new}'));
  });

  testWidgets('the YAML menu steps back one edit', (tester) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const ProfileYamlScreen(profileId: sampleProfileId),
      repo: repo,
    );
    final code = tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!;
    code.text = 'mode: global\n';
    await tester.pump();
    await tester.tap(findTooltip('Ещё: копировать, экспорт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Шаг назад'));
    await tester.pumpAndSettle();
    expect(code.text, sampleProfile);
  });
}
