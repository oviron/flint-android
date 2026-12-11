import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flint/ui/screens/editor/profile/override_rule_sheet.dart';
import 'package:flint/ui/screens/editor/profile/override_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../../finders.dart';

/// The profile's own rules, as the fake repo stores them.
class _Rules extends ProfileAddedRules {
  final FakeProfileEditRepo repo;

  _Rules(this.repo);

  @override
  Stream<List<Rule>> build(int profileId) => repo.watchOverrideRules();
}

class _Scripts extends Scripts {
  final List<Script> initial;

  _Scripts([this.initial = const []]);

  @override
  Stream<List<Script>> build() => Stream.value(initial);
}

class _GlobalRules extends GlobalRules {
  final List<Rule> initial;

  _GlobalRules([this.initial = const []]);

  @override
  Stream<List<Rule>> build() => Stream.value(initial);
}

class _Disabled extends ProfileDisabledRuleIds {
  final List<int> initial;

  _Disabled([this.initial = const []]);

  @override
  Stream<List<int>> build(int profileId) => Stream.value(initial);
}

const _fileProfile = Profile(
  id: sampleProfileId,
  label: 'Mobile.yaml',
  autoUpdateDuration: Duration(days: 1),
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required FakeProfileEditRepo repo,
  List<Rule> rules = const [],
  Profile profile = sampleProfileRow,
  bool host = false,
  List<Script> scripts = const [],
}) async {
  repo.overrideRules = List.of(rules);
  const screen = OverrideScreen(profileId: sampleProfileId);
  await pumpEditorScreen(
    tester,
    host ? const HostPage(screen) : screen,
    repo: repo,
    profiles: [profile],
    overrides: [
      profileAddedRulesProvider.overrideWith2((_) => _Rules(repo)),
      scriptsProvider.overrideWith(() => _Scripts(scripts)),
      globalRulesProvider.overrideWith(_GlobalRules.new),
    ],
  );
  if (host) {
    await tester.tap(find.text('host'));
    await tester.pumpAndSettle();
  }
  return ProviderScope.containerOf(tester.element(find.byType(OverrideScreen)));
}

List<String> _values(FakeProfileEditRepo repo) => [
  for (final r in repo.overrideRules) r.value,
];

