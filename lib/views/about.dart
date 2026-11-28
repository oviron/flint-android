import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/state.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/views/update_dialog.dart';
import 'package:flint/widgets/list.dart';
import 'package:flint/widgets/scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AboutView extends StatefulWidget {
  const AboutView({super.key});

  @override
  State<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends State<AboutView> {
  bool _pirateIcon = false;

  @override
  void initState() {
    super.initState();
    _loadIcon();
  }

  Future<void> _loadIcon() async {
    final enabled = await app?.isPirateIconEnabled() ?? false;
    if (!mounted) return;
    setState(() => _pirateIcon = enabled);
  }

  List<Widget> _buildUpdateSection(BuildContext context) {
    return generateSection(
      separated: false,
      title: appLocalizations.updates,
      items: const [_CheckUpdateItem(), _AutoCheckUpdateItem()],
    );
  }

  List<Widget> _buildMoreSection(BuildContext context) {
    return generateSection(
      separated: false,
      title: appLocalizations.more,
      items: [
        ListItem(
          title: Text(appLocalizations.releases),
          onTap: () {
            globalState.openUrl('https://github.com/$repository/releases');
          },
          trailing: const Icon(Icons.launch),
        ),
        ListItem(
          title: Text(appLocalizations.project),
          onTap: () {
            globalState.openUrl('https://github.com/$repository');
          },
          trailing: const Icon(Icons.launch),
        ),
        ListItem(
          title: Text(appLocalizations.license),
          subtitle: const Text('GNU GPL-3.0'),
          onTap: () {
            globalState.openUrl(
              'https://github.com/$repository/blob/main/LICENSE',
            );
          },
          trailing: const Icon(Icons.launch),
        ),
      ],
    );
  }

  Widget _buildUpstreamNote(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 16),
      child: InkWell(
        onTap: () {
          globalState.openUrl('https://github.com/$upstreamRepository');
        },
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(
            appLocalizations.forkOf(upstreamRepository),
            style: context.textTheme.bodySmall?.toLight,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ListItem(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer(
              builder: (_, ref, _) {
                return _DeveloperModeDetector(
                  child: Wrap(
                    spacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          _pirateIcon
                              ? 'assets/images/icon_pirate.png'
                              : 'assets/images/icon.png',
                          width: 64,
                          height: 64,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            globalState.packageInfo.version,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ],
                  ),
                  onEnterDeveloperMode: () {
                    ref
                        .read(appSettingProvider.notifier)
                        .update((state) => state.copyWith(developerMode: true));
                    context.showNotifier(
                      appLocalizations.developerModeEnableTip,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              appLocalizations.desc,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ..._buildUpdateSection(context),
      ..._buildMoreSection(context),
      _buildUpstreamNote(context),
    ];
    return BaseScaffold(
      title: appLocalizations.about,
      body: Padding(
        padding: kMaterialListPadding.copyWith(top: 16, bottom: 16),
        child: generateListView(items),
      ),
    );
  }
}

class _DeveloperModeDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;

  const _DeveloperModeDetector({
    required this.child,
    required this.onEnterDeveloperMode,
  });

  @override
  State<_DeveloperModeDetector> createState() => _DeveloperModeDetectorState();
}

class _DeveloperModeDetectorState extends State<_DeveloperModeDetector> {
  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    if (_counter >= 5) {
      widget.onEnterDeveloperMode();
      _resetCounter();
    } else {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 1), _resetCounter);
    }
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _handleTap, child: widget.child);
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
    final enabled = ref.watch(appUpdateProvider.select((s) => s.enabled));
    if (!enabled) return const SizedBox.shrink();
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
