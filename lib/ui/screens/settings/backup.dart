import 'dart:async';
import 'dart:io';

import 'package:flint/controllers/backup_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/common/dav_client.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'widgets.dart';

/// Back to the defaults of «Резервные копии»; the WebDAV binding stays.
void resetBackup(WidgetRef ref) {
  ref
      .read(appSettingProvider.notifier)
      .update(
        (s) => s.copyWith(
          restoreStrategy: RestoreStrategy.compatible,
          includeDavCredsInBackup: false,
        ),
      );
}

/// Backups to WebDAV and to a file, how a restore treats what is here, and
/// moving data over from the other build.
class BackupView extends ConsumerStatefulWidget {
  const BackupView({super.key});

  @override
  ConsumerState<BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends ConsumerState<BackupView> {
  DAVClient? _client;
  DAVProps? _clientFor;

  DAVClient? _clientOf(DAVProps? dav) {
    if (dav != _clientFor) {
      _clientFor = dav;
      _client = dav == null ? null : DAVClient(dav);
    }
    return _client;
  }

  AppLocalizations get _l => AppLocalizations.of(context);

  void _done(String message) {
    if (mounted) showIskraToast(context, message);
  }

  Future<RestoreOption?> _askWhat() {
    return showIskraSheet<RestoreOption>(
      context: context,
      title: _l.setRestoreWhatTitle,
      builder: (ctx) => Column(
        spacing: IskraSpace.s3,
        children: [
          IskraOption(
            title: _l.setRestoreAll,
            subtitle: _l.setRestoreAllDesc,
            selected: false,
            onTap: () => Navigator.of(ctx).pop(RestoreOption.all),
          ),
          IskraOption(
            title: _l.setRestoreProfiles,
            subtitle: _l.setRestoreProfilesDesc,
            selected: false,
            onTap: () => Navigator.of(ctx).pop(RestoreOption.onlyProfiles),
          ),
        ],
      ),
    );
  }

  Future<String?> _passphrase({required bool confirm}) async {
    final l = _l;
    final values = await showSetFormDialog(
      context,
      title: confirm ? l.setPassphraseBackupTitle : l.setPassphraseRestoreTitle,
      text: confirm ? l.setPassphraseBackupText : null,
      confirmLabel: l.actionDone,
      fields: [
        // Taken exactly as typed: a backup made with spaces around its
        // password opens only with them.
        SetField(
          label: l.setPassphrase,
          obscure: true,
          trim: false,
          validator: (v) => v.isEmpty ? l.setErrorEmpty : null,
        ),
        if (confirm)
          SetField(
            label: l.setPassphraseRepeat,
            obscure: true,
            trim: false,
            sameAs: 0,
            sameAsError: l.setErrorPassphraseMismatch,
          ),
      ],
    );
    return values?.first;
  }

  Future<String?> _passphraseIfEncrypted() async {
    final format = await detectBackupFormat(await appPath.backupFilePath);
    if (!format.encrypted) return '';
    // The page may be gone by now: no context to ask on, so no restore.
    if (!mounted) return null;
    return _passphrase(confirm: false);
  }

  Future<void> _decryptAndRestore(
    RestoreOption option,
    String passphrase,
  ) async {
    final path = await appPath.backupFilePath;
    final decrypted = decryptedBackupPath(path);
    await tellingRefusal(() async {
      if (await decryptBackupFileTask(path, decrypted, passphrase)) {
        await File(decrypted).rename(path);
      }
    });
    await ref.read(backupControllerProvider).restore(option);
  }

  Future<bool?> _run(Future<bool> Function() action, String title) {
    return uiHost.loadingRun<bool>(
      action,
      loading: ref.read(loadingProvider(LoadingTag.backup_restore).notifier),
      title: title,
    );
  }

  Future<void> _backupToDav(DAVClient client) async {
    // Read before the first await: the page may be gone after it.
    final l = _l;
    final passphrase = await _passphrase(confirm: true);
    if (passphrase == null || passphrase.isEmpty) return;
    final ok = await _run(() async {
      final path = await ref.read(backupControllerProvider).backup();
      if (path.isEmpty) return false;
      final encrypted = '$path.enc';
      try {
        await encryptBackupFileTask(path, encrypted, passphrase);
        return await client.backup(encrypted);
      } finally {
        await File(encrypted).safeDelete();
      }
    }, l.setBackupMake);
    if (ok == true && mounted) ref.invalidate(davLastBackupProvider);
    if (ok == true) _done(l.setBackupDone);
  }

  Future<void> _restoreFromDav(DAVClient client) async {
    // Read before the first await: the page may be gone after it.
    final l = _l;
    final option = await _askWhat();
    if (option == null) return;
    await withBackupArchive(await appPath.backupFilePath, () async {
      final downloaded = await _run(() async {
        await client.restore();
        return true;
      }, l.setWebdavRestore);
      if (downloaded != true) return;
      final passphrase = await _passphraseIfEncrypted();
      if (passphrase == null) return;
      final ok = await _run(() async {
        await _decryptAndRestore(option, passphrase);
        return true;
      }, l.setWebdavRestore);
      if (ok == true) _done(l.setRestoreDone);
    });
  }

  Future<void> _backupToFile() async {
    // Read before the first await: the page may be gone after it.
    final l = _l;
    final ok = await _run(() async {
      final path = await ref.read(backupControllerProvider).backup();
      if (path.isEmpty) return false;
      return picker.saveFileWithPath(utils.getBackupFileName(), path);
    }, l.setBackupMake);
    if (ok == true) _done(l.setBackupDone);
  }

  Future<void> _restoreFromFile() async {
    // Read before the first await: the page may be gone after it.
    final l = _l;
    final option = await _askWhat();
    if (option == null) return;
    final target = await appPath.backupFilePath;
    await withBackupArchive(target, () async {
      final picked = await uiHost.safeRun(() => picker.pickFileTo(target));
      if (picked != true) return;
      final passphrase = await _passphraseIfEncrypted();
      if (passphrase == null) return;
      final ok = await _run(() async {
        await _decryptAndRestore(option, passphrase);
        return true;
      }, l.setBackupRestoreFile);
      if (ok == true) _done(l.setRestoreDone);
    });
  }

  Future<void> _transfer(String sibling) async {
    final l = _l;
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.download,
      title: l.transferFrom(sibling),
      text: l.transferConfirm(sibling),
      confirmLabel: l.setTransferAction,
    );
    if (!ok) return;
    final res = await uiHost.loadingRun<bool>(
      ref.read(backupControllerProvider).transferFromSibling,
      loading: ref.read(loadingProvider(LoadingTag.backup_restore).notifier),
      title: l.transferFrom(sibling),
    );
    if (res == true) _done(l.transferSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final dav = ref.watch(davSettingProvider);
    final client = _clientOf(dav);
    final busy = ref.watch(loadingProvider(LoadingTag.backup_restore));
    final strategy = ref.watch(
      appSettingProvider.select((s) => s.restoreStrategy),
    );
    final includeDav = ref.watch(
      appSettingProvider.select((s) => s.includeDavCredsInBackup),
    );
    final sibling = ref.watch(siblingBuildProvider).value;
    final t = context.iskra;
    return SettingsPage(
      title: l.setBackup,
      onReset: () => resetBackup(ref),
      resetText: l.setBackupResetText,
      children: [
        if (busy) const LinearProgressIndicator(minHeight: 2),
        SectionHeader(l.setSectionWebdav, first: true),
        IskraCard(
          padding: const EdgeInsets.all(IskraSpace.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: IskraSpace.s3,
                children: [
                  const IskraIconPlate(icon: IskraIcons.backup),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dav == null ? l.setWebdavNotBound : dav.user,
                          style: IskraType.bodyL.copyWith(color: t.text),
                        ),
                        if (dav == null)
                          Text(
                            l.setWebdavHint,
                            style: IskraType.caption.copyWith(color: t.text2),
                          )
                        else ...[
                          _DavStatus(client: client!, uri: dav.uri),
                          if (ref.watch(davLastBackupProvider).value
                              case final last?)
                            Text(
                              l.setWebdavLastBackup(last.lastUpdateTimeDesc),
                              style: IskraType.caption.copyWith(color: t.text2),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: IskraSpace.s3),
              if (dav == null)
                IskraButton.secondary(
                  label: l.setWebdavBind,
                  icon: IskraIcons.link,
                  expand: true,
                  onPressed: () => showWebDavSheet(context),
                )
              else
                Wrap(
                  spacing: IskraSpace.s2,
                  runSpacing: IskraSpace.s2,
                  children: [
                    IskraButton.secondary(
                      label: l.setWebdavBackup,
                      icon: IskraIcons.upload,
                      onPressed: busy ? null : () => _backupToDav(client!),
                    ),
                    IskraButton.secondary(
                      label: l.setWebdavRestore,
                      icon: IskraIcons.download,
                      onPressed: busy ? null : () => _restoreFromDav(client!),
                    ),
                    IskraButton.text(
                      label: l.setWebdavEdit,
                      icon: IskraIcons.edit,
                      onPressed: () => showWebDavSheet(context, dav: dav),
                    ),
                  ],
                ),
            ],
          ),
        ),
        SectionHeader(l.setSectionPhone),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: IskraSpace.s2,
          children: [
            IskraButton.primary(
              label: l.setBackupMake,
              icon: IskraIcons.upload,
              expand: true,
              busy: busy,
              onPressed: _backupToFile,
            ),
            IskraButton.secondary(
              label: l.setBackupRestoreFile,
              icon: IskraIcons.file,
              expand: true,
              onPressed: busy ? null : _restoreFromFile,
            ),
          ],
        ),
        SectionHeader(l.setSectionRestore),
        IskraSegmented<RestoreStrategy>(
          segments: [
            IskraSegment(
              value: RestoreStrategy.compatible,
              label: l.setRestoreMerge,
            ),
            IskraSegment(
              value: RestoreStrategy.override,
              label: l.setRestoreReplace,
            ),
          ],
          value: strategy,
          onChanged: (v) => ref
              .read(appSettingProvider.notifier)
              .update((s) => s.copyWith(restoreStrategy: v)),
          hint: l.setRestoreHint,
        ),
        const SizedBox(height: IskraSpace.s4),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setIncludeDav,
              subtitle: l.setIncludeDavWarn,
              trailing: IskraTrailing.switcher(
                value: includeDav,
                onChanged: (v) => ref
                    .read(appSettingProvider.notifier)
                    .update((s) => s.copyWith(includeDavCredsInBackup: v)),
              ),
            ),
            if (sibling != null)
              IskraRow(
                title: l.setTransfer,
                subtitle: l.setTransferDesc(sibling),
                trailing: const IskraTrailing.chevron(),
                onTap: busy ? null : () => _transfer(sibling),
              ),
          ],
        ),
      ],
    );
  }
}

