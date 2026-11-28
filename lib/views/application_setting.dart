import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/state.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/views/update_dialog.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CloseConnectionsItem extends ConsumerWidget {
  const CloseConnectionsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final closeConnections = ref.watch(
      appSettingProvider.select((state) => state.closeConnections),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoCloseConnections),
      subtitle: Text(appLocalizations.autoCloseConnectionsDesc),
      delegate: SwitchDelegate(
        value: closeConnections,
        onChanged: (value) async {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(closeConnections: value));
        },
      ),
    );
  }
}

class MinimizeItem extends ConsumerWidget {
  const MinimizeItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minimizeOnExit = ref.watch(
      appSettingProvider.select((state) => state.minimizeOnExit),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.minimizeOnExit),
      subtitle: Text(appLocalizations.minimizeOnExitDesc),
      delegate: SwitchDelegate(
        value: minimizeOnExit,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(minimizeOnExit: value));
        },
      ),
    );
  }
}

class AutoRunItem extends ConsumerWidget {
  const AutoRunItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoRun = ref.watch(
      appSettingProvider.select((state) => state.autoRun),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoRun),
      subtitle: Text(appLocalizations.autoRunDesc),
      delegate: SwitchDelegate(
        value: autoRun,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(autoRun: value));
        },
      ),
    );
  }
}

class AnimateTabItem extends ConsumerWidget {
  const AnimateTabItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAnimateToPage = ref.watch(
      appSettingProvider.select((state) => state.isAnimateToPage),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.tabAnimation),
      subtitle: Text(appLocalizations.tabAnimationDesc),
      delegate: SwitchDelegate(
        value: isAnimateToPage,
        onChanged: (value) {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(isAnimateToPage: value));
        },
      ),
    );
  }
}

class ClearDataItem extends ConsumerWidget {
  const ClearDataItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListItem(
      leading: const Icon(Icons.delete_forever_outlined),
      title: Text(context.appLocalizations.clearData),
      onTap: () async {
        final res = await globalState.showMessage(
          message: TextSpan(text: context.appLocalizations.confirmClearAllData),
        );
        if (res != true) return;
        await appController.handleClear();
      },
    );
  }
}

class _CheckUpdateItem extends ConsumerWidget {
  const _CheckUpdateItem();

  Future<void> _runManualCheck(BuildContext context, WidgetRef ref) async {
    final found = await ref
        .read(appUpdateProvider.notifier)
        .checkForUpdates(manual: true);
    if (!context.mounted) return;
    if (found != null) {
      await showUpdateDialog(context);
    } else if (ref.read(appUpdateProvider).error == null) {
      context.showNotifier(appLocalizations.upToDate);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final release = update.latest;

    if (!update.enabled) {
      return ListItem(
        title: Text(appLocalizations.checkForUpdates),
        subtitle: Text(appLocalizations.updateReleaseBuildsOnly),
      );
    }

    final progress = update.downloadProgress;
    final checkSubtitle = switch (update.stage) {
      UpdateStage.checking => appLocalizations.checkingForUpdates,
      _ =>
        update.error ??
            (release == null && update.lastCheckedAt != null
                ? appLocalizations.upToDate
                : globalState.packageInfo.version),
    };

    final checkTile = ListItem(
      title: Text(appLocalizations.checkForUpdates),
      subtitle: Text(
        checkSubtitle,
        style: update.error != null
            ? TextStyle(color: context.colorScheme.error)
            : null,
      ),
      trailing: update.stage == UpdateStage.checking
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.refresh),
      onTap: update.isBusy ? null : () => _runManualCheck(context, ref),
    );

    if (release == null) return checkTile;

    final installSubtitle = switch (update.stage) {
      UpdateStage.downloading =>
        progress != null
            ? '${appLocalizations.updateDownloading} ${(progress * 100).round()}%'
            : appLocalizations.updateDownloading,
      UpdateStage.installing => appLocalizations.updateInstalling,
      _ => appLocalizations.updateTapToInstall,
    };
    final installing =
        update.stage == UpdateStage.downloading ||
        update.stage == UpdateStage.installing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem(
          title: Text(appLocalizations.updateToVersion(release.version)),
          subtitle: Text(installSubtitle),
          trailing: installing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  Icons.system_update_outlined,
                  color: context.colorScheme.primary,
                ),
          onTap: () => showUpdateDialog(context),
        ),
        checkTile,
      ],
    );
  }
}

class _AutoCheckUpdateItem extends ConsumerWidget {
  const _AutoCheckUpdateItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoCheck = ref.watch(
      appSettingProvider.select((state) => state.autoCheckUpdate),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoCheckUpdates),
      subtitle: Text(appLocalizations.autoCheckUpdatesDesc),
      delegate: SwitchDelegate(
        value: autoCheck,
        onChanged: (value) {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(autoCheckUpdate: value));
        },
      ),
    );
  }
}

class ApplicationSettingView extends ConsumerWidget {
  const ApplicationSettingView({super.key});

  String getLocaleString(Locale? locale) {
    if (locale == null) return appLocalizations.defaultText;
    return localeDisplayName(locale.toString());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateEnabled = ref.watch(appUpdateProvider.select((s) => s.enabled));
    final items = <Widget>[
      ...generateSection(
        title: appLocalizations.launchAndBackground,
        items: const [AutoRunItem(), MinimizeItem()],
      ),
      ...generateSection(
        title: appLocalizations.connection,
        items: const [CloseConnectionsItem()],
      ),
      ...generateSection(
        title: appLocalizations.userInterface,
        items: const [AnimateTabItem()],
      ),
      ...generateSection(
        title: appLocalizations.updates,
        items: [
          const _CheckUpdateItem(),
          if (updateEnabled) const _AutoCheckUpdateItem(),
        ],
      ),
      ...generateSection(
        title: appLocalizations.resetSection,
        items: const [ClearDataItem()],
      ),
    ];
    return BaseScaffold(
      title: appLocalizations.generalSettings,
      body: ListView.builder(
        itemBuilder: (_, index) => items[index],
        itemCount: items.length,
      ),
    );
  }
}
