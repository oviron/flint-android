import 'dart:async';

import 'package:flint/controllers/run_controller.dart';
import 'package:flint/providers/profile_update_errors.dart';
import 'package:flint/common/active_polling.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/telemetry/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/update_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_state.dart';
import 'home_text.dart';
import 'onboarding_controller.dart';
import 'onboarding_view.dart';
import 'server_sheet.dart';
import 'tunnel_control.dart';

/// The Home tab: one question, does it work and through what. Without a
/// profile it is the onboarding screen.
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(profilesStreamProvider.select((s) => s.hasValue));
    final hasProfiles = ref.watch(profilesProvider.select((p) => p.isNotEmpty));
    final onboarding = ref.watch(
      onboardingProvider.select((s) => s.active || s.editing),
    );
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.homeAppTitle,
        root: true,
        actions: [
          IskraIconButton(
            icon: IskraIcons.activity,
            tooltip: l10n.homeDiagnostics,
            onPressed: () => IskraRoutes.openDiagnostics(context),
          ),
        ],
      ),
      body: !loaded
          ? const SizedBox.shrink()
          : (!hasProfiles || onboarding)
          ? const OnboardingView()
          : const _HomeBody(),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coreFailed = ref.watch(coreFailureProvider.select((f) => f != null));
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            children: [
              const Expanded(child: Center(child: _PowerAndStatus())),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  IskraSpace.pageX,
                  IskraSpace.s4,
                  IskraSpace.pageX,
                  IskraSpace.s3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Gapped(child: _ReasonLine()),
                    const _Gapped(child: CoreFailedCard()),
                    const _Gapped(child: _CheckFailedCard()),
                    const _Gapped(child: _CoreProblemCard()),
                    const _Gapped(child: _PortTakenCard()),
                    const _Gapped(child: _UpdateCard()),
                    const _Gapped(child: _CrashCard()),
                    // While the core is down, picking a server changes
                    // nothing; the profile stays at hand.
                    if (!coreFailed) const _Gapped(child: _ServerCard()),
                    const _ProfileRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A gap under [child], when it has anything to show: what Home does not
/// show takes no room, so the profile row stays above the bottom bar.
class _Gapped extends SingleChildRenderObjectWidget {
  const _Gapped({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGapped();
}

class _RenderGapped extends RenderProxyBox {
  static double _with(double height) =>
      height == 0 ? 0 : height + IskraSpace.s3;

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child!.size.width, _with(child!.size.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(constraints);
    return constraints.constrain(Size(size.width, _with(size.height)));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _with(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _with(super.computeMaxIntrinsicHeight(width));
}

/// The facts the power button and the status block share.
class _Facts {
  final HomeTunnel tunnel;
  final HomeCheck check;
  final HomeReason? reason;

  const _Facts(this.tunnel, this.check, this.reason);

  bool get checkFailed => tunnel == HomeTunnel.on && check == HomeCheck.failed;

  static _Facts watch(WidgetRef ref) {
    final isStart = ref.watch(isStartProvider);
    final tunnel = homeTunnel(
      isStart: isStart,
      starting: ref.watch(homeStartingProvider),
      vpnEnabled: ref.watch(vpnSettingProvider.select((s) => s.enable)),
      phase: ref.watch(tunnelPhaseProvider),
    );
    return _Facts(
      tunnel,
      homeCheck(
        ref.watch(networkDetectionProvider),
        server: ref.watch(homeServerLatencyProvider),
        directMode:
            ref.watch(patchClashConfigProvider.select((s) => s.mode)) ==
            Mode.direct,
      ),
      homeReason(now: ref.watch(networkRulesNowProvider), isStart: isStart),
    );
  }
}

class _PowerAndStatus extends ConsumerWidget {
  const _PowerAndStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final facts = _Facts.watch(ref);
    final ruleOff = facts.reason is HomeRuleOff;
    final (power, label) = switch (facts.tunnel) {
      HomeTunnel.off => (
        PowerState.off,
        ruleOff ? l10n.homeConnectManual : l10n.powerConnect,
      ),
      HomeTunnel.connecting ||
      HomeTunnel.waitingConsent ||
      HomeTunnel.restoring => (PowerState.connecting, l10n.homeCancelConnect),
      HomeTunnel.on => (PowerState.on, l10n.powerDisconnect),
      HomeTunnel.portOnly => (PowerState.on, l10n.homeStopPort),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PowerButton(
          state: power,
          semanticLabel: label,
          onPressed: () =>
              unawaited(ref.read(homeStartingProvider.notifier).toggle()),
        ),
        const SizedBox(height: IskraSpace.s3),
        _Status(facts: facts),
      ],
    );
  }
}

class _Status extends ConsumerWidget {
  final _Facts facts;

  const _Status({required this.facts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final modeBadge = mode == Mode.rule
        ? null
        : IskraBadge(modeLabel(l10n, mode));
    switch (facts.tunnel) {
      case HomeTunnel.off:
        return StatusBlock(
          word: l10n.homeOff,
          hint: facts.reason is HomeRuleOff
              ? l10n.homeTapManual
              : l10n.homeTapToConnect,
          footer: modeBadge,
        );
      case HomeTunnel.connecting:
        return StatusBlock(
          word: l10n.homeConnecting,
          dot: IskraTone.accent,
          dotPulse: true,
          footer: modeBadge,
        );
      case HomeTunnel.waitingConsent:
        return StatusBlock(
          word: l10n.homeWaitingConsent,
          dot: IskraTone.accent,
          dotPulse: true,
          hint: l10n.homeWaitingConsentHint,
          footer: modeBadge,
        );
      case HomeTunnel.restoring:
        return StatusBlock(
          word: l10n.homeRestoring,
          dot: IskraTone.warn,
          dotPulse: true,
          hint: l10n.homeRestoringHint,
          footer: modeBadge,
        );
      case HomeTunnel.portOnly:
        final port = ref.watch(
          patchClashConfigProvider.select((s) => s.mixedPort),
        );
        return StatusBlock(
          word: l10n.homePortWorks(port),
          dot: IskraTone.ok,
          timer: utils.getTimeText(ref.watch(runTimeProvider)),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: IskraSpace.s1_5,
            children: [
              ?modeBadge,
              _StatusLink(
                text: l10n.homePortOnlyLink,
                onTap: () => IskraRoutes.openWorkMode(context),
              ),
            ],
          ),
        );
      case HomeTunnel.on:
        final time = utils.getTimeText(ref.watch(runTimeProvider));
        if (facts.check case HomeCheck.failed || HomeCheck.broken) {
          return StatusBlock(
            word: facts.check == HomeCheck.broken
                ? l10n.homeTunnelBroken
                : l10n.homeNoInternet,
            dot: IskraTone.warn,
            hint: l10n.homeTunnelOnFor(time),
            footer: modeBadge,
          );
        }
        final ok = facts.check == HomeCheck.ok;
        return StatusBlock(
          word: l10n.homeConnected,
          dot: IskraTone.ok,
          timer: time,
          // No latency here: the node's last measurement is not this check.
          hint: switch (facts.check) {
            HomeCheck.ok => l10n.homeVerified,
            HomeCheck.around => l10n.homeAnsweredAround,
            HomeCheck.unconfirmed => l10n.homeRouteUnconfirmed,
            HomeCheck.byRules => l10n.homeCheckByRules,
            HomeCheck.directByRules => l10n.homeCheckDirectByRules,
            _ => l10n.homeCheckingInternet,
          },
          hintIcon: ok ? IskraIcons.shieldCheck : null,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: IskraSpace.s1_5,
            children: [?modeBadge, const _TrafficLine()],
          ),
        );
    }
  }
}

/// «🇳🇱 45.142.164.71 · ↓ 12 КБ/с ↑ 3 КБ/с ›»: opens diagnostics.
class _TrafficLine extends ConsumerWidget {
  const _TrafficLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(networkDetectionProvider.select((s) => s.ipInfo));
    final last = ref.watch(
      trafficsProvider.select((s) => s.list.isEmpty ? null : s.list.last),
    );
    final l10n = AppLocalizations.of(context);
    final speed = speedText(l10n, last ?? const Traffic());
    final ip = info == null || info.isRejected ? null : info.ip;
    return Semantics(
      container: true,
      button: true,
      label: l10n.homeOpenDiagnostics,
      child: StatusTraffic(
        flag: ip == null ? null : countryCodeToEmoji(info!.countryCode),
        primary: ip ?? speed,
        secondary: ip == null ? null : speed,
        onTap: () => unawaited(IskraRoutes.openDiagnostics(context)),
      ),
    );
  }
}

class _StatusLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _StatusLink({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: IskraSize.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: IskraSpace.s3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: IskraSpace.s2,
                children: [
                  Flexible(
                    child: Text(
                      text,
                      style: IskraType.bodyS
                          .weight(FontWeight.w500)
                          .copyWith(color: t.text2),
                    ),
                  ),
                  IskraIcon(IskraIcons.chevronRight, size: 16, color: t.text3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReasonLine extends ConsumerWidget {
  const _ReasonLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reason = homeReason(
      now: ref.watch(networkRulesNowProvider),
      isStart: ref.watch(isStartProvider),
    );
    void openRules() => IskraRoutes.openNetworkRules(context);
    switch (reason) {
      case null:
        return const SizedBox.shrink();
      case HomeRuleOff(:final network):
        return ReasonLine(
          icon: networkIcon(reason.network),
          text: l10n.homeRuleOff,
          strong: networkLabel(l10n, network),
          onTap: openRules,
        );
      case HomeManual(:final override, :final network):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReasonLine(
              icon: networkIcon(reason.network),
              tone: IskraTone.warn,
              title: l10n.homeManualTitle,
              text: switch (override) {
                NetworkManualOverride.vpnOn => l10n.homeManualVpnOn,
                NetworkManualOverride.vpnOff => l10n.homeManualVpnOff,
                NetworkManualOverride.profile => l10n.homeManualProfile,
              },
              strong: networkLabel(l10n, network),
              onTap: openRules,
            ),
            IskraButton.text(
              label: l10n.homeResumeAutomation,
              icon: IskraIcons.undo,
              accent: true,
              onPressed: () => unawaited(
                ref
                    .read(lastNetworkRuleStatusProvider.notifier)
                    .resumeAutomation(),
              ),
            ),
          ],
        );
    }
  }
}

/// «Ядро не запустилось» with Restart; also on the first run, before any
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
    final downloaded = ref.watch(activeLibraryDirsProvider).value?[kLibMihomo];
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
                      kLibMihomo,
                      wasRunning: ref.read(isStartProvider),
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CheckFailedCard extends ConsumerWidget {
  const _CheckFailedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = _Facts.watch(ref);
    final broken = facts.check == HomeCheck.broken;
    if (facts.tunnel != HomeTunnel.on ||
        !(broken || facts.check == HomeCheck.failed)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final server = ref.watch(homeServerProvider);
    return EventCard(
      kind: EventKind.warning,
      title: l10n.homeCheckFailedTitle,
      text: switch (server) {
        null => null,
        final s when broken => l10n.homeErrTunnelText(s.name),
        final s => l10n.homeCheckFailedText(s.name),
      },
      actions: [
        EventAction(
          label: l10n.homeRetry,
          icon: IskraIcons.refresh,
          onPressed: () =>
              ref.read(networkDetectionProvider.notifier).startCheck(),
        ),
        EventAction(
          label: l10n.homeDiagnostics,
          variant: IskraButtonVariant.text,
          onPressed: () => IskraRoutes.openDiagnostics(context),
        ),
      ],
    );
  }
}

/// «Только порт» could not take its port: another program holds it.
class _PortTakenCard extends ConsumerWidget {
  const _PortTakenCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shown while «Только порт» runs too: a new port it was refused.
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
class _CoreProblemCard extends ConsumerWidget {
  const _CoreProblemCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(runningCoreProvider).value;
    final problem = running == null ? null : runningCoreProblem(running);
    if (running == null || problem == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final bundled =
        (ref.watch(libraryBundledVersionsProvider).value ??
        const {})[kLibMihomo];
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
                  .dismissLoadFailure(kLibMihomo),
            ),
          ),
      ],
    );
  }
}