class _DavStatus extends StatelessWidget {
  final DAVClient client;
  final String uri;

  const _DavStatus({required this.client, required this.uri});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    return FutureBuilder<bool>(
      future: client.pingCompleter.future,
      builder: (_, snapshot) {
        final done = snapshot.connectionState == ConnectionState.done;
        final online = snapshot.data == true;
        return Row(
          spacing: IskraSpace.s1_5,
          children: [
            IskraDot(
              tone: !done
                  ? IskraTone.neutral
                  : online
                  ? IskraTone.ok
                  : IskraTone.danger,
              pulse: !done,
            ),
            Flexible(
              child: Text(
                '${!done
                    ? l.setWebdavChecking
                    : online
                    ? l.setWebdavOnline
                    : l.setWebdavOffline} · $uri',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IskraType.caption.copyWith(color: t.text2),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The WebDAV server: address, login, password and file name.
Future<void> showWebDavSheet(BuildContext context, {DAVProps? dav}) {
  final l = AppLocalizations.of(context);
  return showIskraSheet<void>(
    context: context,
    title: l.setWebdavTitle,
    builder: (_) => _WebDavForm(dav: dav),
  );
}

class _WebDavForm extends ConsumerStatefulWidget {
  final DAVProps? dav;

  const _WebDavForm({required this.dav});

  @override
  ConsumerState<_WebDavForm> createState() => _WebDavFormState();
}

class _WebDavFormState extends ConsumerState<_WebDavForm> {
  late final _uri = TextEditingController(text: widget.dav?.uri);
  late final _user = TextEditingController(text: widget.dav?.user);
  late final _password = TextEditingController(text: widget.dav?.password);
  late final _file = TextEditingController(
    text: widget.dav?.fileName ?? defaultDavFileName,
  );
  bool _obscure = true;
  bool _checked = false;

  @override
  void dispose() {
    _uri.dispose();
    _user.dispose();
    _password.dispose();
    _file.dispose();
    super.dispose();
  }

  String? get _uriError =>
      _checked && !_uri.text.trim().isUrl ? context.l.setErrorUrl : null;

  String? _emptyError(TextEditingController c) =>
      _checked && c.text.trim().isEmpty ? context.l.setErrorEmpty : null;

  void _save() {
    setState(() => _checked = true);
    if (_uriError != null ||
        _emptyError(_user) != null ||
        _emptyError(_password) != null) {
      return;
    }
    final file = _file.text.trim();
    ref.read(davSettingProvider.notifier).value = DAVProps(
      uri: _uri.text.trim(),
      user: _user.text.trim(),
      password: _password.text,
      fileName: file.isEmpty ? defaultDavFileName : file,
    );
    Navigator.of(context).pop();
  }

  Future<void> _unbind() async {
    final l = context.l;
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.link,
      title: l.setWebdavUnbindConfirm,
      text: l.setWebdavUnbindText,
      confirmLabel: l.setWebdavUnbind,
      danger: true,
    );
    if (!ok || !mounted) return;
    ref.read(davSettingProvider.notifier).value = null;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s3,
      children: [
        IskraTextField(
          label: l.setWebdavAddress,
          controller: _uri,
          hint: 'https://',
          helper: l.setWebdavAddressHelp,
          error: _uriError,
          keyboardType: TextInputType.url,
          autofocus: widget.dav == null,
        ),
        IskraTextField(
          label: l.setWebdavUser,
          controller: _user,
          error: _emptyError(_user),
        ),
        IskraTextField(
          label: l.setWebdavPassword,
          controller: _password,
          obscure: _obscure,
          error: _emptyError(_password),
          trailing: IskraIconButton(
            icon: _obscure ? IskraIcons.eye : IskraIcons.eyeOff,
            tooltip: _obscure ? l.setShow : l.setHide,
            variant: IskraIconButtonVariant.muted,
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
        IskraTextField(label: l.setWebdavFile, controller: _file, mono: true),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: IskraSpace.s2,
          runSpacing: IskraSpace.s2,
          children: [
            if (widget.dav != null)
              IskraButton.text(label: l.setWebdavUnbind, onPressed: _unbind),
            IskraButton.text(
              label: l.actionCancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            IskraButton.primary(label: l.actionSave, onPressed: _save),
          ],
        ),
      ],
    );
  }
}

extension on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}
