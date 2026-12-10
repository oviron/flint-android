import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diag_logic.dart';
import 'diag_source.dart';
import 'ip_quality_sheet.dart';

/// One run of the check card: the tunnel's exit through the core's probe and
/// the resolver the device uses.
@immutable
class DiagCheckState {
  final bool running;
  final DateTime? checkedAt;

  /// How long the app's own request took to its answer (the core's probe,
  /// when that alone answers); null when nothing got through.
  final int? internetMs;

  /// The exit IP; [IpInfo.isRejected] when the default route blocks.
  final IpInfo? ip;
  final bool? dnsOk;

  /// Where the probe actually went, read from the core's record of its
  /// connection; null when that could not be seen.
  final RouteKind? route;

  /// The check ran in «Без прокси», where going out directly is the mode's
  /// own result, not a warning.
  final bool directMode;

  /// The check ran without the tunnel («Только порт»): what got through went
  /// by the core's proxy, not by a VPN.
  final bool portOnly;

  const DiagCheckState({
    this.running = false,
    this.checkedAt,
    this.internetMs,
    this.ip,
    this.dnsOk,
    this.route,
    this.directMode = false,
    this.portOnly = false,
  });

  bool get checked => checkedAt != null;
}

/// Scoped to the Diagnostics screen: closing it drops the result, so the
/// next visit checks again instead of showing an old one.
class DiagCheck extends Notifier<DiagCheckState> {
  int _generation = 0;
  bool _scheduled = false;

  /// Decides when to check again, so no screen has to: a first check when
  /// the tunnel is up, a new one when the mode changes (what the check
  /// reached depends on it), and a reset when the tunnel goes down. Triggers
  /// that land together run one check.
  @override
  DiagCheckState build() {
    ref.listen(isStartProvider, (prev, next) {
      if (prev == next) return;
      next ? _schedule() : reset();
    });
    ref.listen(patchClashConfigProvider.select((c) => c.mode), (prev, next) {
      if (prev != next) _schedule();
    });
    if (ref.read(isStartProvider)) _schedule();
    return const DiagCheckState();
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(() {
      _scheduled = false;
      if (ref.mounted && ref.read(isStartProvider)) unawaited(run());
    });
  }

  Future<void> run() async {
    final gen = ++_generation;
    state = DiagCheckState(
      running: true,
      checkedAt: state.checkedAt,
      internetMs: state.internetMs,
      ip: state.ip,
      dnsOk: state.dnsOk,
      route: state.route,
      directMode: state.directMode,
      portOnly: state.portOnly,
    );
    final directMode = ref.read(patchClashConfigProvider).mode == Mode.direct;
    final source = ref.read(diagSourceProvider);
    final testUrl = ref.read(appSettingProvider).testUrl;
    final host = Uri.tryParse(testUrl)?.host ?? '';
    final watch = Stopwatch()..start();
    final probe = source.probeIp().then((result) {
      watch.stop();
      return result;
    });
    final dns = source.dnsResponds(host.isEmpty ? 'www.gstatic.com' : host);
    final (:result, :route, :took, :coreProbe) = await probe;
    final dnsOk = await dns;
    if (!ref.mounted || gen != _generation) return;
    final info = result.isError ? null : result.data;
    // A tunnel that passes nothing shows the core's exit, not a way out.
    final reached =
        info != null && !info.isRejected && route != CheckRoute.tunnelBroken;
    state = DiagCheckState(
      checkedAt: DateTime.now(),
      internetMs: reached
          ? (took?.inMilliseconds ?? watch.elapsedMilliseconds)
          : null,
      ip: info,
      dnsOk: dnsOk,
      route: probeRoute(
        coreProbe,
        route: route,
        answered: info != null,
        directMode: directMode,
      ),
      directMode: directMode,
      // An answer the check leaves with no route of the tunnel is the core's
      // own probe's, which it sends only without the tunnel.
      portOnly: info != null && route == CheckRoute.none,
    );
  }

