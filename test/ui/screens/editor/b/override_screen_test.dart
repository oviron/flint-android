import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/ui/screens/editor/b/override_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// The profile's own rules without the database.
class _Rules extends ProfileAddedRules {
  final List<Rule> initial;

  _Rules(this.initial);

  @override
  Stream<List<Rule>> build(int profileId) => Stream.value(initial);

  @override
  void put(Rule rule) => value = value.copyAndPut(rule);

  @override
  void delAll(Iterable<int> ruleIds) =>
      value = [...value.where((r) => !ruleIds.contains(r.id))];
}

class _Scripts extends Scripts {
  @override
  Stream<List<Script>> build() => Stream.value(const []);
}

class _GlobalRules extends GlobalRules {
  final List<Rule> initial;

  _GlobalRules([this.initial = const []]);

  @override
  Stream<List<Rule>> build() => Stream.value(initial);
}

class _Disabled extends ProfileDisabledRuleIds {
  @override
  Stream<List<int>> build(int profileId) => Stream.value(const []);

  @override
  void put(int ruleId) => value = [...value, ruleId];

  @override
  void del(int ruleId) => value = [...value.where((id) => id != ruleId)];
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required FakeProfileEditRepo repo,
  List<Rule> rules = const [],
  Profile? profile,
}) async {
  await pumpEditorScreen(
    tester,
    const OverrideScreen(profileId: sampleProfileId),
    repo: repo,
    profiles: [profile ?? sampleProfileRow],
    overrides: [
      profileAddedRulesProvider.overrideWith(() => _Rules(rules)),
      scriptsProvider.overrideWith(_Scripts.new),
      globalRulesProvider.overrideWith(_GlobalRules.new),
    ],
  );
  return ProviderScope.containerOf(tester.element(find.byType(OverrideScreen)));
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
    await _pump(
      tester,
      repo: FakeProfileEditRepo(),
      profile: sampleProfileRow.copyWith(url: ''),
    );
    expect(find.text('При обновлении по ссылке'), findsNothing);
  });

  testWidgets('a new rule takes its type from the value and goes via VPN', (
    tester,
  ) async {
    final container = await _pump(tester, repo: FakeProfileEditRepo());
    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    expect(find.text('Новое правило'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'example.org');
    await tester.pumpAndSettle();
    expect(find.text('Суффикс домена'), findsOneWidget);
    await tester.tap(find.text('Мимо VPN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final rules = container
        .read(profileAddedRulesProvider(sampleProfileId))
        .value!;
    expect(rules.single.value, 'DOMAIN-SUFFIX,example.org,DIRECT');
    expect(find.text('example.org'), findsOneWidget);
    expect(find.text('Суффикс домена → Мимо VPN'), findsOneWidget);
  });

  testWidgets('«Через VPN» is stored as a target resolved at build time', (
    tester,
  ) async {
    final container = await _pump(tester, repo: FakeProfileEditRepo());
    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '10.0.0.0/8');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final rules = container
        .read(profileAddedRulesProvider(sampleProfileId))
        .value!;
    expect(rules.single.value, 'IP-CIDR,10.0.0.0/8,@VPN');
  });

  testWidgets('deleting a rule applies at once with undo', (tester) async {
    final container = await _pump(
      tester,
      repo: FakeProfileEditRepo(),
      rules: [const Rule(id: 1, value: 'DOMAIN,ads.example,REJECT')],
    );
    expect(find.text('ads.example'), findsOneWidget);
    await tester.tap(find.byTooltip('Ещё: ads.example'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      container.read(profileAddedRulesProvider(sampleProfileId)).value,
      isEmpty,
    );
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(find.text('ads.example'), findsOneWidget);
  });

  testWidgets('the mode switch is stored on the profile', (tester) async {
    final container = await _pump(tester, repo: FakeProfileEditRepo());
    await tester.tap(find.text('Скрипт'));
    await tester.pumpAndSettle();
    expect(
      container.read(profilesProvider).single.overwriteType,
      OverwriteType.script,
    );
    expect(find.text('Скриптов пока нет'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Управлять скриптами'), 200);
    expect(find.text('Управлять скриптами'), findsOneWidget);
  });

  testWidgets('a change applies at once, not on leaving', (tester) async {
    final repo = FakeProfileEditRepo();
    await _pump(tester, repo: repo);
    await tester.tap(find.text('Скрипт'));
    await tester.pumpAndSettle();
    expect(repo.reapplies, 1);
    await tester.pumpWidget(const SizedBox());
    expect(repo.reapplies, 1);
  });

  testWidgets('a pasted URL becomes its host; a bad value is refused', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      repo: FakeProfileEditRepo(),
      profile: sampleProfileRow.copyWith(url: ''),
    );
    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://Example.org/path');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мимо VPN'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(profileAddedRulesProvider(sampleProfileId))
          .value!
          .single
          .value,
      'DOMAIN-SUFFIX,example.org,DIRECT',
    );

    await tester.tap(find.text('Добавить правило'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '999.1.1.1/8');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Не подходит для этого типа'), findsOneWidget);
  });

  testWidgets('editing a SUB-RULE keeps its scenario', (tester) async {
    final container = await _pump(
      tester,
      repo: FakeProfileEditRepo(),
      profile: sampleProfileRow.copyWith(url: ''),
      rules: [const Rule(id: 4, value: 'SUB-RULE,(NETWORK,udp),games')],
    );
    await tester.tap(find.text('(NETWORK,udp)'));
    await tester.pumpAndSettle();
    expect(find.text('Куда'), findsNothing);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(profileAddedRulesProvider(sampleProfileId))
          .value!
          .single
          .value,
      'SUB-RULE,(NETWORK,udp),games',
    );
  });

  testWidgets('several rules are deleted at once and come back on undo', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      repo: FakeProfileEditRepo(),
      profile: sampleProfileRow.copyWith(url: ''),
      rules: const [
        Rule(id: 1, value: 'DOMAIN,a.example,REJECT'),
        Rule(id: 2, value: 'DOMAIN,b.example,REJECT'),
        Rule(id: 3, value: 'DOMAIN,c.example,DIRECT'),
      ],
    );
    await tester.tap(find.text('Выбрать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('a.example'));
    await tester.tap(find.text('b.example'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить (2)'));
    await tester.pumpAndSettle();
    List<String> values() => [
      for (final r
          in container.read(profileAddedRulesProvider(sampleProfileId)).value!)
        r.value,
    ];
    expect(values(), ['DOMAIN,c.example,DIRECT']);
    expect(find.text('Удалено 2 правила'), findsOneWidget);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(values(), hasLength(3));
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
        profileDisabledRuleIdsProvider.overrideWith(_Disabled.new),
      ],
    );
    expect(find.text('Mobile.yaml · для этого профиля'), findsOneWidget);
    await tester.tap(find.text('GEOIP,LAN,DIRECT'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GlobalRulesForProfileScreen)),
    );
    expect(
      container.read(profileDisabledRuleIdsProvider(sampleProfileId)).value,
      [3],
    );
    expect(repo.reapplies, 1);
  });
}
