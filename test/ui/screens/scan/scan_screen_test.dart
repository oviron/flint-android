import 'dart:async';

import 'package:flint/plugins/qr_scanner.dart';
import 'package:flint/ui/screens/scan/scan_controller.dart';
import 'package:flint/ui/screens/scan/scan_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import '../../finders.dart';

/// The camera plugin, as far as the screen can tell.
class FakeQrScanner implements QrScanner {
  final feed = StreamController<QrEvent>.broadcast();
  final calls = <String>[];
  Completer<void>? holdStart;

  @override
  Stream<QrEvent> get events => feed.stream;

  @override
  Future<int> start() async {
    calls.add('start');
    await holdStart?.future;
    return 7;
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> setTorch(bool on) async => calls.add('torch $on');

  @override
  Future<void> setWindow(Size screen, double side) async => calls.add('window');

  @override
  Future<List<String>> decodeImage(String uri) async => const [];

  Future<void> close() => feed.close();
}

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

/// Android's answers about the camera: [answer] to the question, then
/// [status] when only read, which as on Android 11+ never says permanently
/// denied. Counts the questions in [asked].
class FakeAndroid {
  int answer = 1; // granted
  int? status;
  int asked = 0;
  Completer<void>? holdAnswer;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissions, (call) async {
          switch (call.method) {
            case 'requestPermissions':
              asked++;
              await holdAnswer?.future;
              return {1: answer};
            case 'checkPermissionStatus':
              final read = status ?? answer;
              return read == 4 ? 0 : read;
            case 'openAppSettings':
              return true;
          }
          return null;
        });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeQrScanner scanner;
  late FakeAndroid android;

  setUp(() {
    scanner = FakeQrScanner();
    android = FakeAndroid()..install();
  });

