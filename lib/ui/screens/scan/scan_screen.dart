import 'dart:async';
import 'dart:math';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/common/picker.dart';
import 'package:flint/controller.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// The camera over a square window; returns the text of the first QR code
/// it reads, or of one picked from the gallery.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  // Started here alone: the scanner's own start on attach came on top of
  // this one, and a start while one is under way only throws.
  MobileScannerController controller = MobileScannerController(
    autoStart: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  StreamSubscription<Object?>? _subscription;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listenBarcodes();
    _start();
  }

  // Back from Android's camera dialog the first start may still be under
  // way.
  void _start() {
    if (scannerMayStart(controller.value)) unawaited(controller.start());
  }

  void _listenBarcodes() {
    unawaited(_subscription?.cancel());
    _subscription = controller.barcodes.listen(_handleBarcode);
  }

  void _handleBarcode(BarcodeCapture barcodeCapture) {
    if (_handled || !mounted || barcodeCapture.barcodes.isEmpty) {
      return;
    }
    _handled = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(controller.stop());
    // Accept any non-empty barcode payload, not just BarcodeType.url: a
    // vless:// / ss:// QR decodes as BarcodeType.text and must reach the
    // quick-start classifier instead of being dropped.
    final value = barcodeCapture.barcodes.first.rawValue;
    if (value != null && value.isNotEmpty) {
      Navigator.pop<String>(context, value);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickGalleryCode() async {
    final text = await appController.safeRun(picker.pickerConfigQRCode);
    if (text == null || text.isEmpty || !mounted) return;
    _handled = true;
    Navigator.pop<String>(context, text);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        if (_handled) return;
        _listenBarcodes();
        _start();
      case AppLifecycleState.inactive:
        unawaited(_subscription?.cancel());
        _subscription = null;
        unawaited(controller.stop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final double sideLength = min(
      400,
      MediaQuery.of(context).size.width * 0.67,
    );
    final scanWindow = Rect.fromCenter(
      center: MediaQuery.sizeOf(context).center(Offset.zero),
      width: sideLength,
      height: sideLength,
    );
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: MobileScanner(
              controller: controller,
              scanWindow: scanWindow,
            ),
          ),
          CustomPaint(painter: ScannerOverlay(scanWindow: scanWindow)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  _OnCamera(
                    child: IskraIconButton(
                      icon: IskraIcons.close,
                      tooltip: l10n.actionClose,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: controller,
                    builder: (_, state, _) {
                      final torch = state.torchState;
                      return _OnCamera(
                        child: IskraIconButton(
                          icon: IskraIcons.bolt,
                          tooltip: l10n.scanTorch,
                          selected: torchLit(torch),
                          variant: IskraIconButtonVariant.tonal,
                          onPressed: torch == TorchState.unavailable
                              ? null
                              : controller.toggleTorch,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: IskraSpace.s8),
                // A QR from the gallery goes back the way a scanned one does.
                child: IskraButton.secondary(
                  label: l10n.scanFromGallery,
                  icon: IskraIcons.file,
                  large: true,
                  onPressed: _pickGalleryCode,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(controller.dispose());
    super.dispose();
  }
}

/// Whether the camera may be started: not while a start is under way or it
/// runs.
bool scannerMayStart(MobileScannerState state) =>
    !state.isStarting && !state.isRunning;

class ScannerOverlay extends CustomPainter {
  const ScannerOverlay({required this.scanWindow, this.borderRadius = 12.0});

  final Rect scanWindow;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()..addRect(Rect.largest);

    final cutoutPath = Path()
      ..addRSuperellipse(
        RSuperellipse.fromRectAndCorners(
          scanWindow,
          topLeft: Radius.circular(borderRadius),
          topRight: Radius.circular(borderRadius),
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      );

    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.dstOut;

    final backgroundWithCutout = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final border = RSuperellipse.fromRectAndCorners(
      scanWindow,
      topLeft: Radius.circular(borderRadius),
      topRight: Radius.circular(borderRadius),
      bottomLeft: Radius.circular(borderRadius),
      bottomRight: Radius.circular(borderRadius),
    );

    canvas.drawPath(backgroundWithCutout, backgroundPaint);
    canvas.drawRSuperellipse(border, borderPaint);
  }

  @override
  bool shouldRepaint(ScannerOverlay oldDelegate) {
    return scanWindow != oldDelegate.scanWindow ||
        borderRadius != oldDelegate.borderRadius;
  }
}

/// Whether the torch shows as on: lit, or left to the camera.
bool torchLit(TorchState state) =>
    state == TorchState.on || state == TorchState.auto;

/// A dark theme for a control over the camera, whatever the app's theme.
class _OnCamera extends StatelessWidget {
  final Widget child;

  const _OnCamera({required this.child});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Theme(
      data: Theme.of(
        context,
      ).copyWith(extensions: [IskraTokens.dark(accent: t.accent)]),
      child: child,
    );
  }
}
