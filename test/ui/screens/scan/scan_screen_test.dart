import 'package:flint/ui/screens/scan/scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../iskra/iskra_host.dart';

void main() {
  test('the camera is not started again while it starts or runs', () {
    const idle = MobileScannerState.uninitialized();
    expect(scannerMayStart(idle), isTrue);
    expect(scannerMayStart(idle.copyWith(isStarting: true)), isFalse);
    expect(
      scannerMayStart(idle.copyWith(isInitialized: true, isRunning: true)),
      isFalse,
    );
    // Stopped after it ran (the app went to the background): again.
    expect(
      scannerMayStart(idle.copyWith(isInitialized: true, isRunning: false)),
      isTrue,
    );
  });

  test('the torch shows as on when lit or left to the camera', () {
    expect(torchLit(TorchState.on), isTrue);
    expect(torchLit(TorchState.auto), isTrue);
    expect(torchLit(TorchState.off), isFalse);
    expect(torchLit(TorchState.unavailable), isFalse);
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

  testWidgets('it has a way out, the torch and the gallery', (tester) async {
    String? result = 'unset';
    await tester.pumpWidget(
      iskraHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await Navigator.of(context).push<String>(
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                ),
            child: const Text('scan'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Torch'), findsOneWidget);
    expect(find.text('From the gallery'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });
}
