import 'dart:io';
import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/common/dav_client.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/transfer.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/state.dart';
import 'package:flint/views/backup_and_restore_dialogs.dart';
import 'package:flint/widgets/fade_box.dart';
import 'package:flint/widgets/input.dart';
import 'package:flint/widgets/list.dart';
import 'package:flint/widgets/scaffold.dart';
import 'package:flint/widgets/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BackupAndRestore extends ConsumerWidget {
  const BackupAndRestore({super.key});

  Future<void> _showAddWebDAV(DAVProps? dav) async {
    await globalState.showCommonDialog<String>(
      child: WebDAVFormDialog(dav: dav?.copyWith()),
    );
  }

  Future<void> _backupOnWebDAV(DAVClient client) async {
    final passphrase = await globalState.showCommonDialog<String>(
      child: const BackupPassphraseDialog(confirm: true),
    );
    if (passphrase == null || passphrase.isEmpty) return;
    final res = await appController.loadingRun<bool>(
      () async {
        final path = await appController.backup();
        if (path.isEmpty) {
          return false;
        }
        final encryptedPath = '$path.enc';
        try {
          await encryptBackupFile(path, encryptedPath, passphrase);
          return await client.backup(encryptedPath);
        } finally {
          await File(encryptedPath).safeDelete();
        }
      },
      tag: LoadingTag.backup_restore,
      title: appLocalizations.backup,
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.backup,
        message: TextSpan(text: appLocalizations.backupSuccess),
      ),
    );
  }

  Future<String?> _promptPassphraseIfEncrypted() async {
    final backupFilePath = await appPath.backupFilePath;
    final format = await detectBackupFormat(backupFilePath);
    if (!format.encrypted) return '';
    return await globalState.showCommonDialog<String>(
      child: const BackupPassphraseDialog(confirm: false),
    );
  }

  Future<void> _decryptAndRestore(
    RestoreOption option,
    String passphrase,
  ) async {
    final backupFilePath = await appPath.backupFilePath;
    final decryptedPath = '$backupFilePath.dec';
    try {
      final wasEncrypted = await decryptBackupFileIfNeeded(
        backupFilePath,
        decryptedPath,
        () async => passphrase,
      );
      if (wasEncrypted) {
        await File(decryptedPath).rename(backupFilePath);
      }
      await appController.restore(option);
    } finally {
      await File(decryptedPath).safeDelete();
    }
  }

  Future<void> _restoreOnWebDAV(
    BuildContext context,
    DAVClient client,
    RestoreOption option,
  ) async {
    final downloaded = await appController.loadingRun<bool>(
      () async {
        await client.restore();
        return true;
      },
      tag: LoadingTag.backup_restore,
      title: appLocalizations.restore,
    );
    if (downloaded != true) return;
    final passphrase = await _promptPassphraseIfEncrypted();
    if (passphrase == null) return;
    final res = await appController.loadingRun<bool>(
      () async {
        await _decryptAndRestore(option, passphrase);
        return true;
      },
      tag: LoadingTag.backup_restore,
      title: appLocalizations.restore,
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.restore,
        message: TextSpan(text: appLocalizations.restoreSuccess),
      ),
    );
  }

  Future<void> _handleRestoreOnWebDAV(
    BuildContext context,
    DAVClient client,
  ) async {
    final restoreOption = await globalState.showCommonDialog<RestoreOption>(
      child: const RestoreOptionsDialog(),
    );
    if (restoreOption == null || !context.mounted) return;
    unawaited(_restoreOnWebDAV(context, client, restoreOption));
  }

  Future<void> _backupOnLocal(BuildContext context) async {
    final res = await appController.loadingRun<bool>(
      () async {
        final path = await appController.backup();
        if (path.isEmpty) {
          return false;
        }
        final value = await picker.saveFileWithPath(
          utils.getBackupFileName(),
          path,
        );
        if (value == null) return false;
        return true;
      },
      title: appLocalizations.backup,
      tag: LoadingTag.backup_restore,
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.backup,
        message: TextSpan(text: appLocalizations.backupSuccess),
      ),
    );
  }

  Future<void> _restoreOnLocal(RestoreOption option) async {
    final file = await picker.pickerFile(withData: false);
    final path = file?.path;
    if (path == null) return;
    await File(path).safeCopy(await appPath.backupFilePath);
    final passphrase = await _promptPassphraseIfEncrypted();
    if (passphrase == null) return;
    final res = await appController.loadingRun<bool>(
      () async {
        await _decryptAndRestore(option, passphrase);
        return true;
      },
      tag: LoadingTag.backup_restore,
      title: appLocalizations.restore,
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.restore,
        message: TextSpan(text: appLocalizations.restoreSuccess),
      ),
    );
  }

  Future<void> _handleRestoreOnLocal(BuildContext context) async {
    final option = await globalState.showCommonDialog<RestoreOption>(
      child: const RestoreOptionsDialog(),
    );
    if (option == null || !context.mounted) return;
    unawaited(_restoreOnLocal(option));
  }

  void _handleChange(String? value, WidgetRef ref) {
    if (value == null) {
      return;
    }
    ref
        .read(davSettingProvider.notifier)
        .update((state) => state?.copyWith(fileName: value));
  }

  Future<void> _handleUpdateRestoreStrategy(WidgetRef ref) async {
    final restoreStrategy = ref.read(
      appSettingProvider.select((state) => state.restoreStrategy),
    );
    final res = await globalState.showCommonDialog(
      child: OptionsDialog<RestoreStrategy>(
        title: appLocalizations.restoreStrategy,
        options: RestoreStrategy.values,
        textBuilder: (mode) => mode.label,
        value: restoreStrategy,
      ),
    );
    if (res == null) {
      return;
    }
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(restoreStrategy: res));
  }

  @override
  Widget build(BuildContext context, ref) {
    final dav = ref.watch(davSettingProvider);
    final isLoading = ref.watch(loadingProvider(LoadingTag.backup_restore));
    final client = dav != null ? DAVClient(dav) : null;
    return CommonScaffold(
      isLoading: isLoading,
      title: appLocalizations.backupAndRestore,
      body: ListView(
        children: [
          ListHeader(title: appLocalizations.remote),
          if (dav == null)
            ListItem(
              leading: const Icon(Icons.account_box),
              title: Text(appLocalizations.noInfo),
              subtitle: Text(appLocalizations.pleaseBindWebDAV),
              trailing: FilledButton.tonal(
                onPressed: () {
                  _showAddWebDAV(dav);
                },
                child: Text(appLocalizations.bind),
              ),
            )
          else ...[
            ListItem(
              leading: const Icon(Icons.account_box),
              title: TooltipText(
                text: Text(
                  dav.user,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(appLocalizations.connectivity),
                    FutureBuilder<bool>(
                      future: client!.pingCompleter.future,
                      builder: (_, snapshot) {
                        return Center(
                          child: FadeThroughBox(
                            child:
                                snapshot.connectionState != ConnectionState.done
                                ? const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1,
                                    ),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: snapshot.data == true
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                    width: 12,
                                    height: 12,
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              trailing: FilledButton.tonal(
                onPressed: () {
                  _showAddWebDAV(dav);
                },
                child: Text(appLocalizations.edit),
              ),
            ),
            const SizedBox(height: 4),
            ListItem.input(
              title: Text(appLocalizations.file),
              subtitle: Text(dav.fileName),
              delegate: InputDelegate(
                title: appLocalizations.file,
                value: dav.fileName,
                resetValue: defaultDavFileName,
                onChanged: (value) {
                  _handleChange(value, ref);
                },
              ),
            ),
            ListItem(
              onTap: () {
                _backupOnWebDAV(client);
              },
              title: Text(appLocalizations.backup),
              subtitle: Text(appLocalizations.remoteBackupDesc),
            ),
            ListItem(
              onTap: () {
                _handleRestoreOnWebDAV(context, client);
              },
              title: Text(appLocalizations.restore),
              subtitle: Text(appLocalizations.restoreFromWebDAVDesc),
            ),
          ],
          ListHeader(title: appLocalizations.local),
          ListItem(
            onTap: () {
              _backupOnLocal(context);
            },
            title: Text(appLocalizations.backup),
            subtitle: Text(appLocalizations.localBackupDesc),
          ),
          ListItem(
            onTap: () {
              _handleRestoreOnLocal(context);
            },
            title: Text(appLocalizations.restore),
            subtitle: Text(appLocalizations.restoreFromFileDesc),
          ),
          const _SiblingTransfer(),
          ListHeader(title: appLocalizations.options),
          Consumer(
            builder: (_, ref, _) {
              final restoreStrategy = ref.watch(
                appSettingProvider.select((state) => state.restoreStrategy),
              );
              return ListItem(
                onTap: () {
                  _handleUpdateRestoreStrategy(ref);
                },
                title: Text(appLocalizations.restoreStrategy),
                trailing: FilledButton(
                  onPressed: () {
                    _handleUpdateRestoreStrategy(ref);
                  },
                  child: Text(restoreStrategy.label),
                ),
              );
            },
          ),
          Consumer(
            builder: (_, ref, _) {
              final include = ref.watch(
                appSettingProvider.select(
                  (state) => state.includeDavCredsInBackup,
                ),
              );
              return ListItem.switchItem(
                title: Text(appLocalizations.includeDavCredsInBackup),
                subtitle: Text(appLocalizations.includeDavCredsInBackupDesc),
                delegate: SwitchDelegate(
                  value: include,
                  onChanged: (value) async {
                    ref
                        .read(appSettingProvider.notifier)
                        .update(
                          (state) =>
                              state.copyWith(includeDavCredsInBackup: value),
                        );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Shown only while the other local build (release or dev) is installed.
class _SiblingTransfer extends StatefulWidget {
  const _SiblingTransfer();

  @override
  State<_SiblingTransfer> createState() => _SiblingTransferState();
}

class _SiblingTransferState extends State<_SiblingTransfer> {
  final _sibling = transfer?.sibling() ?? Future<String?>.value();

  Future<void> _transfer(String sibling) async {
    final confirmed = await globalState.showMessage(
      title: appLocalizations.transferFrom(sibling),
      message: TextSpan(text: appLocalizations.transferConfirm(sibling)),
    );
    if (confirmed != true) return;
    final res = await appController.loadingRun<bool>(
      appController.transferFromSibling,
      tag: LoadingTag.backup_restore,
      title: appLocalizations.transferFrom(sibling),
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.transferFrom(sibling),
        message: TextSpan(text: appLocalizations.transferSuccess),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _sibling,
      builder: (_, snapshot) {
        final sibling = snapshot.data;
        if (sibling == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListHeader(title: appLocalizations.otherBuild),
            ListItem(
              onTap: () => _transfer(sibling),
              title: Text(appLocalizations.transferFrom(sibling)),
              subtitle: Text(appLocalizations.transferFromDesc),
            ),
          ],
        );
      },
    );
  }
}
