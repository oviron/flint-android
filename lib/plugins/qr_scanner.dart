import 'package:flint/common/constant.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';

/// The torch of the camera that scans.
enum TorchState { off, on, unavailable }

/// What the scanning camera reports (QrScannerPlugin.kt).
sealed class QrEvent {
  const QrEvent();

  /// The event in [raw], a map from the event channel; null if unknown.
  static QrEvent? parse(Object? raw) {
    if (raw is! Map) return null;
    return switch (raw['type']) {
      'codes' => QrCodes([for (final v in raw['values'] as List) v as String]),
      'preview' => QrPreview(
        Size(
          (raw['width'] as num).toDouble(),
          (raw['height'] as num).toDouble(),
        ),
        raw['turns'] as int,
      ),
      'torch' => QrTorch(switch (raw['state']) {
        'on' => TorchState.on,
        'off' => TorchState.off,
        _ => TorchState.unavailable,
      }),
      'error' => QrError(raw['message'] as String? ?? ''),
      _ => null,
    };
  }
}

/// The codes read in one camera frame.
class QrCodes extends QrEvent {
  final List<String> values;

  const QrCodes(this.values);
}

/// The camera's picture: the [size] its texture is drawn at, then turned
/// clockwise by [turns] quarters to stand upright on the screen.
class QrPreview extends QrEvent {
  final Size size;
  final int turns;

  const QrPreview(this.size, this.turns);
}

class QrTorch extends QrEvent {
  final TorchState state;

  const QrTorch(this.state);
}

/// The camera failed and was stopped.
class QrError extends QrEvent {
  final String message;

  const QrError(this.message);
}

/// QR codes from the back camera and from pictures.
class QrScanner {
  static const _channel = MethodChannel('$packageName/qr');
  static const _events = EventChannel('$packageName/qr/events');

  const QrScanner();

  Stream<QrEvent> get events => _events
      .receiveBroadcastStream()
      .map(QrEvent.parse)
      .where((e) => e != null)
      .cast<QrEvent>();

  /// Starts the camera; the id of the texture it draws to.
  Future<int> start() async =>
      (await _channel.invokeMethod<int>(QrMethod.start))!;

  /// Stops the camera and lets go of its texture.
  Future<void> stop() => _channel.invokeMethod<void>(QrMethod.stop);

  Future<void> setTorch(bool on) =>
      _channel.invokeMethod<void>(QrMethod.setTorch, on);

  /// The camera's picture fills [screen], centered; codes are read only
  /// under the square window of [side] in its middle. The camera starts
  /// once this is known.
  Future<void> setWindow(Size screen, double side) =>
      _channel.invokeMethod<void>(QrMethod.setWindow, [
        screen.width,
        screen.height,
        side,
      ]);

  /// Every QR code in the picture at [uri].
  Future<List<String>> decodeImage(String uri) async =>
      await _channel.invokeListMethod<String>(QrMethod.decodeImage, uri) ??
      const [];
}