class _UpdateCard extends ConsumerWidget {
  const _UpdateCard();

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
class _CrashCard extends ConsumerWidget {
  const _CrashCard();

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

class _ServerCard extends ConsumerWidget {
  const _ServerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    void open() => unawaited(showServerSheet(context));
    if (mode == Mode.direct) {
      return ServerCard(
        name: l10n.srvModeDirect,
        route: [l10n.homeModeDirectHint],
        onTap: open,
      );
    }
    final server = ref.watch(homeServerProvider);
    // No group to pick from: the card still opens the routing mode.
    if (server == null) {
      return ServerCard(
        name: modeLabel(l10n, mode),
        route: [l10n.homeNoGroupsToPick],
        onTap: open,
      );
    }
    final info = ref.watch(networkDetectionProvider.select((s) => s.ipInfo));
    // The country of the core's exit, not of an answer around it.
    final route = ref.watch(networkDetectionProvider.select((s) => s.route));
    final checked =
        ref.watch(isStartProvider) &&
        info != null &&
        !info.isRejected &&
        (route == CheckRoute.viaCore || route == CheckRoute.tunnelBroken);
    return ServerCard(
      name: server.name,
      flag:
          leadingFlag(server.name) ??
          (checked ? countryCodeToEmoji(info.countryCode) : null),
      route: server.route,
      // A failed check through the tunnel is this server's latest word.
      latency: _Facts.watch(ref).checkFailed
          ? const IskraLatency.timeout()
          : ref.watch(homeServerLatencyProvider),
      onTap: open,
    );
  }
}

class _ProfileRow extends ConsumerWidget {
  const _ProfileRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentProfileProvider);
    final adding = ref.watch(loadingProvider(LoadingTag.profiles));
    final applying = ref.watch(loadingProvider(LoadingTag.proxies));
    final error = profile == null
        ? null
        : ref.watch(profileUpdateErrorsProvider.select((e) => e[profile.id]));
    final String? detail;
    if (adding) {
      detail = l10n.homeAdding;
    } else if (applying) {
      detail = l10n.homeApplying;
    } else if (error != null) {
      detail = l10n.homeUpdateFailed(error);
    } else {
      final ago = agoText(
        l10n,
        profile?.lastUpdateDate,
        now: ref.watch(clockProvider),
      );
      detail = ago == null ? null : l10n.homeUpdatedAgo(ago);
    }
    return ProfileRow(
      name: profile?.realLabel ?? l10n.homeProfiles,
      detail: detail,
      error: !adding && !applying && error != null,
      onTap: () => IskraRoutes.openProfiles(context),
    );
  }
}
