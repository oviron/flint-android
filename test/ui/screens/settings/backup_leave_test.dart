import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/dav_client.dart';
import 'package:flint/controllers/backup_controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/backup.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_host.dart';

// A WebDAV server whose download waits until the test lets it through.
class _Dav extends Fake implements DAVClient {
  final download = Completer<void>();

  @override
  Completer<bool> pingCompleter = Completer()..complete(true);

  @override
  Future<bool> restore() async {
    await download.future;
    await File(await appPath.backupFilePath).writeAsString('not encrypted');
    return true;
  }
}

// The restore itself, written down instead of done.
class _Restores extends BackupController {
  _Restores(super.ref);

  final restored = <RestoreOption>[];

  @override
  Future<void> restore(
    RestoreOption option, {
    bool fromSibling = false,
  }) async => restored.add(option);
}

void main() {
  late Directory home;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('flint_backup_leave');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => home.path,
        );
  });
  tearDownAll(() => home.delete(recursive: true));

  testWidgets('each opening of the page checks the server anew', (
    tester,
  ) async {
    var clients = 0;
    final container = await pumpSettings(
      tester,
      const SizedBox(),
      overrides: {
        davLastBackupProvider: davLastBackupProvider.overrideWith(
          (_) async => null,
        ),
        davClientProvider: davClientProvider.overrideWith((_, _) {
          clients++;
          return _Dav();
        }),
      },
    );
    container.read(davSettingProvider.notifier).value = const DAVProps(
      uri: 'https://dav.example',
      user: 'me',
      password: 'made-up',
    );
    final navigator = uiHost.navigatorKey.currentState!;
    for (var i = 0; i < 2; i++) {
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const BackupView()),
        ),
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
    }

    expect(clients, 2);
  });

  testWidgets('leaving the page while the copy downloads does not stop the '
      'restore', (tester) async {
    final dav = _Dav();
    final container = await pumpSettings(
      tester,
      const BackupView(),
      overrides: {
        davLastBackupProvider: davLastBackupProvider.overrideWith(
          (_) async => null,
        ),
        davClientProvider: davClientProvider.overrideWith((_, _) => dav),
        backupControllerProvider: backupControllerProvider.overrideWith(
          _Restores.new,
        ),
      },
    );
    final restores = container.read(backupControllerProvider) as _Restores;
    container.read(davSettingProvider.notifier).value = const DAVProps(
      uri: 'https://dav.example',
      user: 'me',
      password: 'made-up',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Restore from WebDAV'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Everything'));
    await tester.pump();

    // Away from the page, the graph kept.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SizedBox()),
      ),
    );
    expect(find.byType(BackupView), findsNothing);

    dav.download.complete();
    // The download, the archive's test and the restore touch real files:
    // real time and frames in turn until it is through.
    for (var i = 0; i < 20 && restores.restored.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(restores.restored, [RestoreOption.all]);
  });
}
