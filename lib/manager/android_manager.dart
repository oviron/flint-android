import 'dart:async';
import 'package:flint/common/common.dart';
import 'package:flint/state.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AndroidManager extends ConsumerStatefulWidget {
  final Widget child;

  const AndroidManager({super.key, required this.child});

  @override
  ConsumerState<AndroidManager> createState() => _AndroidContainerState();
}

class _AndroidContainerState extends ConsumerState<AndroidManager>
    with ServiceListener {
  @override
  void initState() {
    super.initState();
    ref.listenManual(appSettingProvider.select((state) => state.hidden), (
      prev,
      next,
    ) {
      app?.updateExcludeFromRecents(next);
    }, fireImmediately: true);
    ref.listenManual(sharedStateProvider, (prev, next) {
      if (prev != next) {
        debouncer.call(FunctionTag.saveSharedFile, () async {
          unawaited(preferences.saveShareState(next));
        }, duration: const Duration(seconds: 1));
        if (prev?.needSyncSharedState != next.needSyncSharedState) {
          service?.syncState(next.needSyncSharedState);
        }
      }
    });
    service?.addListener(this);
  }

  @override
  void dispose() {
    service?.removeListener(this);
    super.dispose();
  }

  @override
  void onServiceEvent(CoreEvent event) {
    coreEventManager.sendEvent(event);
    super.onServiceEvent(event);
  }

  @override
  void onServiceCrash(String message) {
    coreEventManager.sendEvent(
      CoreEvent(type: CoreEventType.crash, data: message),
    );
    super.onServiceCrash(message);
  }

  @override
  void onTunnelPhaseChanged(TunnelPhase phase) {
    ref.read(tunnelPhaseProvider.notifier).set(phase);
    super.onTunnelPhaseChanged(phase);
  }

  @override
  void onStartFailed(String error) {
    globalState.showNotifier(appLocalizations.tunnelStartFailed(error));
    super.onStartFailed(error);
  }

  @override
  void onRunStateChanged(DateTime? startTime) {
    unawaited(appController.applyRunState(startTime));
    super.onRunStateChanged(startTime);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
