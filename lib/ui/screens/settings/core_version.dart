import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';

/// Which core :remote really runs; the selection alone does not say it.
String runningCoreLabel(RunningCore running, String? bundled) =>
    switch (running.source) {
      RunningCoreSource.selected => libVersionFromDir(
        running.selectedDir ?? '',
      ),
      RunningCoreSource.bundled =>
        bundled != null && bundled.isNotEmpty
            ? '${appLocalizations.libBundledShort} · v$bundled'
            : appLocalizations.libBundled,
      RunningCoreSource.unknown => appLocalizations.libRunningUnknown,
    };

/// Why the selected core is not the one running, plus when and why it failed
/// to load (time first: the reason can be long); null when nothing is wrong.
({String title, String? detail})? runningCoreProblem(RunningCore running) {
  if (running.selectionFailed) {
    return (
      title: appLocalizations.libNotAttached(
        libVersionFromDir(running.selectedDir ?? ''),
      ),
      detail: null,
    );
  }
  final failure = running.loadFailure;
  if (failure == null) return null;
  return (
    title: appLocalizations.libLoadFailed(failure.version),
    detail: [?failure.at?.lastUpdateTimeDesc, failure.reason].join(' · '),
  );
}

/// "v0.3.14-compat.2 · running", or the version that will run.
String coreVersionSummary(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final running = ref.watch(runningCoreProvider).value;
  final bundledMap =
      ref.watch(libraryBundledVersionsProvider).value ?? const {};
  final label = activeCoreLabel(
    running: running,
    bundledVersions: bundledMap,
    selectedEngine: ref.watch(selectedEngineProvider).value,
  );
  final bundled = bundledMap[label];
  if (running != null) {
    return l.setCoreRunningSummary(runningCoreLabel(running, bundled));
  }
  final active =
      (ref.watch(activeLibraryDirsProvider).value ?? const {})[label];
  if (active != null) return libVersionFromDir(active);
  return bundled == null || bundled.isEmpty ? l.libBundled : 'v$bundled';
}

/// The core: what runs, what is installed, what can be downloaded, and the
/// way back to the bundled one.
class CoreVersionView extends ConsumerStatefulWidget {
  const CoreVersionView({super.key});

  @override
  ConsumerState<CoreVersionView> createState() => _CoreVersionViewState();
}

class _CoreVersionViewState extends ConsumerState<CoreVersionView> {
  final Set<String> _busy = {};

  LibraryController get _controller =>
      ref.read(libraryControllerProvider.notifier);

