import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/applied_core.dart';
import 'package:flint/providers/run_state.dart';
import 'package:flint/providers/state.dart';
import 'package:flint/providers/tunnel_run.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a reconnect does to the tunnel.
abstract class TunnelRebuild {
  /// The stop of a rebuild: the start follows.
  Future<void> stop({int? request});

  Future<void> start({int? request});

  void notice({required bool recreate});
}

class _AppRebuild implements TunnelRebuild {
  final RunController _controller;

  const _AppRebuild(this._controller);

  @override
  Future<void> stop({int? request}) =>
      _controller.handleStop(request: request, rebuild: true);

  @override
  Future<void> start({int? request}) =>
      _controller.updateStatus(true, request: request);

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
  bool _reestablishing = false;
  bool _forceReestablish = false;
  // The network rule's switch the change came from, whose number the stop
  // and start echo; a later change of any other kind makes it its own.
  int? _request;
  // Set up once more whatever the settings: the tunnel passed nothing.
  bool _recreate = false;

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
      if (prev == next) return;
      _recreate = true;
      _schedule(force: true);
    });
    // A stop drops the pending change and a start takes it in.
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev == next) return;
      _debounce?.cancel();
      _forceReestablish = false;
      _recreate = false;
      _request = null;
    });
  }

  void _schedule({bool force = false, int? request}) {
    if (!ref.read(isStartProvider)) return;
    _forceReestablish |= force;
    _request = request;
    _debounce?.cancel();
    _debounce = Timer(_window, _reestablish);
  }

  // A later apply may have brought the app list back to the tunnel's. The
  // set compared is the one accepted with the config the core runs, which
  // the next establish is built with; the profile's set as a page shows it
  // is read again after each edit and holds the old one while it is.
  bool get _appsChanged {
    final tunnel = ref.read(tunnelRunProvider).apps;
    final current = ref.read(appliedCoreProvider).accessControl;
    return tunnel == null || current == null || !tunnel.sameTunnelApps(current);
  }

  bool get _dirty => shouldRunVpnReestablish(
    isStarted: ref.read(isStartProvider),
    forceReestablish: (_forceReestablish && _appsChanged) || _recreate,
    currentVpnState: ref.read(vpnStateProvider),
    lastVpnState: ref.read(tunnelRunProvider).vpnState,
  );

  Future<void> _reestablish() async {
    if (_reestablishing || !_dirty) return;
    _reestablishing = true;
    _forceReestablish = false;
    final recreate = _recreate;
    final request = _request;
    _request = null;
    _recreate = false;
    try {
      _rebuild.notice(recreate: recreate);
      await ref.read(statusQueueProvider).run(() async {
        // A stop queued ahead of this one wins.
        if (!ref.read(isStartProvider)) return;
        await _rebuild.stop(request: request);
        await _rebuild.start(request: request);
      });
    } finally {
      _reestablishing = false;
    }
    if (!mounted) return;
    // A change that landed mid-reconnect leaves us dirty; apply it next.
    if (_dirty) _schedule();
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
