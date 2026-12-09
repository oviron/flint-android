part of '../controller.dart';

extension CommonControllerExt on AppController {
  // Switches to a tab of the bottom bar; every other screen is pushed by
  // `IskraRoutes`.
  void toPage(PageLabel pageLabel) {
    _ref.read(currentPageLabelProvider.notifier).value = pageLabel;
  }

  void updateStart() {
    updateStatus(!_ref.read(isStartProvider));
  }

  void updateMode() {
    _ref.read(patchClashConfigProvider.notifier).update((state) {
      final index = Mode.values.indexWhere((item) => item == state.mode);
      if (index == -1) {
        return null;
      }
      final nextIndex = index + 1 > Mode.values.length - 1 ? 0 : index + 1;
      return state.copyWith(mode: Mode.values[nextIndex]);
    });
  }

  void updateRunTime() {
    final startTime = globalState.startTime;
    if (startTime != null) {
      final startTimeStamp = startTime.millisecondsSinceEpoch;
      final nowTimeStamp = DateTime.now().millisecondsSinceEpoch;
      final delta = nowTimeStamp - startTimeStamp;
      _ref.read(runTimeProvider.notifier).value = delta;
      if (delta < 1000) {
        commonPrint.log('updateRunTime delta=$delta startTime=$startTime');
      }
    } else {
      commonPrint.log('updateRunTime startTime=null (timer will hide)');
      _ref.read(runTimeProvider.notifier).value = null;
    }
  }

  // The service owns run state; this mirrors it into UI state without issuing
  // another start/stop back at it, and without touching the core listener that
  // handleStart/handleStop own. Every path that learns the real state — the
  // Kotlin push, the resume pull, cold init — lands here, so `runTimeProvider`
  // can no longer drift from the tunnel the tile reports.
  Future<void> applyRunState(DateTime? startTime) async {
    final wasStart = _ref.read(isStartProvider);
    // The service's word, also on a start or a stop from the app, which
    // marks the tunnel before it is there.
    OwnRoute.reported(
      startTime,
      vpn: _ref.read(vpnSettingProvider).enable,
      changed: () {
        request.dropConnections();
        // Up from anywhere (the tile, a network rule, a restore): the check
        // looks at this tunnel.
        if (OwnRoute.tunnel) addCheckIp();
      },
    );
    globalState.startTime = startTime;
    updateRunTime();
    if (startTime != null) {
      globalState.tunnelLostToCrash = false;
      if (!wasStart) {
        unawaited(globalState.startUpdateTasks([updateRunTime, updateTraffic]));
        _captureHealthBaseline(startTime);
        addCheckIp();
      }
      // A start request may find the tunnel up, so only a new one is read.
      if (globalState.tunnelAccessControlStart != startTime) {
        globalState.tunnelAccessControlStart = startTime;
        globalState.tunnelAccessControl = null;
        unawaited(
          preferences
              .getTunnelAccessControl()
              .then((acl) async {
                if (globalState.tunnelAccessControlStart != startTime) return;
                globalState.tunnelAccessControl = acl;
                // An apply that landed before this read had nothing to compare.
                checkTunnelApps(
                  await _ref.read(effectiveAccessControlProvider.future),
                );
              })
              .catchError((_) {}),
        );
      }
      return;
    }
    globalState.tunnelAccessControl = null;
    globalState.tunnelAccessControlStart = null;
    globalState.stopUpdateTasks();
    if (wasStart) {
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = const Traffic();
      globalState.healthBaseline = null;
      addCheckIp();
      // A core that died with the tunnel has no counters to reset, and
      // asking would hold its recovery for the wait.
      if (coreController.isCompleted) await coreController.resetTraffic();
    }
  }

  // Only a tunnel that just came up yields an honest baseline. Joining one that
  // was already running would label "since the app opened" as "since connect",
  // so that case is left without a baseline and reported as since-boot instead.
  void _captureHealthBaseline(DateTime startTime) {
    if (DateTime.now().difference(startTime) > const Duration(seconds: 10)) {
      globalState.healthBaseline = null;
      return;
    }
    unawaited(
      app?.getHealthStats().then((stats) {
            globalState.healthBaseline = stats;
          }) ??
          Future.value(),
    );
  }

  /// Repairs the "service is up, UI thinks it is down" case. Deliberately
  /// one-way: a start in flight reports runTime 0 for a few ms, and letting the
  /// pull act on that would tear the UI down mid-connect. Genuine stops arrive
  /// on the push instead, which cannot race a start.
  Future<void> syncRunStateUp() async {
    if (_ref.read(isStartProvider)) {
      // State is already right, but the pause handler stopped the 1s UI loop
      // and applyRunState only restarts it on a stopped->running transition —
      // without this, traffic and run time freeze after every resume.
      unawaited(globalState.startUpdateTasks());
      return;
    }
    await globalState.updateStartTime();
    final fromService = globalState.startTime;
    if (fromService == null) return;
    await applyRunState(fromService);
  }

  Future<void> syncRunState() async {
    await globalState.updateStartTime();
    await applyRunState(globalState.startTime);
  }

  Future<void> updateTraffic() async {
    final traffic = await coreController.getTraffic();
    _ref.read(trafficsProvider.notifier).addTraffic(traffic);
    _ref.read(totalTrafficProvider.notifier).value = await coreController
        .getTotalTraffic();
  }

  Future<T?> loadingRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    required LoadingTag? tag,
    bool silence = false,
  }) async {
    return safeRun(
      futureFunction,
      silence: silence,
      title: title,
      onStart: () {
        if (tag == null) {
          return;
        }
        _ref.read(loadingProvider(tag).notifier).start();
      },
      onEnd: () {
        if (tag == null) {
          return;
        }
        _ref.read(loadingProvider(tag).notifier).stop();
      },
    );
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    VoidCallback? onStart,
    VoidCallback? onEnd,
    bool silence = true,
    bool rethrowOnError = false,
  }) async {
    try {
      if (onStart != null) {
        onStart();
      }
      final res = await futureFunction();
      return res;
    } catch (e, s) {
      commonPrint.log(
        '$title ===> ${errorText(e)}, $s',
        logLevel: rethrowOnError ? LogLevel.error : LogLevel.warning,
      );
      if (silence) {
        globalState.showNotifier(errorText(e));
      } else {
        unawaited(
          globalState.showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorText(e)),
            // A report, not a question: one button to close it.
            confirmText: appLocalizations.actionClose,
            cancelable: false,
          ),
        );
      }
      if (rethrowOnError) rethrow;
      return null;
    } finally {
      if (onEnd != null) {
        onEnd();
      }
    }
  }
}