  Future<void> _guard(String key, Future<void> Function() action) async {
    if (_busy.isNotEmpty) return;
    setState(() => _busy.add(key));
    try {
      await action();
    } catch (e) {
      if (mounted) {
        showIskraToast(
          context,
          errorText(e),
          icon: IskraIcons.error,
          tone: IskraTone.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  Future<bool> _confirmSwitch() {
    final l = AppLocalizations.of(context);
    return showIskraDialog(
      context: context,
      icon: IskraIcons.chip,
      title: l.libSwitchTitle,
      text: l.libSwitchBody,
      confirmLabel: l.libUse,
    );
  }

  /// [confirm] is off for the ⋮ "Reset", which has asked already.
  Future<void> _resetToBundled(String label, {bool confirm = true}) =>
      _guard('reset', () async {
        if (confirm && !await _confirmSwitch()) return;
        if (!mounted) return;
        await _controller.resetToBundled(
          label,
          wasRunning: ref.read(isStartProvider),
        );
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final running = ref.watch(runningCoreProvider).value;
    final bundledMap =
        ref.watch(libraryBundledVersionsProvider).value ?? const {};
    final selectedEngine = ref.watch(selectedEngineProvider).value;
    final label = activeCoreLabel(
      running: running,
      bundledVersions: bundledMap,
      selectedEngine: selectedEngine,
    );
    final hasBothEngines =
        bundledMap.containsKey(kLibConcord) &&
        bundledMap.containsKey(kLibMihomo);
    final expected = ref.watch(libraryExpectedAbiProvider).value ?? const {};
    final deviceAbi = ref.watch(libraryDeviceAbiProvider).value ?? '';
    final active =
        (ref.watch(activeLibraryDirsProvider).value ?? const {})[label];
    final installed = (ref.watch(installedLibrariesProvider).value ?? const [])
        .where((e) => e.label == label)
        .toList();
    final bundled = bundledMap[label];
    final releases = ref.watch(libraryReleasesProvider(label));
    final problem = running == null ? null : runningCoreProblem(running);
    final installedVersions = installed.map((e) => e.version).toSet();
    final busy = _busy.isNotEmpty;
    final bundledLabel = bundled == null || bundled.isEmpty
        ? l.libBundled
        : 'v$bundled';
    return SettingsPage(
      title: l.setCoreVersion,
      onReset: active == null
          ? null
          : () => _resetToBundled(label, confirm: false),
      resetText: l.setCoreRestoreBundledDesc,
      actions: [
        IskraIconButton(
          icon: IskraIcons.refresh,
          tooltip: l.setCoreCheckVersions,
          onPressed: () => ref.invalidate(libraryReleasesProvider(label)),
        ),
      ],
      children: [
        if (hasBothEngines) ...[
          IskraCard(
            padding: const EdgeInsets.all(IskraSpace.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Engine', style: IskraType.label.copyWith(color: t.text2)),
                const SizedBox(height: IskraSpace.s2),
                IskraSegmented<String>(
                  segments: const [
                    IskraSegment(value: kLibConcord, label: 'Concord'),
                    IskraSegment(value: kLibMihomo, label: 'Mihomo'),
                  ],
                  value: selectedEngine ?? label,
                  onChanged: busy
                      ? null
                      : (next) {
                          if (next == (selectedEngine ?? label)) return;
                          _guard('engine-$next', () async {
                            if (!await _confirmSwitch()) return;
                            if (!mounted) return;
                            await _controller.switchEngine(
                              next,
                              wasRunning: ref.read(isStartProvider),
                            );
                          });
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: IskraSpace.s3),
        ],
        IskraCard(
          padding: const EdgeInsets.all(IskraSpace.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: running == null
                          ? IskraBadge(l.setCoreStopped)
                          : problem != null
                          ? IskraBadge(
                              l.setCoreProblem,
                              icon: IskraIcons.error,
                              tone: IskraTone.danger,
                            )
                          : IskraBadge(
                              l.libRunning,
                              icon: IskraIcons.checkCircle,
                              tone: IskraTone.ok,
                            ),
                    ),
                  ),
                  if (running?.loadFailure != null)
                    IskraIconButton(
                      icon: IskraIcons.close,
                      tooltip: l.actionClose,
                      variant: IskraIconButtonVariant.muted,
                      onPressed: () => _controller.dismissLoadFailure(label),
                    ),
                ],
              ),
              const SizedBox(height: IskraSpace.s3),
              Text(
                running != null
                    ? runningCoreLabel(running, bundled)
                    : active != null
                    ? libVersionFromDir(active)
                    : bundledLabel,
                style: IskraType.title.copyWith(color: t.text),
              ),
              const SizedBox(height: IskraSpace.s1),
              Text(
                problem != null
                    ? [problem.title, ?problem.detail].join('\n')
                    : running == null
                    ? l.setCoreStoppedHint
                    : l.setCoreMatch,
                style: IskraType.caption.copyWith(
                  color: problem != null ? t.danger : t.text2,
                ),
              ),
            ],
          ),
        ),
        SectionHeader(l.setSectionInstalled),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.chip,
              title: bundledLabel,
              subtitle: l.libBundledShort,
              selected: active == null,
              trailing: active == null
                  ? IskraTrailing.widget(
                      IskraBadge(l.libInUse, tone: IskraTone.accent),
                    )
                  : null,
            ),
            for (final lib in installed)
              IskraRow(
                icon: IskraIcons.download,
                title: 'v${lib.version}',
                subtitle: lib.sizeBytes.traffic.show,
                selected: active == lib.dir,
                trailing: active == lib.dir
                    ? IskraTrailing.widget(
                        IskraBadge(l.libInUse, tone: IskraTone.accent),
                      )
                    : IskraTrailing.widget(
                        IskraMenuButton<bool>(
                          items: [
                            IskraMenuItem(
                              value: true,
                              label: l.libUse,
                              icon: IskraIcons.check,
                              enabled: !busy,
                            ),
                            IskraMenuItem(
                              value: false,
                              label: l.libDelete,
                              icon: IskraIcons.trash,
                              danger: true,
                              enabled: !busy,
                            ),
                          ],
                          onSelected: (use) => use
                              ? _guard('use-${lib.version}', () async {
                                  if (!await _confirmSwitch() || !mounted) {
                                    return;
                                  }
                                  await _controller.switchTo(
                                    lib,
                                    wasRunning: ref.read(isStartProvider),
                                  );
                                })
                              : _guard(
                                  'del-${lib.version}',
                                  () => _controller.delete(lib),
                                ),
                        ),
                      ),
              ),
          ],
        ),
        SectionHeader(l.setSectionAvailable),
        releases.when(
          loading: () => IskraCard(
            padding: const EdgeInsets.all(IskraSpace.card),
            child: Row(
              spacing: IskraSpace.s3,
              children: [
                const IskraSpinner(small: true),
                Flexible(
                  child: Text(
                    l.setCoreSearching,
                    style: IskraType.body.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
          ),
          error: (e, _) => ReasonLine(
            icon: IskraIcons.error,
            tone: IskraTone.danger,
            title: l.libLoadError,
            text: '$e',
          ),
          data: (list) => list.isEmpty
              ? SetHint(l.setCoreNoReleases)
              : IskraCardList(
                  children: [
                    for (final rel in list)
                      _releaseRow(
                        context,
                        rel,
                        expectedAbi: expected[label],
                        deviceAbi: deviceAbi,
                        installed: installedVersions.contains(rel.version),
                        isBundled: bundled != null && rel.version == bundled,
                      ),
                  ],
                ),
        ),
        SectionHeader(l.setSectionCoreTrouble),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.undo,
              title: l.setCoreRestoreBundled,
              subtitle: active == null
                  ? l.setCoreAlreadyBundled
                  : l.setCoreRestoreBundledDesc,
              enabled: active != null && !busy,
              onTap: () => _resetToBundled(label),
            ),
          ],
        ),
      ],
    );
  }

  Widget _releaseRow(
    BuildContext context,
    LibraryRelease rel, {
    required int? expectedAbi,
    required String deviceAbi,
    required bool installed,
    required bool isBundled,
  }) {
    final l = AppLocalizations.of(context);
    final compatible = rel.compatibleWith(
      expectedAbi: expectedAbi,
      deviceAbi: deviceAbi,
    );
    if (!compatible) {
      // An older bridge ABI can never load in this app; a newer one needs
      // a newer app.
      final tooOld = expectedAbi != null && rel.bridgeAbi < expectedAbi;
      return IskraRow(
        icon: IskraIcons.block,
        title: 'v${rel.version}',
        subtitle: tooOld ? l.libIncompatibleOld : l.libNeedsUpdate,
        enabled: false,
      );
    }
    final busy = _busy.contains('dl-${rel.version}');
    return IskraRow(
      icon: IskraIcons.chip,
      title: 'v${rel.version}',
      subtitle: rel.coreVersion.isEmpty
          ? 'bridgeABI ${rel.bridgeAbi}'
          : '${rel.coreName} ${rel.coreVersion}',
      trailing: isBundled
          ? IskraTrailing.widget(IskraBadge(l.libBundledTag))
          : installed
          ? IskraTrailing.widget(IskraBadge(l.libInstalledTag))
          : busy
          ? const IskraTrailing.widget(IskraSpinner(small: true))
          : IskraTrailing.widget(
              IskraIconButton(
                icon: IskraIcons.download,
                tooltip: l.setCoreDownload,
                variant: IskraIconButtonVariant.muted,
                onPressed: _busy.isNotEmpty
                    ? null
                    : () => _guard(
                        'dl-${rel.version}',
                        () => _controller.downloadAndInstall(rel),
                      ),
              ),
            ),
    );
  }
}
