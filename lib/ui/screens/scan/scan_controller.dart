import 'dart:async';
import 'package:flint/plugins/qr_scanner.dart';
import 'package:flutter/widgets.dart';
import 'package:flint/common/leave_app.dart';
import 'package:permission_handler/permission_handler.dart';

export 'package:flint/plugins/qr_scanner.dart' show TorchState;

/// The scanning camera as the screen draws it.
@immutable
class ScanState {
  final bool isStarting;
  final bool isRunning;

  /// The texture the camera draws to, while it runs.
  final int? textureId;

  /// The size the texture is drawn at, before [turns].
  final Size? previewSize;

  /// Clockwise quarter turns that stand the picture upright.
  final int turns;
  final TorchState torch;

  /// The camera is not allowed; [canAsk] whether Android still shows its
  /// question, or only its settings can allow it.
  final bool denied;
  final bool canAsk;

  /// The camera failed.
  final String? error;

  const ScanState({
    this.isStarting = false,
    this.isRunning = false,
    this.textureId,
    this.previewSize,
    this.turns = 0,
    this.torch = TorchState.unavailable,
    this.denied = false,
    this.canAsk = true,
    this.error,
  });

  ScanState copyWith({
    bool? isStarting,
    bool? isRunning,
    int? Function()? textureId,
    Size? Function()? previewSize,
    int? turns,
    TorchState? torch,
    bool? denied,
    bool? canAsk,
    String? Function()? error,
  }) => ScanState(
    isStarting: isStarting ?? this.isStarting,
    isRunning: isRunning ?? this.isRunning,
    textureId: textureId != null ? textureId() : this.textureId,
    previewSize: previewSize != null ? previewSize() : this.previewSize,
    turns: turns ?? this.turns,
    torch: torch ?? this.torch,
    denied: denied ?? this.denied,
    canAsk: canAsk ?? this.canAsk,
    error: error != null ? error() : this.error,
  );
}

/// Whether the camera may be started: not while a start is under way or it
/// runs.
bool scannerMayStart(ScanState state) => !state.isStarting && !state.isRunning;

/// Whether the torch shows as on.
bool torchLit(TorchState state) => state == TorchState.on;

/// Runs the scanning camera for one screen: asks for it, starts and stops
/// it as the screen comes and goes, and passes on the codes it reads.
class ScanController extends ValueNotifier<ScanState> {
  final QrScanner _scanner;
  final _codes = StreamController<List<String>>.broadcast();
  StreamSubscription<QrEvent>? _events;

  // What the screen wants; [_settle] brings the camera there.
  bool _wanted = false;
  bool _settling = false;

  // Android's question is asked once per screen; after that only the
  // answer is read, so going back to the screen does not ask again.
  bool _asked = false;
  // Android said it will not ask again. Only the answer to a question says
  // so: a status read reports such a camera as merely denied.
  bool _refused = false;
  bool _disposed = false;
  (Size, double)? _window;

  ScanController({QrScanner scanner = const QrScanner()})
    : _scanner = scanner,
      super(const ScanState()) {
    _events = _scanner.events.listen(_onEvent);
  }

  /// The codes of a frame with any, until the screen stops the camera.
  Stream<List<String>> get codes => _codes.stream;

  Future<void> start() {
    _wanted = true;
    return _settle();
  }

  Future<void> stop() {
    _wanted = false;
    return _settle();
  }

  /// Asks Android for the camera again, or opens its settings when it
  /// will not ask.
  Future<void> askAgain() async {
    if (!value.canAsk) {
      await openFlintSettings();
      return;
    }
    _asked = false;
    await start();
  }

  Future<void> toggleTorch() async {
    if (value.torch == TorchState.unavailable) return;
    await _scanner.setTorch(!torchLit(value.torch));
  }

  /// See [QrScanner.setWindow].
  void setWindow(Size screen, double side) {
    if (_window == (screen, side)) return;
    _window = (screen, side);
    unawaited(_scanner.setWindow(screen, side));
  }

  Future<void> _settle() async {
    if (_settling) return;
    _settling = true;
    try {
      while (!_disposed &&
          (_wanted ? scannerMayStart(value) : value.isRunning)) {
        if (_wanted) {
          if (!await _open()) break;
        } else {
          await _close();
        }
      }
    } finally {
      _settling = false;
    }
  }

  // False when the camera cannot be had now: not allowed, or it failed.
  Future<bool> _open() async {
    _set(value.copyWith(isStarting: true, error: () => null));
    try {
      final status = _asked
          ? await Permission.camera.status
          : await requestOverFlint(Permission.camera);
      if (!_asked) _refused = status.isPermanentlyDenied;
      _asked = true;
      if (!status.isGranted) {
        _set(
          value.copyWith(isStarting: false, denied: true, canAsk: !_refused),
        );
        return false;
      }
      _refused = false;
      // Left while Android asked: the camera is not wanted any more.
      if (!_wanted || _disposed) {
        _set(value.copyWith(isStarting: false, denied: false));
        return true;
      }
      final window = _window;
      if (window != null) await _scanner.setWindow(window.$1, window.$2);
      final id = await _scanner.start();
      if (_disposed) {
        await _scanner.stop();
        return false;
      }
      _set(
        value.copyWith(
          isStarting: false,
          isRunning: true,
          textureId: () => id,
          denied: false,
        ),
      );
      return true;
    } catch (e) {
      _set(value.copyWith(isStarting: false, error: () => '$e'));
      return false;
    }
  }

  Future<void> _close() async {
    try {
      await _scanner.stop();
    } finally {
      _set(
        value.copyWith(
          isRunning: false,
          textureId: () => null,
          previewSize: () => null,
          torch: TorchState.unavailable,
        ),
      );
    }
  }

  void _onEvent(QrEvent event) {
    switch (event) {
      case QrCodes(:final values):
        if (value.isRunning && values.isNotEmpty) _codes.add(values);
      case QrPreview(:final size, :final turns):
        _set(value.copyWith(previewSize: () => size, turns: turns));
      case QrTorch(:final state):
        _set(value.copyWith(torch: state));
      case QrError(:final message):
        _set(
          value.copyWith(
            isRunning: false,
            textureId: () => null,
            previewSize: () => null,
            torch: TorchState.unavailable,
            error: () => message,
          ),
        );
    }
  }

  void _set(ScanState state) {
    if (!_disposed) value = state;
  }

  @override
  void dispose() {
    _disposed = true;
    _wanted = false;
    unawaited(_events?.cancel());
    unawaited(_codes.close());
    // A start under way stops the camera itself once it sees this.
    if (value.isRunning) unawaited(_scanner.stop());
    super.dispose();
  }
}
