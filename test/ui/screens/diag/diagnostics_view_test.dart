import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/ip_quality.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diag_source.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:flint/ui/screens/diag/ip_quality_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';
import '../../finders.dart';

void main() {
  late FakeDiagSource source;

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool isStart = true,
    List<TrackerInfo> history = const [],
    List<Log> logs = const [],
    DiagSegment segment = DiagSegment.connections,
    List<CancelToken?>? qualityTokens,
    bool logsOn = false,
    Mode mode = Mode.rule,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        diagSourceProvider.overrideWithValue(source),
        isStartProvider.overrideWithValue(isStart),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => ClashConfig(mode: mode),
        ),
        localIpProvider.overrideWithBuild((_, _) => '192.168.1.114'),
        requestsProvider.overrideWithBuild(
          (_, _) => FixedList(maxLength, list: [...history]),
        ),
        logsProvider.overrideWithBuild(
          (_, _) => FixedList(maxLength, list: [...logs]),
        ),
        if (qualityTokens != null)
          ipQualityLookupProvider.overrideWithValue((
            ip, {
            CancelToken? cancelToken,
          }) {
            qualityTokens.add(cancelToken);
            return Completer<IpQualityReport>().future;
          }),
      ],
    );
    addTearDown(container.dispose);
    if (logsOn) {
      container
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(inAppLogsEnabled: true));
    }
    await tester.pumpWidget(
      diagHost(DiagnosticsView(initialSegment: segment), container),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Finder segment(String label) => find.descendant(
    of: find.byType(IskraSegmented<DiagSegment>),
    matching: find.text(label),
  );

  setUp(() {
    source = FakeDiagSource(
      active: [
        tracker('a'),
        tracker('b', ip: '94.140.14.14', port: '443'),
        tracker('c', ip: '9.9.9.9', port: '443'),
      ],
    );
  });

  testWidgets('the check and the open connections, as on the design', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Проверка'), findsOneWidget);
    expect(find.text('только что'), findsOneWidget);
    expect(find.text('Интернет через VPN'), findsOneWidget);
    expect(find.text('🇳🇱 45.142.164.71'), findsOneWidget);
    expect(find.text('отвечает'), findsOneWidget);
    expect(find.text('Качество IP'), findsOneWidget);
    expect(find.text('открыть'), findsOneWidget);
    for (final label in ['Соединения', 'История', 'DNS', 'Логи']) {
      expect(segment(label), findsOneWidget);
    }
    expect(find.text('3 АКТИВНЫХ'), findsOneWidget);
    expect(find.text('178.217.98.148:853'), findsOneWidget);
    expect(find.text('Мимо VPN'), findsNWidgets(3));
    expect(find.text('Перезапустить ядро'), findsOneWidget);
    expect(find.text('Расход ресурсов'), findsOneWidget);
    expect(
      find.text('Память 497,9 МБ · Локальный IP 192.168.1.114'),
      findsOneWidget,
    );

    await tester.tap(find.text('Закрыть все'));
    await tester.pumpAndSettle();
    expect(source.closedAll, 1);
    expect(find.text('Активных соединений нет'), findsOneWidget);
  });

  testWidgets('«Закрыть все» under a search closes only what is shown', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '9.9.9.9');
    await tester.pumpAndSettle();
    expect(find.text('1 АКТИВНОЕ'), findsOneWidget);

    await tester.tap(find.text('Закрыть все'));
    await tester.pumpAndSettle();
    expect(source.closed, ['c']);
    expect(source.closedAll, 0);
  });

  testWidgets('a country already known shows with the row', (tester) async {
    source.cached['94.140.14.14'] = const IpInfo(
      ip: '94.140.14.14',
      countryCode: 'CY',
    );
    await pump(tester);
    expect(find.textContaining('🇨🇾 tcp'), findsOneWidget);
  });

  testWidgets('memory is read only where it is shown', (tester) async {
    await pump(tester, segment: DiagSegment.dns);
    await tester.pump(const Duration(seconds: 3));
    expect(source.memoryReads, 0);
    await tester.tap(segment('Соединения'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(source.memoryReads, greaterThan(0));
  });

  testWidgets('in «Без прокси» the check does not claim the VPN', (
    tester,
  ) async {
    source = FakeDiagSource(probeRoute: CheckRoute.direct);
    await pump(tester, mode: Mode.direct);
    expect(find.text('Интернет без прокси'), findsOneWidget);
    expect(find.text('Интернет через VPN'), findsNothing);
    // What the mode asked for: no warning.
    final card = tester.widget<CheckListCard>(find.byType(CheckListCard));
    expect(card.items.first.state, CheckState.ok);
  });

  testWidgets('without the tunnel a proxied answer is said to be through '
      'the proxy, not the VPN', (tester) async {
    source = FakeDiagSource(probeRoute: CheckRoute.none);
    await pump(tester);
    expect(find.text('Интернет через прокси'), findsOneWidget);
    expect(find.text('Интернет через VPN'), findsNothing);
    final card = tester.widget<CheckListCard>(find.byType(CheckListCard));
    expect(card.items.first.state, CheckState.ok);
  });

  testWidgets(
    'an answer whose route was not confirmed is not called «через VPN»',
    (tester) async {
      source = FakeDiagSource(probeRoute: CheckRoute.unconfirmed);
      await pump(tester);
      expect(find.text('Интернет, маршрут не определён'), findsOneWidget);
      expect(find.text('Интернет через VPN'), findsNothing);
    },
  );

  testWidgets('History offers a way back to its newest entries', (
    tester,
  ) async {
    await pump(
      tester,
      segment: DiagSegment.history,
      history: [
        for (var i = 0; i < 80; i++)
          tracker('h$i', start: DateTime(2026, 12, 9, 10, 0, i)),
      ],
    );
    expect(find.text('К новым записям'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(find.text('К новым записям'), findsOneWidget);

    await tester.tap(find.text('К новым записям'));
    await tester.pumpAndSettle();
    expect(find.text('К новым записям'), findsNothing);
    expect(find.text('Проверка'), findsOneWidget);
  });

  testWidgets('with the VPN off nothing is checked and History is offered', (
    tester,
  ) async {
    source = FakeDiagSource();
    await pump(tester, isStart: false);

    expect(find.text('VPN выключен'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('Качество IP'), findsNothing);
    expect(find.text('Активных соединений нет'), findsOneWidget);
    expect(
      find.text('VPN выключен. Закрытые соединения хранятся в Истории.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Открыть историю'));
    await tester.pumpAndSettle();
    expect(find.text('История пуста'), findsOneWidget);
  });

  testWidgets('restarting the core asks first', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Перезапустить ядро'));
    await tester.pumpAndSettle();
    expect(find.text('Перезапустить ядро?'), findsOneWidget);
    expect(
      find.text('Соединения оборвутся, Flint подключится снова.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(source.restarts, 0);

    await tester.tap(find.text('Перезапустить ядро'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Перезапустить'));
    await tester.pumpAndSettle();
    expect(source.restarts, 1);
  });

  testWidgets('the app filter shows only once an app is known', (tester) async {
    await pump(tester);
    expect(findTooltip('Фильтр: приложение'), findsNothing);

    source.active = [...source.active, tracker('d', process: 'com.example')];
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(findTooltip('Фильтр: приложение'), findsOneWidget);

    await tester.tap(findTooltip('Фильтр: приложение'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('com.example').last);
    await tester.pumpAndSettle();
    expect(find.text('1 АКТИВНОЕ'), findsOneWidget);
  });

  testWidgets('History lists what the core handled and clears it', (
    tester,
  ) async {
    await pump(
      tester,
      history: [
        tracker('h1'),
        tracker('h2', host: 'example.com'),
      ],
      segment: DiagSegment.history,
    );

    expect(find.text('2 В ИСТОРИИ'), findsOneWidget);
    expect(find.text('example.com:853'), findsOneWidget);

    // Closed connections carry no speed, so it is not offered as an order.
    await tester.tap(findTooltip('Сортировка: По времени'));
    await tester.pumpAndSettle();
    expect(find.text('По трафику'), findsOneWidget);
    expect(find.text('По скорости'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Очистить'));
    await tester.pumpAndSettle();
    expect(find.text('История пуста'), findsOneWidget);
  });

  testWidgets('DNS marks fake-ip answers and clears the log', (tester) async {
    final time = DateTime(2026, 12, 8, 2, 21, 18);
    source.dns = [
      DnsQuery(
        domain: 'j.sni.global.fastly.net',
        type: 'A',
        answers: const ['198.18.0.14'],
        rcode: 'NOERROR',
        time: time,
      ),
      DnsQuery(
        domain: 'j.sni.global.fastly.net',
        type: 'AAAA',
        rcode: 'NOERROR',
        delay: 12,
        time: time,
      ),
    ];
    await pump(tester);
    await tester.tap(segment('DNS'));
    await tester.pumpAndSettle();

    expect(find.text('j.sni.global.fastly.net'), findsNWidgets(2));
    expect(find.text('198.18.0.14 · fake-ip'), findsOneWidget);
    expect(find.text('адреса нет (NOERROR) · 12 мс'), findsOneWidget);
    expect(find.text('AAAA'), findsOneWidget);
    expect(
      find.text(
        '198.18.x.x — подставные адреса режима fake-ip, '
        'настоящий адрес узнаёт сервер.',
      ),
      findsOneWidget,
    );

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.longPress(find.text('198.18.0.14 · fake-ip'));
    await tester.pumpAndSettle();
    expect(copied, 'j.sni.global.fastly.net 198.18.0.14');
    await tester.longPress(find.text('адреса нет (NOERROR) · 12 мс'));
    await tester.pumpAndSettle();
    expect(copied, 'j.sni.global.fastly.net адреса нет (NOERROR)');
    expect(find.text('Копирование успешно'), findsOneWidget);

    await tester.tap(findTooltip('Очистить журнал DNS'));
    await tester.pumpAndSettle();
    expect(source.dnsCleared, 1);
    expect(find.text('DNS-запросов нет'), findsOneWidget);
  });

  testWidgets('a screen reader is told a DNS answer copies on long press', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    source.dns = [
      DnsQuery(
        domain: 'example.com',
        type: 'A',
        answers: const ['192.0.2.1'],
        rcode: 'NOERROR',
        time: DateTime(2026, 12, 8),
      ),
    ];
    await pump(tester);
    await tester.tap(segment('DNS'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('example.com')),
      isSemantics(hasLongPressAction: true, onLongPressHint: 'Копировать'),
    );
    semantics.dispose();
  });

  testWidgets('logs off explains why and turns logging on', (tester) async {
    final container = await pump(
      tester,
      segment: DiagSegment.logs,
      logs: [Log.app('dns: resolved example.com')],
    );

    expect(find.text('Запись логов выключена'), findsOneWidget);
    expect(find.text('Логирование'), findsOneWidget);
    await tester.tap(find.text('Включить'));
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).inAppLogsEnabled, isTrue);
    expect(find.text('dns: resolved example.com'), findsOneWidget);

    await tester.tap(findTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Экспорт debug.log'));
    await tester.pumpAndSettle();
    expect(source.exports, 1);
    expect(find.text('Экспорт успешен'), findsOneWidget);
  });

  testWidgets('new log lines show up without reopening the screen', (
    tester,
  ) async {
    final container = await pump(tester, segment: DiagSegment.logs);
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(inAppLogsEnabled: true));
    await tester.pumpAndSettle();
    expect(find.text('Записей пока нет'), findsOneWidget);

    container.read(logsProvider.notifier).value = FixedList(
      maxLength,
      list: [Log.app('tcp: dial example.com')],
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('tcp: dial example.com'), findsOneWidget);
  });

  testWidgets('two Diagnostics in the stack both follow new log lines', (
    tester,
  ) async {
    final container = await pump(tester, segment: DiagSegment.logs);
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(inAppLogsEnabled: true));
    await tester.pumpAndSettle();
    final navigator = Navigator.of(
      tester.element(find.byType(DiagnosticsView)),
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const DiagnosticsView(initialSegment: DiagSegment.logs),
        ),
      ),
    );
    await tester.pumpAndSettle();

    void log(List<String> lines) =>
        container.read(logsProvider.notifier).value = FixedList(
          maxLength,
          list: [for (final line in lines) Log.app(line)],
        );
    log(['first']);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('first', skipOffstage: false), findsNWidgets(2));

    navigator.pop();
    await tester.pumpAndSettle();
    log(['first', 'second']);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('the lines shown can be saved, the filter applied', (
    tester,
  ) async {
    final container = await pump(
      tester,
      segment: DiagSegment.logs,
      logs: [Log.app('dial example.com'), Log.app('dns: timeout')],
    );
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(inAppLogsEnabled: true));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'dns');
    await tester.pumpAndSettle();
    expect(find.text('dial example.com'), findsNothing);

    await tester.tap(findTooltip('Ещё'));
    await tester.pumpAndSettle();
    expect(find.text('Логирование'), findsOneWidget);
    await tester.tap(find.text('Экспорт показанных строк'));
    await tester.pumpAndSettle();
    expect(source.exportedLogs.single.map((l) => l.payload), ['dns: timeout']);
    expect(find.text('Экспорт успешен'), findsOneWidget);
  });

  testWidgets('opened on Logs, it shows the latest lines', (tester) async {
    await pump(
      tester,
      segment: DiagSegment.logs,
      logsOn: true,
      logs: [for (var i = 0; i < 80; i++) Log.app('line $i')],
    );
    expect(find.text('line 79'), findsOneWidget);
    expect(find.text('line 0'), findsNothing);
  });

  testWidgets('turned on, the log opens at its latest line', (tester) async {
    await pump(
      tester,
      segment: DiagSegment.logs,
      // Rows of unlike heights: where the list ends is not known at once.
      logs: [
        for (var i = 0; i < 200; i++)
          Log.app(i < 190 ? 'line $i' : '${'long ' * 80}line $i'),
      ],
    );
    await tester.tap(find.text('Включить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('line 199'), findsOneWidget);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(position.pixels, position.maxScrollExtent);
  });

  testWidgets('exporting without a debug.log says why', (tester) async {
    source = FakeDiagSource(exportResult: null);
    final container = await pump(tester, segment: DiagSegment.logs);
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(inAppLogsEnabled: true));
    await tester.pumpAndSettle();
    expect(find.text('Записей пока нет'), findsOneWidget);

    await tester.tap(findTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Экспорт debug.log'));
    await tester.pumpAndSettle();
    expect(
      find.text('Файла debug.log нет: запись в файл выключена в Логировании.'),
      findsOneWidget,
    );
  });

  testWidgets('IP quality sends nothing until asked and stops when closed', (
    tester,
  ) async {
    final tokens = <CancelToken?>[];
    await pump(tester, qualityTokens: tokens);

    await tester.tap(find.text('Качество IP'));
    await tester.pumpAndSettle();
    expect(find.text('Проверка качества IP'), findsOneWidget);
    expect(tokens, isEmpty);

    await tester.tap(
      find.descendant(
        of: find.byType(DiagIpQualityBody),
        matching: find.text('Проверить'),
      ),
    );
    await tester.pump();
    expect(tokens, hasLength(1));
    expect(tokens.single!.isCancelled, isFalse);

    Navigator.of(tester.element(find.byType(DiagIpQualityBody))).pop();
    await tester.pumpAndSettle();
    expect(tokens.single!.isCancelled, isTrue);
  });

  // Every control of each part can be hit with a finger and is named for a
  // screen reader.
  for (final segment in DiagSegment.values) {
    testWidgets('${segment.name} meets the tap target guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, segment: segment);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
