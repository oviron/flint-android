import 'dart:async';
import 'dart:math';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/common/picker.dart';
import 'package:flint/controller.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/scan/scan_controller.dart';
import 'package:material_ui/material_ui.dart';

export 'package:flint/ui/screens/scan/scan_controller.dart'
    show scannerMayStart, torchLit;

/// The camera over a square window; returns the text of the first QR code
/// it reads, or of one picked from the gallery.
class ScanScreen extends StatefulWidget {
  /// The camera; tests pass their own.
  final ScanController? controller;

  const ScanScreen({super.key, this.controller});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

/// The side of the square scan window on [screen]: two thirds of its
/// width, at most 400. In landscape a share of the height bounds it too, so
/// the window stays clear of the close button above it and of the gallery
/// button below it.
double scanWindowSide(Size screen) =>
    min(400, min(screen.width * 0.67, screen.height * 0.4));

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  late final ScanController controller = widget.controller ?? ScanController();

  StreamSubscription<List<String>>? _subscription;
  bool _handled = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscription = controller.codes.listen(_handleCodes);
    unawaited(controller.start());
  }

  // Of several codes in a frame, the first this app can import; any code
  // still goes back, for the caller to say why it is of no use.
  void _handleCodes(List<String> values) {
    if (_picking) return;
    _finish(firstIngestable(values) ?? values.first);
  }

  // The camera stays off while a picture is picked and read, so its code
  // and the picture's cannot both go back.
  Future<void> _pickGalleryCode() async {
    if (_picking || _handled) return;
    _picking = true;
    try {
      await controller.stop();
      final text = await appController.safeRun(picker.pickerConfigQRCode);
      if (text != null && text.isNotEmpty) _finish(text);
    } finally {
      _picking = false;
      if (!_handled && mounted) unawaited(controller.start());
    }
  }

  // The one way a code leaves the screen: once, and only while the screen
  // is the one on top.
  void _finish(String text) {
    if (_handled || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _handled = true;
    unawaited(controller.stop());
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
      // Back from Android's camera question or from the background; not
      // while a picture is picked.
      case AppLifecycleState.resumed:
        if (!_handled && !_picking) unawaited(controller.start());
      case AppLifecycleState.inactive:
        unawaited(controller.stop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final sideLength = scanWindowSide(screen);
    final scanWindow = Rect.fromCenter(
      center: screen.center(Offset.zero),
      width: sideLength,
      height: sideLength,
    );
    controller.setWindow(screen, sideLength);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          ValueListenableBuilder<ScanState>(
            valueListenable: controller,
            builder: (context, state, _) => _Preview(state: state),
          ),
          CustomPaint(painter: ScannerOverlay(scanWindow: scanWindow)),
          ValueListenableBuilder<ScanState>(
            valueListenable: controller,
            builder: (context, state, _) {
              if (!state.denied && state.error == null) {
                return const SizedBox.shrink();
              }
              return Center(
                child: _OnCamera(
                  child: _NoCamera(
                    // A failed camera has nothing to allow.
                    action: !state.denied
                        ? null
                        : (
                            state.canAsk
                                ? l10n.permissionAllow
                                : l10n.openSettings,
                            controller.askAgain,
                          ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: IskraSpace.s1),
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
                  ValueListenableBuilder<ScanState>(
                    valueListenable: controller,
                    builder: (_, state, _) {
                      final torch = state.torch;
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
    controller.dispose();
    super.dispose();
  }
}

/// The camera's picture over the whole screen, centered and cut to fill it.
class _Preview extends StatelessWidget {
  final ScanState state;

  const _Preview({required this.state});

  @override
  Widget build(BuildContext context) {
    final id = state.textureId;
    final size = state.previewSize;
    if (id == null || size == null) return const SizedBox.expand();
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: RotatedBox(
          quarterTurns: state.turns,
          child: SizedBox.fromSize(
            size: size,
            child: Texture(textureId: id),
          ),
        ),
      ),
    );
  }
}

/// Why there is no picture, and what would bring it.
class _NoCamera extends StatelessWidget {
  final (String, VoidCallback)? action;

  const _NoCamera({this.action});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final action = this.action;
    return Padding(
      padding: const EdgeInsets.all(IskraSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.scanNoCamera,
            textAlign: TextAlign.center,
            style: IskraType.bodyL.copyWith(color: t.text),
          ),
          if (action != null) ...[
            const SizedBox(height: IskraSpace.s4),
            IskraButton.primary(label: action.$1, onPressed: action.$2),
          ],
        ],
      ),
    );
  }
}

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
