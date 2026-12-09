import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/plugins/file.dart';
import 'package:flint/plugins/qr_scanner.dart';

export 'package:flint/plugins/file.dart' show PickedFile;

class Picker {
  /// A file the user picks; null if they went back.
  Future<PickedFile?> pickFile() => Files.instance.open();

  /// Copies a file the user picks to [path]; false if they went back.
  Future<bool> pickFileTo(String path) => Files.instance.openTo(path);

  /// Saves [bytes] where the user picks; false if they went back.
  Future<bool> saveFile(String fileName, Uint8List bytes) =>
      Files.instance.save(fileName, bytes: bytes);

  /// Saves the local file at [localPath] where the user picks, then deletes
  /// it; false if they went back.
  Future<bool> saveFileWithPath(String fileName, String localPath) async {
    final localFile = File(localPath);
    try {
      if (!await localFile.exists()) {
        await localFile.create(recursive: true);
      }
      return await Files.instance.save(fileName, path: localPath);
    } finally {
      await localFile.safeDelete();
    }
  }

  /// The text of a QR code in a picture the user picks; null if they went
  /// back. Of several codes in the picture, the first this app can import.
  Future<String?> pickerConfigQRCode() async {
    final uri = await Files.instance.pickImage();
    if (uri == null) return null;
    final values = await const QrScanner().decodeImage(uri);
    // Two failures, two messages: an image without a code, and a code
    // this app cannot import.
    if (values.isEmpty) {
      throw appLocalizations.qrNotRecognized;
    }
    final payload = firstIngestable(values);
    if (payload == null) {
      throw appLocalizations.qrNotImportable;
    }
    return payload;
  }
}

final picker = Picker();
