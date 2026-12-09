import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/ui/screens/home/home_state.dart';
import 'package:flint/ui/screens/home/onboarding_controller.dart';
import 'package:flint/state.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/common/active_polling.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppStateManager extends ConsumerStatefulWidget {
  final Widget child;

  const AppStateManager({super.key, required this.child});

  @override
  ConsumerState<AppStateManager> createState() => _AppStateManagerState();
}

class _AppStateManagerState extends ConsumerState<AppStateManager>
    with WidgetsBindingObserver {
  bool _isBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(checkIpProvider, (prev, next) {
      if (prev != next && next.a) {
        ref.read(networkDetectionProvider.notifier).startCheck();
      }
    });
    // The system's battery dialog comes once the first check of a started
    // tunnel is done, not over it.
    ref.listenManual(networkDetectionProvider, (prev, next) {
      final done = checkSettled(prev, next);
      // The first run asks itself, once its own check has passed.
      if (askBatteryNow(
        checkDone: done,
        started: _tunnelUp,
        onboarding: ref.read(onboardingProvider).active,
        verified: checkWorked(
          next,
          vpn: ref.read(vpnSettingProvider).enable,
          started: globalState.startTime,
        ),
      )) {
        unawaited(app?.requestBatteryExemption());
      }
      // The profile's own rules turned the check away: whether the server
      // answers is what Home can still tell.
      if (done && _tunnelUp && (next.ipInfo?.isRejected ?? false)) {
        unawaited(_testHomeServer());
      }
    });
    ref.listenManual(configProvider, (prev, next) {
      if (prev != next) {
        appController.savePreferencesDebounce();
      }
    });
    ref.listenManual(needUpdateGroupsProvider, (prev, next) {
      if (prev != next) {
        appController.updateGroupsDebounce();
      }
    });
  }

  bool get _tunnelUp =>
      ref.read(isStartProvider) &&
      ref.read(tunnelPhaseProvider) == TunnelPhase.none;

  /// Tests the server card's node; one that answers is a working VPN for
  /// the battery dialog, as a check that passed would be.
  Future<void> _testHomeServer() async {
    final server = homeServer(
      mode: ref.read(patchClashConfigProvider).mode,
      visible: ref.read(currentGroupsStateProvider).value,
      all: ref.read(groupsProvider),
    );
    if (server == null) return;
    await appController.testProxyDelay(server.name, server.testUrl);
    if (!mounted) return;
    final delay = ref.read(
      getDelayProvider(proxyName: server.name, testUrl: server.testUrl),
    );
    if (askBatteryNow(
      checkDone: true,
      started: _tunnelUp,
      onboarding: ref.read(onboardingProvider).active,
      verified: delay != null && delay > 0,
    )) {
      unawaited(app?.requestBatteryExemption());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    commonPrint.log('$state');
    if (state == AppLifecycleState.paused) {
      _isBackground = true;
    }
    if (state == AppLifecycleState.resumed) {
      final wasBackground = _isBackground;
      _isBackground = false;
      // One-way on purpose: gating the repair on isStartProvider made a wrong
      // value self-confirming, but letting the pull also stop things made it
      // race an in-flight start. Stops come from the service push.
      unawaited(appController.syncRunStateUp());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (wasBackground) {
          appController.clearDelay();
        }
        appController.tryCheckIp();
        if (system.isAndroid) {
          appController.tryStartCore();
          // Pick up a location grant/revoke made in system Settings while we
          // were backgrounded, so the network-rules banner never lies.
          ref.read(locationPermissionProvider.notifier).refresh();
          unawaited(ref.read(appUpdateProvider.notifier).maybeAutoCheck());
        }
      });
    } else {
      globalState.stopUpdateTasks();
    }
  }

  @override
  void didChangePlatformBrightness() {
    appController.updateBrightness();
  }

  @override
  Widget build(BuildContext context) {
    return _GroupsPolling(child: widget.child);
  }
}

// Url-test groups re-pick inside the core on every health check. Re-reading
// them while a screen shows the pick keeps the app on the node really in use.
class _GroupsPolling extends ConsumerStatefulWidget {
  final Widget child;

  const _GroupsPolling({required this.child});

  @override
  ConsumerState<_GroupsPolling> createState() => _GroupsPollingState();
}

class _GroupsPollingState extends ConsumerState<_GroupsPolling>
    with WidgetsBindingObserver, ActivePollingMixin<_GroupsPolling> {
  static const _pages = {PageLabel.dashboard, PageLabel.proxies};

  @override
  Duration get pollInterval => const Duration(seconds: 3);

  @override
  String get pollName => 'Groups';

  @override
  Future<void> poll() async {
    if (!_pages.contains(ref.read(currentPageLabelProvider))) return;
    if (!ref.read(isStartProvider) || globalState.delayTests > 0) return;
    await appController.updateGroups();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class AppEnvManager extends StatelessWidget {
  final Widget child;

  const AppEnvManager({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      if (globalState.isPre) {
        return Banner(
          message: 'DEBUG',
          location: BannerLocation.topEnd,
          child: child,
        );
      }
    }
    if (globalState.isCanary) {
      return Banner(
        message: 'CANARY',
        location: BannerLocation.topEnd,
        child: child,
      );
    }
    if (globalState.isPre) {
      return Banner(
        message: 'PRE',
        location: BannerLocation.topEnd,
        child: child,
      );
    }
    return child;
  }
}

/// Whether a check of the connection has just ended, with an answer or not;
/// also the quiet recheck of a tunnel that passed nothing, which shows no
/// loading, once its answer differs.
bool checkSettled(NetworkDetectionState? prev, NetworkDetectionState next) =>
    prev != null &&
    !next.isLoading &&
    (prev.isLoading ||
        (prev.route == CheckRoute.tunnelBroken &&
            next.route != CheckRoute.tunnelBroken));

/// Whether to ask for the battery exemption now: a check is done with the
/// tunnel up and worked for the mode it runs in ([verified], [checkWorked]),
/// and the first-run check screen is not on (it waits for its own check,
/// which the dialog would cover). A tunnel that passes nothing, or an answer
/// around it, is no working VPN to keep alive. Android asks once.
bool askBatteryNow({
  required bool checkDone,
  required bool started,
  required bool onboarding,
  required bool verified,
}) => checkDone && started && !onboarding && verified;

/// The check says what runs works: with the VPN ([vpn]), its answer passed
/// the core; in «Только порт», the core answered through the port, which a
/// check by the tunnel does not tell. The same rule the onboarding's check
/// keeps. Only a check of the start that runs ([started]) counts: one that
/// ran under the mode before a switch tells nothing of this one.
bool checkWorked(
  NetworkDetectionState check, {
  required bool vpn,
  required DateTime? started,
}) {
  final info = check.ipInfo;
  if (info == null || info.isRejected) return false;
  if (started == null || check.ranUnder != started) return false;
  return vpn
      ? check.route == CheckRoute.viaCore
      : check.route == CheckRoute.none;
}
