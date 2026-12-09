import 'package:flint/common/num.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/common.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The update: what is new and «Установить», its download and install, or
/// that the app is up to date.
Future<void> showUpdateDialog(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: context.iskra.scrim,
  builder: (_) => const UpdateDialog(),
);

class UpdateDialog extends ConsumerWidget {
  const UpdateDialog({super.key});

  Future<void> _install(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    await ref
        .read(appUpdateProvider.notifier)
        .startInstall(
          confirmInstallPermission: () async {
            if (!context.mounted) return false;
            return showIskraDialog(
              context: context,
              title: l10n.updatePermissionTitle,
              text: l10n.updatePermissionBody,
              confirmLabel: l10n.updateOpenSettings,
            );
          },
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final update = ref.watch(appUpdateProvider);
    final notifier = ref.read(appUpdateProvider.notifier);
    final release = update.latest;
    final error = update.error;
    void close() => Navigator.of(context).pop();
    if (release == null) {
      return IskraDialog(
        title: l10n.updates,
        content: Text(
          error ?? l10n.upToDate,
          style: IskraType.bodyS.copyWith(
            color: error != null ? t.danger : t.text2,
          ),
        ),
        actions: [
          if (error != null && !update.isBusy)
            IskraButton.text(
              label: l10n.checkForUpdates,
              onPressed: () => notifier.checkForUpdates(manual: true),
            ),
          IskraButton.primary(label: l10n.confirm, onPressed: close),
        ],
      );
    }
    final downloading = update.stage == UpdateStage.downloading;
    final installing = update.stage == UpdateStage.installing;
    final caption = IskraType.caption.copyWith(color: t.text2);
    return IskraDialog(
      title: l10n.updateAvailable(release.version),
      text:
          '${globalState.packageInfo.version} → ${release.version}'
          '${release.size > 0 ? ' · ${release.size.traffic.show}' : ''}',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (release.notes.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: SelectableText(
                  release.notes,
                  style: IskraType.bodyS.copyWith(color: t.text),
                ),
              ),
            ),
          if (downloading || installing) ...[
            const SizedBox(height: IskraSpace.s4),
            LinearProgressIndicator(
              value: update.downloadProgress,
              color: t.accent,
              backgroundColor: t.raised,
              borderRadius: IskraRadius.all(IskraRadius.pill),
            ),
            const SizedBox(height: IskraSpace.s2),
            Text(
              downloading
                  ? (update.downloadTotal > 0
                        ? '${l10n.updateDownloading} '
                              '${update.downloadReceived.traffic.show} / '
                              '${update.downloadTotal.traffic.show}'
                        : l10n.updateDownloading)
                  : l10n.updateInstalling,
              style: caption,
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: IskraSpace.s3),
            Text(error, style: caption.copyWith(color: t.danger)),
          ],
        ],
      ),
      actions: [
        if (downloading)
          IskraButton.text(
            label: l10n.actionCancel,
            onPressed: notifier.cancelDownload,
          )
        else if (!installing) ...[
          IskraButton.text(label: l10n.updateLater, onPressed: close),
          IskraButton.primary(
            label: l10n.updateInstall,
            onPressed: () => _install(context, ref),
          ),
        ],
      ],
    );
  }
}
