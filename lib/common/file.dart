import 'dart:io';

int _atomicWriteSeq = 0;

extension FileExt on File {
  Future<void> safeCopy(String newPath) async {
    if (!await exists()) {
      await create(recursive: true);
      return;
    }
    final targetFile = File(newPath);
    if (!await targetFile.exists()) {
      await targetFile.create(recursive: true);
    }
    await copy(newPath);
  }

  Future<File> safeWriteAsString(String str) async {
    if (!await exists()) {
      await create(recursive: true);
    }
    return await writeAsString(str);
  }

  /// [writeAtomically], with the folder made first if it is missing.
  /// Concurrent writers each land a complete payload; the last rename wins.
  Future<File> safeWriteAsStringAtomic(String str) async {
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    await writeAtomically(str);
    return this;
  }

  /// Puts [str] in place of this file whole or not at all: its data on disk
  /// (flushed) before a rename over the file. It never falls back to
  /// copying over the file, which a cut could leave half written; a rename
  /// that fails leaves the file as it was and throws. The rename's directory
  /// entry is the caller's to put on disk where it must survive a power
  /// loss.
  Future<void> writeAtomically(String str) =>
      _replaceWith((tmp) => tmp.writeAsString(str, flush: true));

  /// [writeAtomically] for bytes.
  Future<void> writeBytesAtomically(List<int> bytes) =>
      _replaceWith((tmp) => tmp.writeAsBytes(bytes, flush: true));

  Future<void> _replaceWith(Future<File> Function(File tmp) write) async {
    final tmp = File('$path.${_atomicWriteSeq++}.tmp');
    try {
      await write(tmp);
      await tmp.rename(path);
    } catch (_) {
      await tmp.safeDelete();
      rethrow;
    }
  }

  Future<File> safeWriteAsBytes(List<int> bytes) async {
    if (!await exists()) {
      await create(recursive: true);
    }
    return await writeAsBytes(bytes);
  }
}

extension FileSystemEntityExt on FileSystemEntity {
  Future<void> safeDelete({bool recursive = false}) async {
    if (!await exists()) {
      return;
    }
    await delete(recursive: recursive);
  }
}
