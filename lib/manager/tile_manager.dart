import 'dart:async';
import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/tile.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TileManager extends ConsumerStatefulWidget {
  final Widget child;

  const TileManager({super.key, required this.child});

  @override
  ConsumerState<TileManager> createState() => _TileContainerState();
}

class _TileContainerState extends ConsumerState<TileManager> with TileListener {
  // Read once: the core is the app's for as long as this lives.
  late final CoreController _core = ref.read(coreControllerProvider);

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  bool get isStart => ref.read(isStartProvider);

  @override
  Future<void> onStart({
    bool restoring = false,
    int? request,
    int? decision,
  }) async {
    if (!restoring) ref.read(tunnelRecreateProvider.notifier).newConnection();
    if (showsStartTip(
      isStart: isStart,
      coreReady: _core.isCompleted,
      restoring: restoring,
    )) {
      unawaited(app?.tip(appLocalizations.startVpn));
    }
    final run = ref.read(runControllerProvider);
    unawaited(
      restoring
          ? run.recover(request: request)
          : run.want(
              true,
              source: WishSource.service,
              request: request,
              // A network rule's start goes once a later decision does not
              // want it, also while it waits for the launch.
              stands: ruleStartGuard(
                ref.read(engineDecisionsProvider),
                decision,
              ),
            ),
    );
    super.onStart(restoring: restoring, request: request, decision: decision);
  }

  @override
  Future<void> onStop({int? request}) async {
    if (isStart) unawaited(app?.tip(appLocalizations.stopVpn));
    unawaited(
      ref
          .read(runControllerProvider)
          .want(false, source: WishSource.service, request: request),
    );
    super.onStop(request: request);
  }

  @override
  void initState() {
    super.initState();
    tile?.addListener(this);
  }

  @override
  void dispose() {
    tile?.removeListener(this);
    super.dispose();
  }
}