  tearDown(() async {
    await scanner.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissions, null);
  });

  test('the camera is not started again while it starts or runs', () {
    const idle = ScanState();
    expect(scannerMayStart(idle), isTrue);
    expect(scannerMayStart(idle.copyWith(isStarting: true)), isFalse);
    expect(scannerMayStart(idle.copyWith(isRunning: true)), isFalse);
  });

  test('the torch shows as on only when lit', () {
    expect(torchLit(TorchState.on), isTrue);
    expect(torchLit(TorchState.off), isFalse);
    expect(torchLit(TorchState.unavailable), isFalse);
  });

  test('the plugin events are read, and unknown ones dropped', () {
    expect(
      (QrEvent.parse({
                'type': 'codes',
                'values': ['a', 'b'],
              })
              as QrCodes)
          .values,
      ['a', 'b'],
    );
    final preview =
        QrEvent.parse({
              'type': 'preview',
              'width': 1280,
              'height': 720,
              'turns': 1,
            })
            as QrPreview;
    expect(preview.size, const Size(1280, 720));
    expect(preview.turns, 1);
    expect(
      (QrEvent.parse({'type': 'torch', 'state': 'on'}) as QrTorch).state,
      TorchState.on,
    );
    expect(
      (QrEvent.parse({'type': 'torch', 'state': '?'}) as QrTorch).state,
      TorchState.unavailable,
    );
    expect(QrEvent.parse({'type': 'later'}), isNull);
    expect(QrEvent.parse('codes'), isNull);
  });

  group('the controller', () {
    test('asks once, starts, and learns how to show the picture', () async {
      final controller = ScanController(scanner: scanner);
      await controller.start();
      expect(android.asked, 1);
      expect(controller.value.isRunning, isTrue);
      expect(controller.value.textureId, 7);
      scanner.feed.add(const QrPreview(Size(1280, 720), 1));
      await Future<void>.delayed(Duration.zero);
      expect(controller.value.previewSize, const Size(1280, 720));
      expect(controller.value.turns, 1);
      await controller.stop();
      expect(controller.value.isRunning, isFalse);
      expect(controller.value.textureId, isNull);
      await controller.start();
      expect(android.asked, 1, reason: 'asked only once per screen');
      expect(scanner.calls, ['start', 'stop', 'start']);
      controller.dispose();
      expect(scanner.calls.last, 'stop');
    });

    test(
      'left while Android asks, it starts only once back on screen',
      () async {
        android.holdAnswer = Completer<void>();
        final controller = ScanController(scanner: scanner);
        final starting = controller.start();
        await Future<void>.delayed(Duration.zero);
        expect(controller.value.isStarting, isTrue);
        // Android's question puts the app in the background.
        await controller.stop();
        android.holdAnswer!.complete();
        await starting;
        expect(scanner.calls, isEmpty);
        expect(controller.value.isStarting, isFalse);
        await controller.start();
        expect(scanner.calls, ['start']);
        expect(android.asked, 1);
        controller.dispose();
      },
    );

    test('a denied camera is not asked for again on its own', () async {
      android.answer = 0; // denied
      final controller = ScanController(scanner: scanner);
      await controller.start();
      expect(controller.value.denied, isTrue);
      expect(controller.value.canAsk, isTrue);
      await controller.start();
      expect(android.asked, 1);
      // Allowed in Android's settings meanwhile.
      android.status = 1;
      await controller.start();
      expect(controller.value.isRunning, isTrue);
      expect(controller.value.denied, isFalse);
      controller.dispose();
    });

    test(
      'asked again on request, or sent to settings when it will not',
      () async {
        android.answer = 0;
        final controller = ScanController(scanner: scanner);
        await controller.start();
        android.answer = 4; // permanently denied
        await controller.askAgain();
        expect(android.asked, 2);
        expect(controller.value.canAsk, isFalse);
        await controller.askAgain();
        expect(android.asked, 2);
        controller.dispose();
      },
    );

    test(
      'a camera refused for good stays so when the screen comes back',
      () async {
        android.answer = 4; // permanently denied
        final controller = ScanController(scanner: scanner);
        await controller.start();
        expect(controller.value.canAsk, isFalse);
        // Back from the background: only the status is read, and it says denied.
        await controller.stop();
        await controller.start();
        expect(controller.value.canAsk, isFalse);
        // Allowed in Android's settings meanwhile.
        android.status = 1;
        await controller.start();
        expect(controller.value.isRunning, isTrue);
        controller.dispose();
      },
    );

    test('a camera that starts after the screen is gone is stopped', () async {
      scanner.holdStart = Completer<void>();
      final controller = ScanController(scanner: scanner);
      final starting = controller.start();
      await Future<void>.delayed(Duration.zero);
      controller.dispose();
      scanner.holdStart!.complete();
      await starting;
      expect(scanner.calls, ['start', 'stop']);
    });

    test('the torch is switched only when there is one', () async {
      final controller = ScanController(scanner: scanner);
      await controller.toggleTorch();
      expect(scanner.calls, isEmpty);
      scanner.feed.add(const QrTorch(TorchState.off));
      await Future<void>.delayed(Duration.zero);
      await controller.toggleTorch();
      scanner.feed.add(const QrTorch(TorchState.on));
      await Future<void>.delayed(Duration.zero);
      await controller.toggleTorch();
      expect(scanner.calls, ['torch true', 'torch false']);
      controller.dispose();
    });
  });

  group('the scan window', () {
    test('in portrait is two thirds of the width, at most 400', () {
      expect(scanWindowSide(const Size(411, 914)), closeTo(275.4, 0.1));
      expect(scanWindowSide(const Size(800, 1280)), 400);
    });

    test('in landscape fits between the buttons above and below', () {
      const screen = Size(914, 411);
      final side = scanWindowSide(screen);
      expect(side, closeTo(164.4, 0.1));
      // The close button takes the top 56 of the height, the gallery button
      // with its padding about the bottom 100.
      final top = (screen.height - side) / 2;
      expect(top, greaterThan(56));
      expect(top + side, lessThan(screen.height - 100));
    });
  });

  testWidgets('the window is cut out of a dimmed camera, with a frame', (
    tester,
  ) async {
    const window = Rect.fromLTWH(50, 50, 100, 100);
    await tester.pumpWidget(
      const CustomPaint(painter: ScannerOverlay(scanWindow: window)),
    );
    expect(
      find.byType(CustomPaint),
      paints
        ..path(
          includes: const [Offset(10, 10)],
          excludes: const [Offset(100, 100)],
          color: Colors.black.withValues(alpha: 0.5),
        )
        ..rsuperellipse(color: Colors.white, strokeWidth: 4),
    );
    expect(
      const ScannerOverlay(scanWindow: window).shouldRepaint(
        const ScannerOverlay(scanWindow: Rect.fromLTWH(0, 0, 10, 10)),
      ),
      isTrue,
    );
  });

  // Opens the screen over a page; what it gives back lands in [result].
  Future<void> openScreen(
    WidgetTester tester, [
    void Function(String?)? result,
  ]) async {
    await tester.pumpWidget(
      iskraHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final text = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) =>
                      ScanScreen(controller: ScanController(scanner: scanner)),
                ),
              );
              result?.call(text);
            },
            child: const Text('scan'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();
  }

  testWidgets('it has a way out, the torch and the gallery', (tester) async {
    await openScreen(tester);
    expect(findTooltip('Torch'), findsOneWidget);
    expect(find.text('From the gallery'), findsOneWidget);
    expect(find.byType(Texture), findsNothing, reason: 'no picture yet');
    scanner.feed.add(const QrPreview(Size(1280, 720), 1));
    await tester.pumpAndSettle();
    expect(find.byType(Texture), findsOneWidget);
    expect(scanner.calls, contains('window'));
    await tester.tap(findTooltip('Close'));
    await tester.pumpAndSettle();
    expect(scanner.calls.last, 'stop');
  });

  for (final (codes, expected) in [
    (
      ['WIFI:S=net;P=pw;;', 'https://example.com/sub'],
      'https://example.com/sub',
    ),
    (['just some text'], 'just some text'),
  ]) {
    testWidgets('a frame with $codes goes back as $expected', (tester) async {
      String? result;
      await openScreen(tester, (text) => result = text);
      scanner.feed.add(QrCodes(codes));
      scanner.feed.add(const QrCodes(['https://example.com/late']));
      await tester.pumpAndSettle();
      expect(result, expected);
      expect(find.byType(ScanScreen), findsNothing);
    });
  }

  testWidgets('without the camera it says so and offers to allow it', (
    tester,
  ) async {
    android.answer = 0;
    await openScreen(tester);
    expect(find.text('No access to the camera'), findsOneWidget);
    expect(find.text('Allow'), findsOneWidget);
    android.answer = 1;
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text('No access to the camera'), findsNothing);
    // The window is known before the camera starts.
    expect(scanner.calls.where((c) => c != 'window'), ['start']);
    expect(scanner.calls.first, 'window');
  });

  testWidgets('a picture being read keeps the camera off and its code out', (
    tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final picked = Completer<String?>();
    const files = MethodChannel('io.github.oviron.flint/file');
    const qr = MethodChannel('io.github.oviron.flint/qr');
    messenger.setMockMethodCallHandler(files, (_) => picked.future);
    messenger.setMockMethodCallHandler(qr, (call) async {
      if (call.method == 'decodeImage') return ['https://example.com/picture'];
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(files, null);
      messenger.setMockMethodCallHandler(qr, null);
    });
    String? result;
    var returned = 0;
    await openScreen(tester, (text) {
      result = text;
      returned++;
    });
    await tester.tap(find.text('From the gallery'));
    await tester.pump();
    expect(scanner.calls.last, 'stop');
    // Back from the picker the app resumes; the camera stays off.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    scanner.feed.add(const QrCodes(['https://example.com/camera']));
    await tester.pump();
    expect(scanner.calls.last, 'stop');
    picked.complete('content://picture');
    await tester.pumpAndSettle();
    expect(result, 'https://example.com/picture');
    expect(returned, 1);
  });
}
