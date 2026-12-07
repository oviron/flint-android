import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flint/common/backup_crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Uint8List _makeSampleZip() {
  final archive = Archive()
    ..addFile(ArchiveFile.string('config.json', '{"version":1}'));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  group('backup_crypto', () {
    test('roundtrips plaintext ZIP through Argon2id + AES-256-GCM', () async {
      final zip = _makeSampleZip();
      final encrypted = await encryptBackupBytes(zip, 'correct horse battery');
      expect(isEncryptedBackupBytes(encrypted), isTrue);
      expect(isZipArchiveBytes(encrypted), isFalse);

      final decrypted = await decryptBackupBytes(
        encrypted,
        'correct horse battery',
      );
      expect(decrypted, equals(zip));
      expect(isZipArchiveBytes(decrypted), isTrue);
    });

    test('rejects wrong passphrase', () async {
      final zip = _makeSampleZip();
      final encrypted = await encryptBackupBytes(zip, 'right-passphrase');
      await expectLater(
        decryptBackupBytes(encrypted, 'wrong-passphrase'),
        throwsA(isA<BackupCryptoException>()),
      );
    });

    test('rejects tampered ciphertext and tampered header', () async {
      final zip = _makeSampleZip();
      final encrypted = await encryptBackupBytes(zip, 'secret');

      final tamperedCipher = Uint8List.fromList(encrypted);
      tamperedCipher[tamperedCipher.length - 17] ^= 0xFF;
      await expectLater(
        decryptBackupBytes(tamperedCipher, 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );

      final tamperedNonce = Uint8List.fromList(encrypted);
      tamperedNonce[25] ^= 0x01;
      await expectLater(
        decryptBackupBytes(tamperedNonce, 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );
    });

    test(
      'restores legacy plaintext ZIP without requesting passphrase',
      () async {
        final dir = await Directory.systemTemp.createTemp('backup_crypto_test');
        try {
          final legacyZipPath = p.join(dir.path, 'legacy.zip');
          final outPath = p.join(dir.path, 'out.zip');
          final zip = _makeSampleZip();
          await File(legacyZipPath).writeAsBytes(zip);

          var prompted = false;
          final wasEncrypted = await decryptBackupFileIfNeeded(
            legacyZipPath,
            outPath,
            () async {
              prompted = true;
              return 'unused';
            },
          );
          expect(wasEncrypted, isFalse);
          expect(prompted, isFalse);
          expect(await File(outPath).readAsBytes(), equals(zip));
        } finally {
          await dir.delete(recursive: true);
        }
      },
    );

    test(
      'decrypts encrypted backup file when passphrase is provided',
      () async {
        final dir = await Directory.systemTemp.createTemp('backup_crypto_enc');
        try {
          final plainPath = p.join(dir.path, 'plain.zip');
          final encPath = p.join(dir.path, 'enc.flintbk');
          final outPath = p.join(dir.path, 'out.zip');
          final zip = _makeSampleZip();
          await File(plainPath).writeAsBytes(zip);
          await encryptBackupFile(plainPath, encPath, 'my-pass');

          var prompted = false;
          final wasEncrypted = await decryptBackupFileIfNeeded(
            encPath,
            outPath,
            () async {
              prompted = true;
              return 'my-pass';
            },
          );
          expect(wasEncrypted, isTrue);
          expect(prompted, isTrue);
          expect(await File(outPath).readAsBytes(), equals(zip));
        } finally {
          await dir.delete(recursive: true);
        }
      },
    );
  });
}
