import 'dart:async';

import 'package:flint/controllers/run_controller.dart';
import 'package:flint/common/active_polling.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/telemetry/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/update_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tunnel_control.dart';

// The notices Home shows under the status when something needs the
// person: a core that did not start or load, a port another program
// holds, an update, a crash report waiting to be sent.

/// "The core didn't start" with Restart; also on the first run, before any
/// profile exists.
class CoreFailedCard extends ConsumerWidget {
  const CoreFailedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reason = ref.watch(coreFailureProvider);
    // The power button restarts the core too.
    if (reason == null || ref.watch(homeStartingProvider)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final label = activeCoreLabel(
      running: ref.watch(runningCoreProvider).value,
      bundledVersions:
          ref.watch(libraryBundledVersionsProvider).value ?? const {},
      selectedEngine: ref.watch(selectedEngineProvider).value,
    );
    final downloaded = ref.watch(activeLibraryDirsProvider).value?[label];
    return EventCard(
      kind: EventKind.error,
      title: l10n.homeCoreFailedTitle,
      text: [
        reason,
        if (downloaded != null)
          l10n.homeCoreDownloaded(libVersionFromDir(downloaded)),
      ].join('\n'),
      actions: [
        EventAction(
          label: l10n.homeCoreRestart,
          variant: IskraButtonVariant.dangerSoft,
          onPressed: () =>
              unawaited(ref.read(runControllerProvider).restartCore()),
        ),
        if (downloaded != null)
          EventAction(
            label: l10n.homeCoreResetBundled,
            variant: IskraButtonVariant.text,
            onPressed: () => unawaited(
              uiHost.safeRun(
                () => ref
                    .read(libraryControllerProvider.notifier)
                    .resetToBundled(
                      label,
                      wasRunning: ref.read(isStartProvider),
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Port only" could not take its port: another program holds it.
class PortTakenCard extends ConsumerWidget {
  const PortTakenCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shown while "Port only" runs too: a new port it was refused.
    final port = ref.watch(portTakenProvider);
    if (port == null) return const SizedBox.shrink();
    return _PortTakenReport(port: port);
  }
}

class _PortTakenReport extends ConsumerStatefulWidget {
  final int port;

  const _PortTakenReport({required this.port});

  @override
  ConsumerState<_PortTakenReport> createState() => _PortTakenReportState();
}

// The report stays only while its cause does: once the other program let go
// of the port, it goes. Checked while the app is in front, not in the
// background where nobody reads it.
class _PortTakenReportState extends ConsumerState<_PortTakenReport>
    with WidgetsBindingObserver, ActivePollingMixin<_PortTakenReport> {
  @override
  String get pollName => 'Port taken';

  @override
  Duration get pollInterval => const Duration(seconds: 15);

  @override
  Future<void> poll() async {
    final config = ref.read(patchClashConfigProvider);
    await ref
        .read(portTakenProvider.notifier)
        .recheck(
          lan: config.allowLan,
          bindAddress: bindAddressOf(ref.read(appliedCoreProvider).config),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EventCard(
      kind: EventKind.error,
      title: l10n.homePortTaken(widget.port),
      text: l10n.homePortTakenText,
      actions: [
        EventAction(
          label: l10n.homeChangePort,
          onPressed: () => IskraRoutes.openWorkMode(context),
        ),
      ],
    );
  }
}

/// A downloaded core that did not load, so another one runs.
class CoreProblemCard extends ConsumerWidget {
  const CoreProblemCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(runningCoreProvider).value;
    final problem = running == null ? null : runningCoreProblem(running);
    if (running == null || problem == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final bundled =
        (ref.watch(libraryBundledVersionsProvider).value ??
        const {})[running.label];
    return EventCard(
      kind: EventKind.warning,
      title: problem.title,
      text: [
        '${l10n.libRunning}: ${runningCoreLabel(running, bundled)}',
        ?problem.detail,
      ].join('\n'),
      actions: [
        EventAction(
          label: l10n.homeCoreOpen,
          onPressed: () => IskraRoutes.openCoreVersion(context),
        ),
        if (running.loadFailure != null)
          EventAction(
            label: l10n.actionClose,
            variant: IskraButtonVariant.text,
            onPressed: () => unawaited(
              ref
                  .read(libraryControllerProvider.notifier)
                  .dismissLoadFailure(running.label),
            ),
          ),
      ],
    );
  }
}

class UpdateCard extends ConsumerWidget {
  const UpdateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    if (!update.showBanner) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final release = update.latest!;
    final progress = update.downloadProgress;
    final text = switch (update.stage) {
      UpdateStage.downloading =>
        progress != null
            ? '${l10n.updateDownloading} ${(progress * 100).round()}%'
            : l10n.updateDownloading,
      UpdateStage.installing => l10n.updateInstalling,
      _ =>
        release.size > 0
            ? '${l10n.updateTapToInstall} · '
                  '${release.size.traffic.show}'
            : l10n.updateTapToInstall,
    };
    return EventCard(
      kind: EventKind.info,
      title: l10n.updateAvailable(release.version),
      text: text,
      actions: [
        EventAction(
          label: l10n.updateInstall,
          icon: IskraIcons.download,
          onPressed: update.isBusy ? null : () => showUpdateDialog(context),
        ),
        EventAction(
          label: l10n.updateLater,
          variant: IskraButtonVariant.text,
          onPressed: update.isBusy
              ? null
              : () => unawaited(
                  ref.read(appUpdateProvider.notifier).dismissBanner(),
                ),
        ),
      ],
    );
  }
}

// Flint stopped while crash reports were off: the report waits on the phone
// for the person to decide.
class CrashCard extends ConsumerWidget {
  const CrashCard({super.key});

  // Two actions at most on an event card; sending every crash from now on
  // is the switch in Settings → Reports and statistics.
  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(pendingCrashesProvider.notifier).send();
      if (context.mounted) showIskraToast(context, l10n.reportSent);
    } catch (e) {
      // The toast says only that it failed; the log keeps why.
      commonPrint.log(
        'crash reports not sent: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      if (context.mounted) showIskraToast(context, l10n.reportFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crashes = ref.watch(pendingCrashesProvider).value ?? const [];
    if (crashes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return EventCard(
      kind: EventKind.warning,
      title: l10n.crashCardTitle,
      text: l10n.crashCardText(crashes.length),
      actions: [
        EventAction(
          label: l10n.crashCardSend,
          icon: IskraIcons.upload,
          onPressed: () => unawaited(_send(context, ref)),
        ),
        EventAction(
          label: l10n.crashCardDismiss,
          variant: IskraButtonVariant.text,
          onPressed: () =>
              unawaited(ref.read(pendingCrashesProvider.notifier).discard()),
        ),
      ],
    );
  }
}
