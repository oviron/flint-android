import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/ui/screens/settings/update_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'providers.dart';
import 'widgets.dart';

/// Back to the defaults of «О программе».
void resetAbout(WidgetRef ref) {
  ref
      .read(appSettingProvider.notifier)
      .update((s) => s.copyWith(autoCheckUpdate: true, developerMode: false));
}

/// The app version and its updates, links and legal text. Seven taps on the
/// version turn on developer mode.
class AboutView extends ConsumerStatefulWidget {
  const AboutView({super.key});

  @override
  ConsumerState<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends ConsumerState<AboutView> {
  final _streak = TapStreak();

  void _tapVersion() {
    if (!_streak.tap(DateTime.now())) return;
    ref
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(developerMode: true));
    showIskraToast(
      context,
      AppLocalizations.of(context).developerModeEnableTip,
      icon: IskraIcons.bug,
    );
  }

  Future<void> _check() async {
    final found = await ref
        .read(appUpdateProvider.notifier)
        .checkForUpdates(manual: true);
    if (!mounted) return;
    if (found != null) await showUpdateDialog(context);
  }

  Future<void> _legal() {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      barrierColor: context.iskra.scrim,
      builder: (ctx) => IskraDialog(
        title: l.disclaimer,
        text: l.disclaimerDesc,
        actions: [
          IskraButton.text(
            label: l.actionClose,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final version = ref.watch(appVersionProvider);
    final update = ref.watch(appUpdateProvider);
    final autoCheck = ref.watch(
      appSettingProvider.select((s) => s.autoCheckUpdate),
    );
    const upstreamUrl = 'https://github.com/$upstreamRepository';
    Widget link(String title, String url, {String? subtitle}) => IskraRow(
      title: title,
      subtitle: subtitle,
      trailing: IskraTrailing.widget(
        IskraIcon(IskraIcons.external, size: 20, color: t.text3),
      ),
      onTap: () => globalState.openUrl(url),
    );
    return SettingsPage(
      title: l.setAbout,
      onReset: () => resetAbout(ref),
      resetText: l.setAboutResetText,
      children: [
        IskraCard(
          style: IskraCardStyle.warm,
          padding: const EdgeInsets.all(IskraSpace.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _tapVersion,
                  child: Row(
                    spacing: IskraSpace.s3,
                    children: [
                      const IskraIconPlate(
                        icon: IskraIcons.power,
                        accent: true,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appName,
                              style: IskraType.title.copyWith(color: t.text),
                            ),
                            Text(
                              l.setAppVersion(version),
                              style: IskraType.body.copyWith(color: t.text2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: IskraSpace.s3),
              Text(l.desc, style: IskraType.caption.copyWith(color: t.text2)),
            ],
          ),
        ),
        SectionHeader(l.setSectionUpdates),
        IskraCardList(
          children: [
            if (!update.enabled)
              IskraRow(
                title: l.checkForUpdates,
                subtitle: l.updateReleaseBuildsOnly,
                enabled: false,
              )
            else ...[
              if (update.latest != null)
                IskraRow(
                  icon: IskraIcons.download,
                  iconStyle: IskraRowIcon.accent,
                  title: l.updateToVersion(update.latest!.version),
                  subtitle: switch (update.stage) {
                    UpdateStage.downloading =>
                      update.downloadProgress == null
                          ? l.updateDownloading
                          : '${l.updateDownloading} ${(update.downloadProgress! * 100).round()} %',
                    UpdateStage.installing => l.updateInstalling,
                    _ => l.updateTapToInstall,
                  },
                  selected: true,
                  trailing: const IskraTrailing.chevron(),
                  onTap: () => showUpdateDialog(context),
                ),
              IskraRow(
                title: l.checkForUpdates,
                subtitle: update.stage == UpdateStage.checking
                    ? l.checkingForUpdates
                    : update.error ??
                          (update.lastCheckedAt == null
                              ? l.setUpdatesNeverChecked
                              : update.latest == null
                              ? l.upToDate
                              : null),
                trailing: IskraTrailing.widget(
                  update.stage == UpdateStage.checking
                      ? const SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(child: IskraSpinner(small: true)),
                        )
                      : IskraIconButton(
                          icon: IskraIcons.refresh,
                          tooltip: l.checkForUpdates,
                          variant: IskraIconButtonVariant.muted,
                          onPressed: update.isBusy ? null : _check,
                        ),
                ),
              ),
              IskraRow(
                title: l.autoCheckUpdates,
                subtitle: l.autoCheckUpdatesDesc,
                trailing: IskraTrailing.switcher(
                  value: autoCheck,
                  onChanged: (v) => ref
                      .read(appSettingProvider.notifier)
                      .update((s) => s.copyWith(autoCheckUpdate: v)),
                ),
              ),
            ],
          ],
        ),
        SectionHeader(l.setSectionLinks),
        IskraCardList(
          children: [
            link(l.releases, 'https://github.com/$repository/releases'),
            link(l.setSourceCode, 'https://github.com/$repository'),
            link(
              l.license,
              'https://github.com/$repository/blob/main/LICENSE',
              subtitle: 'GNU GPL-3.0',
            ),
            IskraRow(
              title: l.legalAndDisclaimer,
              trailing: const IskraTrailing.chevron(),
              onTap: _legal,
            ),
          ],
        ),
        Semantics(
          link: true,
          linkUrl: Uri.parse(upstreamUrl),
          child: InkWell(
            onTap: () => globalState.openUrl(upstreamUrl),
            child: SetHint(
              l.forkOf(upstreamRepository),
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.s1,
                IskraSpace.s3,
                IskraSpace.s1,
                IskraSpace.s1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
