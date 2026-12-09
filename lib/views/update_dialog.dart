import 'package:flint/common/common.dart';
import 'package:flint/models/common.dart';
import 'package:flint/state.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _formatMb(int bytes) => bytes.traffic.show;

Future<void> showUpdateDialog(BuildContext context) async {
  await globalState.showCommonDialog<void>(
    context: context,
    child: const _UpdateDialog(),
  );
}

class _UpdateDialog extends ConsumerWidget {
  const _UpdateDialog();

  Future<void> _startInstall(BuildContext context, WidgetRef ref) async {
    await ref
        .read(appUpdateProvider.notifier)
        .startInstall(
          confirmInstallPermission: () async {
            if (!context.mounted) return false;
            final allow = await globalState.showMessage(
              context: context,
              title: appLocalizations.updatePermissionTitle,
              message: TextSpan(text: appLocalizations.updatePermissionBody),
              confirmText: appLocalizations.updateOpenSettings,
            );
            return allow == true;
          },
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final release = update.latest;
    if (release == null) {
      return CommonDialog(
        title: appLocalizations.updates,
        actions: [
          if (update.error != null && !update.isBusy)
            TextButton(
              onPressed: () => ref
                  .read(appUpdateProvider.notifier)
                  .checkForUpdates(manual: true),
              child: Text(appLocalizations.checkForUpdates),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Text(
          update.error ?? appLocalizations.upToDate,
          style: update.error != null
              ? TextStyle(color: context.colorScheme.error)
              : null,
        ),
      );
    }

    final scheme = context.colorScheme;
    final progress = update.downloadProgress;
    final isDownloading = update.stage == UpdateStage.downloading;
    final isInstalling = update.stage == UpdateStage.installing;
    final versionLine =
        '${globalState.packageInfo.version} → ${release.version}'
        '${release.size > 0 ? ' · ${_formatMb(release.size)}' : ''}';

    return CommonDialog(
      title: appLocalizations.updateAvailable(release.version),
      actions: [
        if (isDownloading)
          TextButton(
            onPressed: () =>
                ref.read(appUpdateProvider.notifier).cancelDownload(),
            child: Text(appLocalizations.cancel),
          )
        else if (!isInstalling) ...[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(appLocalizations.updateLater),
          ),
          TextButton(
            onPressed: () => _startInstall(context, ref),
            child: Text(appLocalizations.updateInstall),
          ),
        ],
      ],
      child: SizedBox(
        width: dialogCommonWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              versionLine,
              style: context.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (release.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: SelectableText(
                    release.notes,
                    style: context.textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
            if (isDownloading || isInstalling) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                isDownloading
                    ? (update.downloadTotal > 0
                          ? '${appLocalizations.updateDownloading} '
                                '${_formatMb(update.downloadReceived)} / '
                                '${_formatMb(update.downloadTotal)}'
                          : appLocalizations.updateDownloading)
                    : appLocalizations.updateInstalling,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (update.error != null) ...[
              const SizedBox(height: 12),
              Text(
                update.error!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