  /// The tunnel went down: what was checked no longer holds.
  void reset() {
    _generation++;
    state = const DiagCheckState();
  }
}

final diagCheckProvider =
    NotifierProvider.autoDispose<DiagCheck, DiagCheckState>(DiagCheck.new);

/// The «Проверка» card at the top of Diagnostics.
class DiagCheckCard extends ConsumerWidget {
  const DiagCheckCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isStart = ref.watch(isStartProvider);
    final check = ref.watch(diagCheckProvider);
    final action = IskraButton.secondary(
      label: l10n.diagCheckRun,
      icon: IskraIcons.refresh,
      onPressed: !isStart || check.running
          ? null
          : () => ref.read(diagCheckProvider.notifier).run(),
    );
    if (!isStart) {
      return CheckListCard(
        title: l10n.diagCheckTitle,
        subtitle: l10n.diagVpnOff,
        action: action,
        items: [
          CheckItem(
            title: l10n.diagInternet,
            value: '—',
            state: CheckState.pending,
            icon: IskraIcons.power,
          ),
          CheckItem(
            title: l10n.diagExternalIp,
            value: '—',
            state: CheckState.pending,
            icon: IskraIcons.globe,
          ),
        ],
      );
    }
    final ip = check.ip;
    final ipKnown = ip != null && !ip.isRejected && ip.ip.isNotEmpty;
    return CheckListCard(
      title: l10n.diagCheckTitle,
      subtitle: _subtitle(l10n, check),
      action: action,
      items: [
        _item(
          check,
          title: switch (check.route) {
            RouteKind.direct => l10n.diagInternetDirect,
            null => l10n.diagInternetUnknown,
            _ when check.portOnly => l10n.homeStepInternetProxy,
            _ => l10n.diagInternet,
          },
          ok: check.internetMs != null,
          // Reached, but not through the VPN: said so, never shown green,
          // unless «Без прокси» asked for exactly that.
          warn:
              check.route != RouteKind.vpn &&
              !(check.directMode && check.route == RouteKind.direct),
          value: check.internetMs != null
              ? '${check.internetMs} ${l10n.latencyUnit}'
              : ip != null && ip.isRejected
              ? l10n.diagBlocked
              : l10n.diagNoAnswer,
        ),
        _item(
          check,
          title: l10n.diagExternalIp,
          ok: ipKnown,
          value: ipKnown ? _ipText(ip) : l10n.diagNoAnswer,
        ),
        _item(
          check,
          title: l10n.diagDnsTitle,
          ok: check.dnsOk == true,
          value: check.dnsOk == true ? l10n.diagDnsOk : l10n.diagDnsFail,
        ),
        if (ipKnown)
          CheckItem(
            title: l10n.diagIpQuality,
            value: l10n.diagIpQualityOpen,
            state: CheckState.pending,
            icon: IskraIcons.globe,
            onTap: () => showDiagIpQualitySheet(context, ip: ip.ip),
          ),
      ],
    );
  }

  String _subtitle(AppLocalizations l10n, DiagCheckState check) {
    if (check.running) return l10n.diagChecking;
    final at = check.checkedAt;
    if (at == null) return l10n.diagNotChecked;
    return at.lastUpdateTimeDesc;
  }

  CheckItem _item(
    DiagCheckState check, {
    required String title,
    required bool ok,
    required String value,
    bool warn = false,
  }) {
    if (!check.checked) {
      return CheckItem(
        title: title,
        value: check.running ? null : '—',
        state: CheckState.pending,
        icon: check.running ? null : IskraIcons.clock,
      );
    }
    if (check.running) {
      return CheckItem(title: title, value: value, state: CheckState.pending);
    }
    return CheckItem(
      title: title,
      value: value,
      state: !ok
          ? CheckState.fail
          : warn
          ? CheckState.warn
          : CheckState.ok,
    );
  }

  static String _ipText(IpInfo ip) {
    final flag = countryCodeToEmoji(ip.countryCode);
    return flag == null ? ip.ip : '$flag ${ip.ip}';
  }
}
