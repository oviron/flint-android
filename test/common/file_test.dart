import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmpDir;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('flint_file_test');
  });

  tearDown(() async {
    if (await tmpDir.exists()) {
      await tmpDir.delete(recursive: true);
    }
  });

  test(
    'safeWriteAsStringAtomic writes full content and creates parents',
    () async {
      final f = File(p.join(tmpDir.path, 'nested', 'a.txt'));
      await f.safeWriteAsStringAtomic('hello');
      expect(await f.readAsString(), 'hello');
    },
  );

  test(
    'concurrent atomic writes leave one complete content, never torn',
    () async {
      final f = File(p.join(tmpDir.path, 'c.txt'));
      final a = 'A' * 200000;
      final b = 'B' * 200000;

      await Future.wait([
        f.safeWriteAsStringAtomic(a),
        f.safeWriteAsStringAtomic(b),
      ]);

      final got = await f.readAsString();
      // Exactly one full write won; never a mix, never a truncated file.
      expect(got.length, 200000);
      expect(got == a || got == b, isTrue);

      // No temp files left behind at the destination dir.
      final leftovers = tmpDir
          .listSync()
          .whereType<File>()
          .where((e) => p.basename(e.path).contains('.tmp'))
          .toList();
      expect(leftovers, isEmpty);
    },
  );

  test('writeBytesAtomically puts the bytes in place, no temp left', () async {
    final f = File(p.join(tmpDir.path, 'b.bin'));
    await f.writeAsString('old');
    final bytes = Uint8List.fromList([0, 1, 2, 255]);
    await f.writeBytesAtomically(bytes);
    expect(await f.readAsBytes(), bytes);
    expect(tmpDir.listSync().map((e) => p.basename(e.path)), ['b.bin']);
  });

  test('a write that cannot land throws and leaves no temp behind', () async {
    final target = Directory(p.join(tmpDir.path, 'taken'));
    await File(p.join(target.path, 'inside')).create(recursive: true);
    await expectLater(
      File(target.path).writeBytesAtomically([1, 2, 3]),
      throwsA(isA<FileSystemException>()),
    );
    expect(tmpDir.listSync().map((e) => p.basename(e.path)), ['taken']);
  });
}
