import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/backup_controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'controller_harness.dart';

// The restore the backup page asks for, which leaving the page must not stop:
// the download, the passphrase and the restore run on the controller.
class _Restores extends BackupController {
  _Restores(super.ref);

  final restored = <RestoreOption>[];
  String? archive;

  @override
  Future<void> restore(RestoreOption option, {bool fromSibling = false}) async {
    archive = await File(await appPath.backupFilePath).readAsString();
    restored.add(option);
  }
}

void main() {
  setUpHome();

  test('a downloaded copy is restored with no page left to ask', () async {
    final container = ProviderContainer(
      overrides: [backupControllerProvider.overrideWith(_Restores.new)],
    );
    addTearDown(container.dispose);
    final backup = container.read(backupControllerProvider) as _Restores;
    var asked = false;

    final ok = await backup.downloadAndRestore(
      RestoreOption.onlyProfiles,
      title: 'Restore',
      download: () async =>
          File(await appPath.backupFilePath).writeAsString('not encrypted'),
      // The page that asked is gone: an encrypted copy could not be asked
      // for, an open one needs no one.
      passphrase: () async {
        asked = true;
        return null;
      },
    );

    expect(ok, isTrue);
    expect(asked, isFalse);
    expect(backup.restored, [RestoreOption.onlyProfiles]);
    expect(backup.archive, 'not encrypted');
    expect(File(await appPath.backupFilePath).existsSync(), isFalse);
  });
}
