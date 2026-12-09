import 'package:flint/common/constant.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';

/// A file the user picked: its name and contents.
class PickedFile {
  final String name;
  final Uint8List bytes;

  const PickedFile({required this.name, required this.bytes});
}

/// The user's files through Android's own pickers (FilePlugin.kt).
class Files {
  final MethodChannel _channel = const MethodChannel('$packageName/file');

  Files._();

  static const tooLarge = 'tooLarge';

  /// The limit a [tooLarge] refusal names: on a phone with a small heap the
  /// native side holds less in memory than [asked].
  static int refusedLimit(PlatformException e, int asked) {
    final limit = e.details;
    return limit is int && limit < asked ? limit : asked;
  }

  static final Files instance = Files._();

  /// A file the user picks: its name and bytes; null if they went back.
  /// A file over [maxBytes], or over what the phone's heap allows, is
  /// refused with a [PlatformException] coded [tooLarge] that names the
  /// limit (see [refusedLimit]), read no further than that.
  Future<PickedFile?> open({required int maxBytes}) async {
    final picked = await _channel.invokeMapMethod<String, Object?>(
      FileMethod.open,
      {'maxBytes': maxBytes},
    );
    if (picked == null) return null;
    return PickedFile(
      name: picked['name'] as String? ?? '',
      bytes: picked['bytes'] as Uint8List,
    );
  }

  /// Copies a file the user picks to [path], without holding it in memory;
  /// false if they went back.
  Future<bool> openTo(String path) async =>
      await _channel.invokeMethod<Object?>(FileMethod.open, {'copyTo': path}) !=
      null;

  /// A picture the user picks, as a content uri; null if they went back.
  Future<String?> pickImage() =>
      _channel.invokeMethod<String>(FileMethod.pickImage);

  /// Saves [bytes], or the local file at [path], where the user picks,
  /// suggesting [name]; false if they went back.
  Future<bool> save(String name, {Uint8List? bytes, String? path}) async =>
      await _channel.invokeMethod<bool>(FileMethod.save, {
        'name': name,
        'bytes': bytes,
        'path': path,
      }) ??
      false;
}
