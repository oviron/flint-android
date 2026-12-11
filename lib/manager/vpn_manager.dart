import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/applied_core.dart';
import 'package:flint/providers/state.dart';
import 'package:flint/providers/tunnel_run.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a reconnect does to the tunnel.
abstract class TunnelRebuild {
  /// The tunnel's stop and start as one step, after the launch; nothing
  /// when it no longer runs by then, or [stillDue] says it is not due.
  /// [proceeding] hears when it goes ahead, before the stop.
  Future<void> rebuild({
    int? request,
    bool Function()? stillDue,
    void Function()? proceeding,
  });

  void notice({required bool recreate});
}

class _AppRebuild implements TunnelRebuild {
  final RunController _controller;

  const _AppRebuild(this._controller);

  @override
  Future<void> rebuild({
    int? request,
    bool Function()? stillDue,
    void Function()? proceeding,
  }) => _controller.rebuild(
    request: request,
    stillDue: stillDue,
    proceeding: proceeding,
  );

  @override
  void notice({required bool recreate}) => uiHost.showNotifier(
    reestablishNotice(appLocalizations, recreate: recreate),
  );
}

class VpnManager extends ConsumerStatefulWidget {
  final Widget child;

  /// The stop and start of a rebuild; none is the app's own.
  final TunnelRebuild? rebuild;

  const VpnManager({super.key, required this.child, this.rebuild});

  @override
  ConsumerState<VpnManager> createState() => _VpnContainerState();
}

class _VpnContainerState extends ConsumerState<VpnManager> {
  late final TunnelRebuild _rebuild =
      widget.rebuild ?? _AppRebuild(ref.read(runControllerProvider));

  // VpnOptions (per-app ACL, TUN, ipv6…) are baked into the VpnService at
  // establish and can't be hot-reloaded; applying them means re-establishing
  // the tunnel, which drops live connections. Debounce to batch edit bursts.
  static const _window = Duration(seconds: 2);

  Timer? _debounce;
  final _planner = ReestablishPlanner();

  @override
  void initState() {
    super.initState();
    ref.listenManual(vpnStateProvider, (prev, next) {
      if (prev != next) _schedule();
    });
    // A per-profile app-set change doesn't move vpnState, so force a scheduled
    // re-establish (bypasses the vpnState-equality gate) when it ticks.
    ref.listenManual(vpnReestablishSignalProvider, (prev, next) {
      if (prev != next) {
        _schedule(
          force: true,
          request: ref.read(vpnReestablishSignalProvider.notifier).request,
        );
      }
    });
    ref.listenManual(tunnelRecreateProvider, (prev, next) {
      if (prev != next) _schedule(recreate: true);
    });
    // A stop drops the pending change and a start takes it in.
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev == next) return;
      _debounce?.cancel();
      _planner.clear();
    });
  }

  void _schedule({bool force = false, bool recreate = false, int? request}) {
    if (!ref.read(isStartProvider)) return;
    _planner.ask(
      force: force || recreate,
      recreate: recreate,
      request: request,
    );
    _debounce?.cancel();
    _debounce = Timer(_window, _reestablish);
  }

  // A later apply may have brought the app list back to the tunnel's. The
  // set compared is the one accepted with the config the core runs, which
  // the next establish is built with; the profile's set as a page shows it
  // is read again after each edit and holds the old one while it is.
  bool _appsChanged() {
    final tunnel = ref.read(tunnelRunProvider).apps;
    final current = ref.read(appliedCoreProvider).accessControl;
    return tunnel == null || current == null || !tunnel.sameTunnelApps(current);
  }

  bool get _due => _planner.due(
    isStarted: ref.read(isStartProvider),
    current: ref.read(vpnStateProvider),
    established: ref.read(tunnelRunProvider).vpnState,
    appsChanged: _appsChanged,
  );

  Future<void> _reestablish() async {
    final plan = _planner.begin(
      isStarted: ref.read(isStartProvider),
      current: ref.read(vpnStateProvider),
      established: ref.read(tunnelRunProvider).vpnState,
      appsChanged: _appsChanged,
    );
    if (plan == null) return;
    try {
      await _rebuild.rebuild(
        request: plan.request,
        // Asked again in its turn: a change back meanwhile leaves the
        // tunnel as it is.
        stillDue: () =>
            mounted &&
            ReestablishPlanner.stillDue(
              plan,
              isStarted: ref.read(isStartProvider),
              current: ref.read(vpnStateProvider),
              established: ref.read(tunnelRunProvider).vpnState,
              appsChanged: _appsChanged,
            ),
        // Said only of a reconnect that happens.
        proceeding: () => _rebuild.notice(recreate: plan.recreate),
      );
    } finally {
      _planner.finish();
    }
    if (!mounted) return;
    // A change that landed mid-reconnect leaves us dirty; apply it next.
    if (_due) _schedule();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// What the reconnect says: a tunnel that passed nothing, set up again
/// unasked ([recreate]), is being restored; a change is being applied.
String reestablishNotice(AppLocalizations l10n, {required bool recreate}) =>
    recreate ? l10n.vpnRestoringTunnel : l10n.vpnReestablishing;
