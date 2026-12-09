import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flint/common/backup_task.dart';
import 'package:flutter/foundation.dart';

/// Magic header identifying client-side encrypted Flint backup files.
/// Format (v1):
///   [0..7]   "FLINTBK1" (8 bytes)
///   [8]      version = 1 (1 byte)
///   [9..24]  Argon2id salt (16 bytes)
///   [25..36] AES-256-GCM nonce (12 bytes)
///   [37..N-17] ciphertext (N - 53 bytes)
///   [N-16..N-1] AES-256-GCM tag (16 bytes)
const List<int> backupMagicBytes = [
  0x46, 0x4C, 0x49, 0x4E, 0x54, 0x42, 0x4B, 0x31, // FLINTBK1
];
const int backupCryptoVersion = 1;
const int _saltLength = 16;
const int _nonceLength = 12;
const int _macLength = 16;
const int _headerLength = 8 + 1 + _saltLength + _nonceLength; // 37 bytes
const int _minEncryptedLength = _headerLength + _macLength; // 53 bytes

// ZIP local file header magic: PK\x03\x04
const List<int> zipMagicBytes = [0x50, 0x4B, 0x03, 0x04];

class BackupCryptoException implements Exception {
  final String message;
  const BackupCryptoException(this.message);

  @override
  String toString() => message;
}

bool isEncryptedBackupBytes(Uint8List bytes) {
  if (bytes.length < backupMagicBytes.length) return false;
  for (var i = 0; i < backupMagicBytes.length; i++) {
    if (bytes[i] != backupMagicBytes[i]) return false;
  }
  return true;
}

bool isZipArchiveBytes(Uint8List bytes) {
  if (bytes.length < zipMagicBytes.length) return false;
  for (var i = 0; i < zipMagicBytes.length; i++) {
    if (bytes[i] != zipMagicBytes[i]) return false;
  }
  return true;
}

/// Reads up to 8 header bytes from [filePath] to detect whether it is an
/// encrypted Flint backup (`FLINTBK1`) or a plain ZIP (`PK\x03\x04`), as file
/// backups and transfers are written.
Future<({bool encrypted, bool zip})> detectBackupFormat(String filePath) async {
  final file = File(filePath);
  final raf = await file.open();
  try {
    final header = await raf.read(backupMagicBytes.length);
    return (
      encrypted: isEncryptedBackupBytes(header),
      zip: isZipArchiveBytes(header),
    );
  } finally {
    await raf.close();
  }
}

Future<SecretKey> _deriveKey(String passphrase, List<int> salt) async {
  final kdf = Argon2id(
    parallelism: 1,
    memory: 19456, // 19 MiB (OWASP minimum recommended Argon2id profile)
    iterations: 2,
    hashLength: 32,
  );
  return kdf.deriveKey(
    secretKey: SecretKey(utf8.encode(passphrase)),
    nonce: salt,
  );
}

Uint8List _randomBytes(int length) {
  final rng = Random.secure();
  return Uint8List.fromList(
    List<int>.generate(length, (_) => rng.nextInt(256)),
  );
}

/// Encrypts [plaintext] using Argon2id + AES-256-GCM with [passphrase].
Future<Uint8List> encryptBackupBytes(
  Uint8List plaintext,
  String passphrase,
) async {
  if (passphrase.isEmpty) {
    throw const BackupCryptoException('Backup passphrase cannot be empty.');
  }
  final salt = _randomBytes(_saltLength);
  final nonce = _randomBytes(_nonceLength);
  final header = Uint8List(_headerLength)
    ..setRange(0, backupMagicBytes.length, backupMagicBytes)
    ..[backupMagicBytes.length] = backupCryptoVersion
    ..setRange(
      backupMagicBytes.length + 1,
      backupMagicBytes.length + 1 + _saltLength,
      salt,
    )
    ..setRange(backupMagicBytes.length + 1 + _saltLength, _headerLength, nonce);

  final key = await _deriveKey(passphrase, salt);
  final cipher = AesGcm.with256bits();
  final secretBox = await cipher.encrypt(
    plaintext,
    secretKey: key,
    nonce: nonce,
    aad: header,
  );

  final out = Uint8List(
    _headerLength + secretBox.cipherText.length + secretBox.mac.bytes.length,
  );
  out.setRange(0, _headerLength, header);
  out.setRange(
    _headerLength,
    _headerLength + secretBox.cipherText.length,
    secretBox.cipherText,
  );
  out.setRange(
    _headerLength + secretBox.cipherText.length,
    out.length,
    secretBox.mac.bytes,
  );
  return out;
}