Future<void> _addRule(WidgetTester tester, String value, {String? to}) async {
  await tester.tap(find.text('Добавить правило'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), value);
  await tester.pumpAndSettle();
  if (to != null) await tester.tap(find.text(to));
  await tester.tap(find.text('Сохранить'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('says what an update keeps and what it replaces', (tester) async {
    await _pump(tester, repo: FakeProfileEditRepo());
    expect(find.text('Переопределение'), findsOneWidget);
    expect(find.text('Итог'), findsOneWidget);
    expect(find.text('Стандартный'), findsOneWidget);
    expect(find.text('Скрипт'), findsOneWidget);
    expect(
      find.text(
        'Ваши правила добавляются к профилю и проверяются раньше его правил. '
        'Сам профиль не меняется.',
      ),
      findsOneWidget,
    );
    expect(find.text('При обновлении по ссылке'), findsOneWidget);
    expect(find.text('Правила на этом экране'), findsOneWidget);
    expect(find.text('останутся'), findsNWidgets(2));
    expect(find.text('заменятся'), findsOneWidget);
    expect(find.text('СВОИ ПРАВИЛА'), findsOneWidget);
    expect(find.text('пока нет'), findsOneWidget);
    expect(find.text('Правила для всех профилей'), findsOneWidget);
  });

  testWidgets('a file profile has no update card', (tester) async {
    await _pump(tester, repo: FakeProfileEditRepo(), profile: _fileProfile);
    expect(find.text('При обновлении по ссылке'), findsNothing);
  });

  testWidgets('a new rule takes its type from the value', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(tester, repo: repo, profile: _fileProfile);
    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    expect(find.text('Новое правило'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'example.org');
    await tester.pumpAndSettle();
    expect(find.text('Домен и поддомены'), findsOneWidget);
    await tester.tap(find.text('Мимо VPN'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_values(repo), ['DOMAIN-SUFFIX,example.org,DIRECT']);
    expect(repo.applies, 1);
    expect(find.text('example.org'), findsOneWidget);
    expect(find.text('Домен и поддомены → Мимо VPN'), findsOneWidget);
  });

  testWidgets('«Через VPN» is stored as a target resolved at build time', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await _pump(tester, repo: repo, profile: _fileProfile);
    await _addRule(tester, '10.0.0.0/8');
    expect(_values(repo), ['IP-CIDR,10.0.0.0/8,@VPN']);
  });

  testWidgets('a rule the core refuses is not stored; the sheet says why', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo()
      ..overrideRefusal = 'rule-set not found: nope';
    await _pump(tester, repo: repo, profile: _fileProfile);
    await _addRule(tester, 'example.org');
    expect(repo.overrideRules, isEmpty);
    expect(repo.applies, 0);
    expect(
      find.text('Ядро не приняло: rule-set not found: nope'),
      findsOneWidget,
    );
    expect(find.text('Новое правило'), findsOneWidget);
  });

  testWidgets('a pasted URL becomes its host, also after a type change', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await _pump(tester, repo: repo, profile: _fileProfile);
    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://Example.org/path');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Домен и поддомены'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Домен'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мимо VPN'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_values(repo), ['DOMAIN,example.org,DIRECT']);
  });

  testWidgets('a value that does not fit its type is refused', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(tester, repo: repo, profile: _fileProfile);
    await _addRule(tester, '999.1.1.1/8');
    expect(find.text('Не подходит для этого типа'), findsOneWidget);
    expect(repo.overrideRules, isEmpty);
  });

  testWidgets('a composite rule is edited and kept whole', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      rules: const [
        Rule(id: 5, value: 'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT'),
      ],
    );
    await tester.tap(find.text('((NETWORK,UDP),(DST-PORT,443))'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мимо VPN'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_values(repo), ['AND,((NETWORK,UDP),(DST-PORT,443)),DIRECT']);
  });

  testWidgets('editing a SUB-RULE keeps its scenario', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      rules: const [Rule(id: 4, value: 'SUB-RULE,(NETWORK,udp),games')],
    );
    await tester.tap(find.text('(NETWORK,udp)'));
    await tester.pumpAndSettle();
    expect(find.text('Куда'), findsNothing);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(_values(repo), ['SUB-RULE,(NETWORK,udp),games']);
  });

  testWidgets('deleted rules come back at their places on undo', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      rules: const [
        Rule(id: 1, value: 'DOMAIN,a.example,REJECT'),
        Rule(id: 2, value: 'DOMAIN,b.example,DIRECT'),
        Rule(id: 3, value: 'DOMAIN,c.example,REJECT'),
      ],
    );
    await tester.tap(find.text('Выбрать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('a.example'));
    await tester.tap(find.text('c.example'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить (2)'));
    await tester.pumpAndSettle();
    expect(_values(repo), ['DOMAIN,b.example,DIRECT']);
    expect(find.text('Удалено 2 правила'), findsOneWidget);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(_values(repo), [
      'DOMAIN,a.example,REJECT',
      'DOMAIN,b.example,DIRECT',
      'DOMAIN,c.example,REJECT',
    ]);
  });

  testWidgets('undoing a move after leaving puts the rule back', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      host: true,
      rules: const [
        Rule(id: 1, value: 'DOMAIN,a.example,DIRECT'),
        Rule(id: 2, value: 'DOMAIN,a.example,REJECT'),
      ],
    );
    await tester.tap(findTooltip('Ещё: a.example').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выше'));
    await tester.pumpAndSettle();
    expect(_values(repo).first, 'DOMAIN,a.example,REJECT');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_values(repo).first, 'DOMAIN,a.example,DIRECT');
  });

  testWidgets('the mode switch is stored and applied', (tester) async {
    final repo = FakeProfileEditRepo();
    final container = await _pump(tester, repo: repo);
    await tester.tap(find.text('Скрипт'));
    await tester.pumpAndSettle();
    expect(
      container.read(profilesProvider).single.overwriteType,
      OverwriteType.script,
    );
    expect(repo.applies, 1);
    expect(find.text('Скриптов пока нет'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Управлять скриптами'), 200);
    expect(find.text('Управлять скриптами'), findsOneWidget);
  });

  testWidgets('rules for all profiles can be turned off for this profile', (
    tester,
  ) async {
    final repo = FakeProfileEditRepo();
    await pumpEditorScreen(
      tester,
      const GlobalRulesForProfileScreen(profileId: sampleProfileId),
      repo: repo,
      overrides: [
        globalRulesProvider.overrideWith(
          () => _GlobalRules([const Rule(id: 3, value: 'GEOIP,LAN,DIRECT')]),
        ),
        profileDisabledRuleIdsProvider.overrideWith2((_) => _Disabled()),
      ],
    );
    expect(find.text('Mobile.yaml · для этого профиля'), findsOneWidget);
    await tester.tap(find.text('GEOIP,LAN,DIRECT'));
    await tester.pumpAndSettle();
    expect(repo.disabledRules, {3});
    expect(repo.applies, 1);
  });

  testWidgets('a script the core refuses is not kept', (tester) async {
    final repo = FakeProfileEditRepo()..overrideRefusal = 'main: TypeError';
    final container = await _pump(
      tester,
      repo: repo,
      profile: _fileProfile.copyWith(overwriteType: OverwriteType.script),
      scripts: [Script(id: 8, label: 'broken', lastUpdateTime: DateTime(2026))],
    );
    await tester.tap(find.text('broken'));
    await tester.pumpAndSettle();
    expect(container.read(profilesProvider).single.scriptId, isNull);
    expect(find.text('Ядро не приняло: main: TypeError'), findsOneWidget);

    repo.overrideRefusal = null;
    await tester.tap(find.text('broken'));
    await tester.pumpAndSettle();
    expect(container.read(profilesProvider).single.scriptId, 8);
    expect(repo.applies, 1);
  });

  testWidgets('«Все» selects every rule for deletion', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      rules: const [
        Rule(id: 1, value: 'DOMAIN,a.example,REJECT'),
        Rule(id: 2, value: 'DOMAIN,b.example,DIRECT'),
      ],
    );
    await tester.tap(find.text('Выбрать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Все'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить (2)'));
    await tester.pumpAndSettle();
    expect(repo.overrideRules, isEmpty);
  });

  testWidgets(
    'a single-label suffix rule keeps working when its target changes',
    (tester) async {
      final repo = FakeProfileEditRepo();
      await _pump(
        tester,
        repo: repo,
        profile: _fileProfile,
        rules: const [Rule(id: 7, value: 'DOMAIN-SUFFIX,local,DIRECT')],
      );
      await tester.tap(find.text('local'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Блок'));
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Не подходит для этого типа'), findsNothing);
      expect(_values(repo), ['DOMAIN-SUFFIX,local,REJECT']);
    },
  );

  testWidgets('a regex with a {m,n} quantifier keeps working', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(
      tester,
      repo: repo,
      profile: _fileProfile,
      rules: const [
        Rule(id: 9, value: r'DOMAIN-REGEX,^a{1,3}\.example$,DIRECT'),
      ],
    );
    await tester.tap(find.text(r'^a{1,3}\.example$'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блок'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Не подходит для этого типа'), findsNothing);
    expect(_values(repo), [r'DOMAIN-REGEX,^a{1,3}\.example$,REJECT']);
  });

  group('an override the profile would not start with is not kept:', () {
    Map<dynamic, dynamic> loseGroup(Map<dynamic, dynamic> config) => {
      ...config,
      'proxy-groups': [
        for (final g in config['proxy-groups'] as List)
          {...g as Map, if (g['name'] == 'VPN') 'name': 'Renamed'},
      ],
    };
    const reason = 'Ядро не приняло: в профиле нет ничего с именем «VPN»';
    final good = Script(id: 1, label: 'good', lastUpdateTime: DateTime(2026));
    final bad = Script(id: 2, label: 'bad', lastUpdateTime: DateTime(2026));

    testWidgets('a script', (tester) async {
      final repo = FakeProfileEditRepo()
        ..overwriteType = OverwriteType.script
        ..script = good
        ..scriptResults[2] = loseGroup;
      final container = await _pump(
        tester,
        repo: repo,
        profile: _fileProfile.copyWith(
          overwriteType: OverwriteType.script,
          scriptId: 1,
        ),
        scripts: [good, bad],
      );
      await tester.tap(find.text('bad'));
      await tester.pumpAndSettle();
      expect(find.text(reason), findsOneWidget);
      expect(container.read(profilesProvider).single.scriptId, 1);
      expect(repo.applies, 0);
    });

    testWidgets('the mode', (tester) async {
      final repo = FakeProfileEditRepo()
        ..script = bad
        ..scriptResults[2] = loseGroup;
      final container = await _pump(
        tester,
        repo: repo,
        profile: _fileProfile.copyWith(scriptId: 2),
        scripts: [bad],
      );
      await tester.tap(find.text('Скрипт'));
      await tester.pumpAndSettle();
      expect(find.text(reason), findsOneWidget);
      expect(
        container.read(profilesProvider).single.overwriteType,
        OverwriteType.standard,
      );
      expect(repo.applies, 0);
    });

    for (final mode in OverwriteType.values) {
      testWidgets('but a broken script gives way to one that works '
          '(${mode.name})', (tester) async {
        final repo = FakeProfileEditRepo()
          ..overwriteType = mode
          ..script = bad
          ..scriptResults[2] = loseGroup;
        final container = await _pump(
          tester,
          repo: repo,
          profile: _fileProfile.copyWith(overwriteType: mode, scriptId: 2),
          scripts: [good, bad],
        );
        if (mode == OverwriteType.standard) {
          await tester.tap(find.text('Скрипт'));
          await tester.pumpAndSettle();
          expect(find.textContaining('режим ещё не включён'), findsOneWidget);
        }
        await tester.tap(find.text('good'));
        await tester.pumpAndSettle();
        final profile = container.read(profilesProvider).single;
        expect(profile.overwriteType, OverwriteType.script);
        expect(profile.scriptId, 1);
        expect(repo.applies, 1);
        expect(find.textContaining('режим ещё не включён'), findsNothing);
      });

      testWidgets('but «Стандартный» works over a broken script '
          '(${mode.name})', (tester) async {
        final repo = FakeProfileEditRepo()
          ..overwriteType = mode
          ..script = bad
          ..scriptResults[2] = loseGroup;
        final container = await _pump(
          tester,
          repo: repo,
          profile: _fileProfile.copyWith(overwriteType: mode, scriptId: 2),
          scripts: [good, bad],
        );
        if (mode == OverwriteType.standard) {
          await tester.tap(find.text('Скрипт'));
          await tester.pumpAndSettle();
        }
        expect(find.text('good'), findsOneWidget);
        await tester.tap(find.text('Стандартный'));
        await tester.pumpAndSettle();
        expect(find.text('good'), findsNothing);
        expect(
          container.read(profilesProvider).single.overwriteType,
          OverwriteType.standard,
        );
      });
    }

    testWidgets('a rule', (tester) async {
      const rule = Rule(id: 7, value: 'DOMAIN,a.example,Gone');
      final repo = FakeProfileEditRepo();
      await _pump(
        tester,
        repo: repo,
        profile: _fileProfile,
        rules: const [rule],
      );
      await tester.tap(find.text('a.example'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.textContaining('нет ничего с именем «Gone»'), findsOneWidget);
      expect(repo.overrideRules, [rule]);
      expect(repo.applies, 0);
    });

    testWidgets('a rule of every profile turned back on', (tester) async {
      final repo = FakeProfileEditRepo()..disabledRules.add(3);
      await pumpEditorScreen(
        tester,
        const GlobalRulesForProfileScreen(profileId: sampleProfileId),
        repo: repo,
        overrides: [
          globalRulesProvider.overrideWith(
            () => _GlobalRules([const Rule(id: 3, value: 'GEOIP,LAN,Gone')]),
          ),
          profileDisabledRuleIdsProvider.overrideWith2((_) => _Disabled([3])),
        ],
      );
      await tester.tap(find.text('GEOIP,LAN,Gone'));
      await tester.pumpAndSettle();
      expect(find.textContaining('нет ничего с именем «Gone»'), findsOneWidget);
      expect(repo.disabledRules, {3});
      expect(repo.applies, 0);
    });
  });

  test('a stored «Через VPN» reads as such, not as @VPN', () async {
    final l10n = await AppLocalizations.load(const Locale('ru'));
    expect(
      overrideRuleText(l10n, 'DOMAIN-SUFFIX,vpn.example,@VPN'),
      'DOMAIN-SUFFIX,vpn.example,Через VPN',
    );
    expect(
      overrideRuleText(l10n, 'DOMAIN,a.example,DIRECT'),
      'DOMAIN,a.example,DIRECT',
    );
  });

  test('every rule type of the override has a label of its own', () async {
    final l10n = await AppLocalizations.load(const Locale('ru'));
    final labels = [
      for (final a in RuleAction.addedRuleActions) ruleTypeLabel(l10n, a),
    ];
    expect(labels.toSet(), hasLength(labels.length));
    expect(ruleTypeLabel(l10n, RuleAction.IP_CIDR6), 'Диапазон IPv6');
    expect(ruleTypeLabel(l10n, RuleAction.OR), 'Любое условие');
  });
}
