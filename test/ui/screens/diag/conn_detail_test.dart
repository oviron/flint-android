import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/conn_detail.dart';
import 'package:flint/ui/screens/diag/diag_source.dart';
import 'package:flint/ui/screens/diag/resources_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';

const _profile = Profile(
  id: 1,
  label: 'Mobile.yaml',
  autoUpdateDuration: Duration.zero,
);

void main() {
  late FakeDiagSource source;

  setUp(() => source = FakeDiagSource());

  Future<void> pumpDetail(
    WidgetTester tester,
    TrackerInfo info, {
    bool active = true,
    Profile? profile = _profile,
    Mode mode = Mode.rule,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 1200 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        diagSourceProvider.overrideWithValue(source),
        currentProfileProvider.overrideWithValue(profile),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile?.id),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => ClashConfig(mode: mode),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      diagHost(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        DiagConnectionView(info: info, active: active),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        container,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the title is the address, not «Детали {}»', (tester) async {
    // Started today whatever the hour: «4 minutes ago» is yesterday just
    // after midnight.
    final now = DateTime.now();
    await pumpDetail(
      tester,
      tracker(
        'a',
        upload: 1638,
        download: 5018,
        start: DateTime(now.year, now.month, now.day),
      ),
    );

    expect(find.text('178.217.98.148:853'), findsOneWidget);
    expect(find.textContaining('Детали'), findsNothing);
    expect(find.textContaining('{'), findsNothing);
    expect(find.textContaining('tcp · начато сегодня в '), findsOneWidget);
    expect(find.text('Куда идёт'), findsOneWidget);
    expect(find.text('Цепочка'), findsOneWidget);
    expect(find.text('DIRECT'), findsOneWidget);
    expect(find.text('не определено'), findsOneWidget);
    expect(find.text('↑ 1,6 КБ · ↓ 4,9 КБ'), findsOneWidget);
    expect(find.text('ЭТОТ АДРЕС'), findsOneWidget);
    expect(
      find.text(
        'Добавит правило «178.217.98.148/32» в Mobile.yaml '
        'и применит сразу. Можно отменить.',
      ),
      findsOneWidget,
    );
    expect(find.text('Закрыть соединение'), findsOneWidget);
  });

  testWidgets('a route for the address goes first and can be undone', (
    tester,
  ) async {
    const app = TypedRule(
      action: RuleAction.PROCESS_NAME,
      value: 'com.example',
      target: 'Work',
    );
    source = FakeDiagSource(rules: const [app]);
    await pumpDetail(tester, tracker('a'));

    await tester.tap(find.text('Через VPN'));
    await tester.pumpAndSettle();
    expect(source.writes, 1);
    expect(source.rules.map((r) => r.serialize()), [
      'IP-CIDR,178.217.98.148/32,Proxy,no-resolve',
      'PROCESS-NAME,com.example,Work',
    ]);
    expect(find.text('Правило добавлено: 178.217.98.148/32'), findsOneWidget);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(source.writes, 2);
    expect(source.rules, const [app]);
  });

  testWidgets('another target replaces the line added before', (tester) async {
    await pumpDetail(tester, tracker('a'));
    await tester.tap(find.text('Через VPN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.rules.map((r) => r.serialize()), [
      'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
    ]);
  });

  testWidgets('undo still works after leaving the connection', (tester) async {
    await pumpDetail(tester, tracker('a'));
    await tester.tap(find.text('Мимо VPN').last);
    await tester.pumpAndSettle();
    expect(source.rules, hasLength(1));

    Navigator.of(tester.element(find.byType(DiagConnectionView))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(DiagConnectionView), findsNothing);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(source.rules, isEmpty);
  });

  testWidgets('a block after a bypass from an earlier visit replaces it, '
      'and undo brings the bypass back', (tester) async {
    const bypass = TypedRule(
      action: RuleAction.IP_CIDR,
      value: '178.217.98.148/32',
      target: 'DIRECT',
      noResolve: true,
    );
    source = FakeDiagSource(rules: const [bypass]);
    await pumpDetail(tester, tracker('a'));

    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.rules.map((r) => r.serialize()), [
      'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
    ]);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(source.rules, const [bypass]);
  });

  testWidgets('a rule an Override rule would hide is not added', (
    tester,
  ) async {
    source = FakeDiagSource(
      overrides: const ['DOMAIN-SUFFIX,example.com,DIRECT'],
    );
    await pumpDetail(tester, tracker('a', host: 'example.com'));

    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.writes, 0);
    expect(
      find.text(
        'Не сработает: раньше стоит правило «DOMAIN-SUFFIX,example.com,DIRECT». '
        'Измените или уберите его в профиле или в Переопределении.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the VPN server itself is never sent into the VPN or blocked', (
    tester,
  ) async {
    source = FakeDiagSource(servers: const {'178.217.98.148'});
    await pumpDetail(tester, tracker('a'));

    await tester.tap(find.text('Через VPN'));
    await tester.pumpAndSettle();
    expect(source.writes, 0);
    expect(
      find.text('Это адрес сервера VPN: такое правило оборвёт подключение.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Мимо VPN').last);
    await tester.pumpAndSettle();
    expect(source.writes, 1);
  });

  testWidgets('a profile the core would not run is reported once', (
    tester,
  ) async {
    source = FakeDiagSource(
      writeError: 'профиль с этой правкой не запустился, работает прежний',
    );
    await pumpDetail(tester, tracker('a'));
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ядро не приняло правило: '
        'профиль с этой правкой не запустился, работает прежний',
      ),
      findsOneWidget,
    );
  });

  for (final (mode, note) in [
    (
      Mode.global,
      'В режиме «Всё через прокси» правила профиля не действуют. '
          'Правило для адреса можно добавить в режиме «По правилам».',
    ),
    (
      Mode.direct,
      'В режиме «Без прокси» правила профиля не действуют. '
          'Правило для адреса можно добавить в режиме «По правилам».',
    ),
  ]) {
    testWidgets('in ${mode.name} mode the address actions say they would not '
        'apply', (tester) async {
      await pumpDetail(tester, tracker('a'), mode: mode);
      expect(find.text(note), findsOneWidget);
      await tester.tap(find.text('Блок'));
      await tester.pumpAndSettle();
      expect(source.writes, 0);
      expect(find.textContaining('Правило добавлено'), findsNothing);
    });
  }

  testWidgets('the core\'s own connection offers no rule for its address', (
    tester,
  ) async {
    final own = tracker(
      'a',
      ip: '9.9.9.9',
      port: '443',
    ).copyWith(rule: 'InType', rulePayload: 'INNER');
    await pumpDetail(tester, own);
    expect(find.textContaining('соединение самого ядра'), findsOneWidget);
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.writes, 0);
  });

  testWidgets('a rule saved behind one that cannot be judged says so', (
    tester,
  ) async {
    source = FakeDiagSource(overrides: const ['GEOIP,NL,DIRECT']);
    await pumpDetail(tester, tracker('a', host: 'example.com'));
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.writes, 1);
    expect(
      find.text(
        'Правило сохранено, но раньше стоит «GEOIP,NL,DIRECT»: '
        'оно может перехватить этот адрес.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a subscription keeps the rule in its Override, '
      'not in the file an update replaces', (tester) async {
    const sub = Profile(
      id: 1,
      label: 'Mobile.yaml',
      url: 'https://sub.example/flint',
      autoUpdateDuration: Duration.zero,
    );
    source = FakeDiagSource(overrides: const ['GEOIP,RU,DIRECT']);
    await pumpDetail(tester, tracker('a', host: 'example.com'), profile: sub);
    expect(
      find.text(
        'Добавит правило «example.com» в Переопределение профиля '
        'Mobile.yaml: оно переживёт обновление подписки. '
        'Применится сразу, можно отменить.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.writes, 0);
    expect(source.overrideRules.map((r) => r.value), [
      'DOMAIN,example.com,REJECT',
      'GEOIP,RU,DIRECT',
    ]);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(source.overrideRules.map((r) => r.value), ['GEOIP,RU,DIRECT']);
  });

  testWidgets('«Через VPN» in an Override is stored as @VPN', (tester) async {
    const sub = Profile(
      id: 1,
      label: 'Mobile.yaml',
      url: 'https://sub.example/flint',
      autoUpdateDuration: Duration.zero,
    );
    await pumpDetail(tester, tracker('a', host: 'example.com'), profile: sub);
    await tester.tap(find.text('Через VPN'));
    await tester.pumpAndSettle();
    expect(source.overrideRules.map((r) => r.value), [
      'DOMAIN,example.com,@VPN',
    ]);
    expect(find.text('Правило добавлено: example.com'), findsOneWidget);
  });

  testWidgets('a subscription run through a script keeps the rule in its '
      'file, where the script sees it', (tester) async {
    const scripted = Profile(
      id: 1,
      label: 'Mobile.yaml',
      url: 'https://sub.example/flint',
      overwriteType: OverwriteType.script,
      autoUpdateDuration: Duration.zero,
    );
    await pumpDetail(
      tester,
      tracker('a', host: 'example.com'),
      profile: scripted,
    );
    // Said before the tap and after it: the rule lasts until an update.
    expect(
      find.text(
        'Добавит правило «example.com» в файл профиля Mobile.yaml и '
        'применит сразу. Профиль собирается скриптом, поэтому правило '
        'продержится до следующего обновления подписки. Можно отменить.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.overrideWrites, 0);
    expect(source.rules.map((r) => r.serialize()), [
      'DOMAIN,example.com,REJECT',
    ]);
    expect(
      find.text(
        'Правило добавлено до следующего обновления подписки: example.com',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a rule a script leaves out is reported, not confirmed', (
    tester,
  ) async {
    source = _ScriptedSource();
    await pumpDetail(tester, tracker('a'));
    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(source.writes, 0);
    expect(
      find.text(
        'Правило не попало в конфиг ядра: '
        'скрипт переопределения профиля его убирает.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a rule the core refuses is reported and not kept', (
    tester,
  ) async {
    source = FakeDiagSource(writeError: 'bad rule');
    await pumpDetail(tester, tracker('a', host: 'example.com'));

    await tester.tap(find.text('Блок'));
    await tester.pumpAndSettle();
    expect(find.text('Ядро не приняло правило: bad rule'), findsOneWidget);
    expect(source.writes, 0);
  });

  testWidgets('without an active profile it says why no rule is added', (
    tester,
  ) async {
    await pumpDetail(tester, tracker('a'), profile: null);

    expect(
      find.text('Нет активного профиля: правило некуда добавить.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Мимо VPN').last);
    await tester.pumpAndSettle();
    expect(source.writes, 0);
  });

  testWidgets('an unknown app explains why its route is unavailable', (
    tester,
  ) async {
    await pumpDetail(tester, tracker('a'));
    expect(find.text('Маршрут приложения'), findsOneWidget);
    expect(
      find.text(
        'Приложение не определено: поиск процесса включён, '
        'только когда его требуют правила',
      ),
      findsOneWidget,
    );
    // It opens nothing, so it has no chevron.
    final row = find.widgetWithText(IskraRow, 'Маршрут приложения');
    expect(tester.widget<IskraRow>(row).trailing, isNull);
  });

  testWidgets('the core\'s own connection has no app route to open', (
    tester,
  ) async {
    final own = tracker('a', process: 'mihomo');
    await pumpDetail(
      tester,
      own.copyWith(metadata: own.metadata.copyWith(type: 'Inner')),
    );
    expect(find.text('mihomo'), findsOneWidget);
    expect(find.text('Маршрут приложения'), findsNothing);
    expect(source.openedApps, isEmpty);
  });

  testWidgets('a known app names it under its route', (tester) async {
    await pumpDetail(tester, tracker('a', process: 'org.telegram.messenger'));
    expect(find.text('org.telegram.messenger'), findsNWidgets(2));
    expect(find.text('не определено'), findsNothing);

    await tester.tap(find.text('Маршрут приложения'));
    await tester.pumpAndSettle();
    expect(source.openedApps, [(1, 'org.telegram.messenger')]);
  });

  testWidgets('closing the connection closes it in the core and goes back', (
    tester,
  ) async {
    await pumpDetail(tester, tracker('a'));
    await tester.tap(find.text('Закрыть соединение'));
    await tester.pumpAndSettle();
    expect(source.closed, ['a']);
    expect(find.byType(DiagConnectionView), findsNothing);
    expect(find.text('Соединение закрыто'), findsOneWidget);
  });

  testWidgets('a connection from History cannot be closed', (tester) async {
    await pumpDetail(tester, tracker('a'), active: false);
    expect(find.text('Закрыть соединение'), findsNothing);
  });

  group('resources', () {
    Future<void> pumpResources(WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [diagSourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(diagHost(const DiagResourcesView(), container));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the counters in Russian units', (tester) async {
      source = FakeDiagSource(
        stats: const HealthStats(
          cpuUserMs: (27 * 60 + 23) * 1000,
          cpuSystemMs: (10 * 60 + 56) * 1000,
          realtimeBatteryMs: (15 * 60 + 58) * 60 * 1000,
          wifiRxBytes: 8 * 1024 * 1024 * 1024,
          wifiTxBytes: 5 * 1024 * 1024 * 1024,
        ),
      );
      await pumpResources(tester);

      expect(find.text('Расход ресурсов'), findsOneWidget);
      expect(find.text('С ЗАГРУЗКИ УСТРОЙСТВА'), findsOneWidget);
      expect(find.text('Время процессора'), findsOneWidget);
      // Each duration stays on one line; only « + » may wrap.
      expect(
        find.text('27\u00a0мин\u00a023\u00a0с + 10\u00a0мин\u00a056\u00a0с'),
        findsOneWidget,
      );
      expect(find.text('38 мин 19 с'), findsOneWidget);
      expect(find.text('0 с'), findsOneWidget);
      expect(find.text('↓ 8 ГБ\n↑ 5 ГБ'), findsOneWidget);
      expect(find.text('15 ч 58 мин'), findsOneWidget);
      expect(find.text('Почему VPN почти не виден в батарее'), findsOneWidget);
    });

    testWidgets('says so when the system gives no numbers', (tester) async {
      await pumpResources(tester);
      expect(
        find.text('Система не вернула данные о расходе для этого приложения.'),
        findsOneWidget,
      );
    });
  });
}

/// A profile whose override script drops every rule it did not write.
class _ScriptedSource extends FakeDiagSource {
  @override
  Future<({String? error, Future<String?> Function()? undo})> editRules(
    int profileId,
    List<RoutingRule>? Function(List<RoutingRule> rules) edit, {
    CoreRulesCheck? check,
  }) async {
    final next = edit(rules);
    if (next == null) return (error: null, undo: null);
    final refusal = check?.call(['MATCH,Proxy'], 'Proxy');
    if (refusal != null) return (error: refusal, undo: null);
    return (error: null, undo: write(next));
  }
}