/// Decrypts [encrypted] using Argon2id + AES-256-GCM with [passphrase].
Future<Uint8List> decryptBackupBytes(
  Uint8List encrypted,
  String passphrase,
) async {
  if (passphrase.isEmpty) {
    throw const BackupCryptoException('Backup passphrase cannot be empty.');
  }
  if (!isEncryptedBackupBytes(encrypted)) {
    throw const BackupCryptoException('Not an encrypted Flint backup.');
  }
  if (encrypted.length < _minEncryptedLength) {
    throw const BackupCryptoException('Encrypted backup is truncated.');
  }
  final version = encrypted[backupMagicBytes.length];
  if (version != backupCryptoVersion) {
    throw BackupCryptoException('Unsupported backup version: $version');
  }

  final header = encrypted.sublist(0, _headerLength);
  final salt = encrypted.sublist(
    backupMagicBytes.length + 1,
    backupMagicBytes.length + 1 + _saltLength,
  );
  final nonce = encrypted.sublist(
    backupMagicBytes.length + 1 + _saltLength,
    _headerLength,
  );
  final macStart = encrypted.length - _macLength;
  final cipherText = encrypted.sublist(_headerLength, macStart);
  final mac = Mac(encrypted.sublist(macStart));

  final key = await _deriveKey(passphrase, salt);
  final cipher = AesGcm.with256bits();
  try {
    final clear = await cipher.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: key,
      aad: header,
    );
    return Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    throw const BackupCryptoException(
      'Incorrect passphrase or corrupted backup file.',
    );
  }
}

/// Encrypts [inputPath] and writes the encrypted archive to [outputPath].
Future<void> encryptBackupFile(
  String inputPath,
  String outputPath,
  String passphrase,
) async {
  final plaintext = await File(inputPath).readAsBytes();
  final encrypted = await encryptBackupBytes(plaintext, passphrase);
  await File(outputPath).writeAsBytes(encrypted, flush: true);
}

/// Decrypts [inputPath] to [outputPath] if it is encrypted (`FLINTBK1`),
/// or copies/leaves it untouched if it is a plain ZIP (`PK\x03\x04`).
/// Returns `true` if decryption was performed, `false` if it was plaintext ZIP.
Future<bool> decryptBackupFileIfNeeded(
  String inputPath,
  String outputPath,
  Future<String?> Function() requestPassphrase,
) async {
  final format = await detectBackupFormat(inputPath);
  if (format.zip) {
    if (inputPath != outputPath) {
      await File(inputPath).copy(outputPath);
    }
    return false;
  }
  if (!format.encrypted) {
    throw const BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'Unrecognized backup file format',
    );
  }
  final passphrase = await requestPassphrase();
  if (passphrase == null || passphrase.isEmpty) {
    throw const BackupCryptoException(
      'Passphrase is required to decrypt backup.',
    );
  }
  final encrypted = await File(inputPath).readAsBytes();
  final plaintext = await decryptBackupBytes(encrypted, passphrase);
  if (!isZipArchiveBytes(plaintext)) {
    throw const BackupRefusedException(
      BackupRefusal.invalid,
      detail: 'Decrypted backup is not a ZIP archive',
    );
  }
  await File(outputPath).writeAsBytes(plaintext, flush: true);
  return true;
}

/// Runs [encryptBackupFile] in a background isolate so Argon2id + AES-256-GCM
/// do not block the UI thread on large archives.
Future<void> encryptBackupFileTask(
  String inputPath,
  String outputPath,
  String passphrase,
) => compute((args) => encryptBackupFile(args.$1, args.$2, args.$3), (
  inputPath,
  outputPath,
  passphrase,
));

/// Runs [decryptBackupFileIfNeeded] in a background isolate.
Future<bool> decryptBackupFileTask(
  String inputPath,
  String outputPath,
  String passphrase,
) => compute(
  (args) => decryptBackupFileIfNeeded(args.$1, args.$2, () async => args.$3),
  (inputPath, outputPath, passphrase),
);
