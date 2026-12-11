import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/profile_update_errors.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/home/profile_actions.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';
import '../../finders.dart';

void main() {
  group('server sheet', () {
    testWidgets('the mode as cards and the top group with its picks', (
      tester,
    ) async {
      await pumpHome(tester, const HomeView(), overrides: homeOverrides());
      await tester.tap(find.text('qde-xhttp-2053'));
      await tester.pumpAndSettle();
      expect(find.text('Сервер'), findsOneWidget);
      expect(find.text('МАРШРУТ'), findsOneWidget);
      expect(find.text('По правилам'), findsOneWidget);
      expect(find.text('Как задано в профиле'), findsOneWidget);
      expect(find.text('Всё через прокси'), findsOneWidget);
      expect(find.text('Без прокси'), findsOneWidget);
      expect(find.text('Напрямую, туннель остаётся'), findsOneWidget);
      expect(find.text('ГРУППА VPN'), findsOneWidget);
      expect(find.text('Вручную'), findsOneWidget);
      expect(find.text('auto'), findsOneWidget);
      expect(find.text('Резерв · qde'), findsOneWidget);
      expect(find.text('Все серверы'), findsOneWidget);
    });

    testWidgets('a nested group opens inside the sheet and goes back', (
      tester,
    ) async {
      await pumpHome(tester, const HomeView(), overrides: homeOverrides());
      await tester.tap(find.text('qde-xhttp-2053'));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Открыть группу auto'));
      await tester.pumpAndSettle();
      expect(find.text('backup'), findsOneWidget);
      expect(find.text('Авто · qde-xhttp-2053'), findsOneWidget);
      await tester.tap(findTooltip('Назад'));
      await tester.pumpAndSettle();
      expect(find.text('МАРШРУТ'), findsOneWidget);
    });
  });

  testWidgets('without groups the mode switch is still reachable', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(groupList: const []),
    );
    expect(find.text('По правилам'), findsOneWidget);
    expect(text('нет групп для выбора'), findsOneWidget);
    await tester.tap(find.text('По правилам'));
    await tester.pumpAndSettle();
    expect(find.text('МАРШРУТ'), findsOneWidget);
    expect(find.text('Без прокси'), findsOneWidget);
  });

  group('server sheet groups', () {
    testWidgets('an auto group pins with a visible button and shows the pin', (
      tester,
    ) async {
      final pinned = mobile.copyWith(selectedMap: {'auto': 'backup'});
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(profiles: [pinned, blacklist]),
      );
      await tester.tap(find.text('qde-xhttp-2053'));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Открыть группу auto'));
      await tester.pumpAndSettle();
      expect(findTooltip('Закрепить'), findsWidgets);
      expect(findTooltip('Вернуть авто'), findsWidgets);
      expect(text('Закреплён backup'), findsOneWidget);
    });

    testWidgets('a group of hundreds of nodes builds only what shows', (
      tester,
    ) async {
      final big = [
        for (final g in groups)
          g.name == 'udp'
              ? g.copyWith(
                  all: [
                    for (var i = 0; i < 300; i++)
                      Proxy(name: 'node-$i', type: 'vless'),
                  ],
                )
              : g,
      ];
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(groupList: big),
      );
      await tester.tap(find.text('qde-xhttp-2053'));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Открыть группу udp'));
      await tester.pumpAndSettle();
      expect(find.text('node-0'), findsOneWidget);
      expect(find.text('node-299'), findsNothing);
      expect(find.byType(MemberRow).evaluate().length, lessThan(40));
    });
  });

  group('profiles sheet', () {
    Future<ProviderContainer> open(WidgetTester tester) async {
      final container = await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(),
      );
      container
          .read(profileUpdateErrorsProvider.notifier)
          .put(blacklist.id, 'HTTP 403');
      await tester.tap(text('Mobile.yaml'));
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('lists the profiles with details, errors and the active one', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Профили'), findsOneWidget);
      expect(findTooltip('Обновить все'), findsOneWidget);
      expect(find.text('Blacklist.yaml'), findsOneWidget);
      expect(text('10 групп · 24 узла'), findsNWidgets(2));
      expect(text('Обновлён 10 дней назад'), findsNWidgets(2));
      expect(find.text('Не обновился: HTTP 403'), findsOneWidget);
      expect(find.bySemanticsLabel('Активный'), findsOneWidget);
      expect(find.bySemanticsLabel('Перетащить'), findsWidgets);
      expect(find.text('Добавить профиль'), findsOneWidget);
    });

    testWidgets('the sheet meets the tap target guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('reordering works without the drag gesture too', (
      tester,
    ) async {
      await open(tester);
      bool hasAction(String label) => find
          .byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.customSemanticsActions?.keys.any(
                      (a) => a.label == label,
                    ) ??
                    false),
          )
          .evaluate()
          .isNotEmpty;
      expect(hasAction('Переместить ниже'), isTrue);
      expect(hasAction('Переместить выше'), isTrue);
    });

    testWidgets('the row menu is flat and deleting the active one asks', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(findTooltip('Действия с Mobile.yaml'));
      await tester.pumpAndSettle();
      for (final item in [
        'Изменить',
        'Обновить',
        'Скопировать ссылку',
        'YAML',
        'Экспорт',
        'Удалить',
      ]) {
        expect(find.text(item), findsOneWidget);
      }
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить Mobile.yaml?'), findsOneWidget);
      expect(
        find.text('Это активный профиль. Активным станет Blacklist.yaml.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить Mobile.yaml?'), findsNothing);
    });
  });

  group('add sheet', () {
    Future<void> open(WidgetTester tester, {String? clipboard}) async {
      await pumpHome(
        tester,
        const HomeView(),
        overrides: homeOverrides(),
        clipboard: clipboard,
      );
      await tester.tap(text('Mobile.yaml'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Добавить профиль'));
      await tester.pumpAndSettle();
    }

    testWidgets('the clipboard first, then the other ways', (tester) async {
      await open(
        tester,
        clipboard: 'vless://secret-id@host.example:443#qde-xhttp',
      );
      expect(find.text('Вставить из буфера'), findsOneWidget);
      expect(find.text('vless://…#qde-xhttp'), findsOneWidget);
      expect(find.text('Сканировать камерой'), findsOneWidget);
      expect(find.text('YAML-профиль с телефона'), findsOneWidget);
      expect(find.text('Ввести адрес подписки вручную'), findsOneWidget);
      expect(find.text('Пустой профиль'), findsOneWidget);
      expect(
        find.text('Буфер обмена читается, только когда открыто это окно.'),
        findsOneWidget,
      );
    });

    testWidgets('no clipboard card when it holds nothing to import', (
      tester,
    ) async {
      await open(tester, clipboard: 'just some words');
      expect(find.text('Вставить из буфера'), findsNothing);
    });

    testWidgets('a typed link is checked before it is added', (tester) async {
      await open(tester);
      await tester.tap(find.text('Ссылка'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'not a link');
      await tester.tap(find.text('Добавить'));
      await tester.pumpAndSettle();
      expect(
        find.text('Flint не нашёл здесь ссылку или профиль'),
        findsOneWidget,
      );
    });
  });

  group('profile actions', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.load(const Locale('ru'));
    });

    test('update all keeps each failure on its row and skips files', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final errors = container.read(profileUpdateErrorsProvider.notifier);
      errors.put(mobile.id, 'old');
      const file = Profile(id: 3, autoUpdateDuration: Duration.zero);
      final updated = <int>[];
      await updateProfiles(
        errors,
        [mobile, blacklist, file],
        update: (p) async {
          updated.add(p.id);
          if (p.id == blacklist.id) throw 'HTTP 403\nbody';
        },
      );
      expect(updated, [mobile.id, blacklist.id]);
      expect(container.read(profileUpdateErrorsProvider), {
        blacklist.id: 'HTTP 403',
      });
    });

    test('a row\'s failure clears once the whole update worked', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final errors = container.read(profileUpdateErrorsProvider.notifier)
        ..put(mobile.id, 'Ошибка сети')
        ..put(blacklist.id, 'HTTP 403');
      // From the editor, say: written and taken by the core.
      expect(
        await clearedOnSuccess(errors, mobile.id, () async => null),
        isNull,
      );
      // Refused by the core when applied, and put back: the row says so.
      expect(
        await clearedOnSuccess(
          errors,
          blacklist.id,
          () async => 'refused\nbody',
        ),
        'refused\nbody',
      );
      expect(container.read(profileUpdateErrorsProvider), {
        blacklist.id: 'refused',
      });
      // A new link that does not work leaves the profile, and its row, as it was.
      await clearedOnSuccess(
        errors,
        blacklist.id,
        () async => 'bad link',
        newLink: true,
      );
      expect(container.read(profileUpdateErrorsProvider), {
        blacklist.id: 'refused',
      });
    });

    test('details: counts, quota, when updated', () {
      final now = DateTime(2026, 12, 8);
      final profile = mobile.copyWith(
        lastUpdateDate: now.subtract(const Duration(days: 2)),
        subscriptionInfo: const SubscriptionInfo(
          download: 1024 * 1024 * 1024,
          total: 10 * 1024 * 1024 * 1024,
        ),
      );
      final lines = profileDetails(
        l10n,
        profile,
        stats: (groups: 1, nodes: 3, providers: 0),
        now: now,
      );
      expect(lines.first, '1 группа · 3 узла');
      expect(lines[1], contains('из'));
      expect(lines.last, 'Обновлён 2 дня назад');
    });
  });
}
