part of '../controller.dart';

extension CommonControllerExt on AppController {
  // Switches to a tab of the bottom bar; every other screen is pushed by
  // `IskraRoutes`.
  void toPage(PageLabel pageLabel) {
    _ref.read(currentPageLabelProvider.notifier).value = pageLabel;
  }

  // The service owns run state; this mirrors it into UI state without issuing
  // another start/stop back at it, and without touching the core listener that
  // handleStart/handleStop own. Every path that learns the real state — the
  // Kotlin push, the resume pull, cold init — lands here, so the run state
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
    _ref.read(runStateProvider.notifier).report(startTime);
    final tunnel = _ref.read(tunnelRunProvider.notifier);
    if (startTime != null) {
      final isNew = reportRunUp(
        tunnel,
        startTime,
        now: DateTime.now(),
        readStats: () => app?.getHealthStats(),
      );
      if (!wasStart) addCheckIp();
      // A start request may find the tunnel up, so only a new one is read.
      if (isNew) {
        unawaited(
          readTunnelRunApps(
            tunnel,
            startTime,
            read: () async => readTunnelApps(await appPath.homeDirPath),
            accepted: () => _ref.read(appliedCoreProvider).accessControl,
            check: checkTunnelApps,
          ),
        );
      }
      return;
    }
    tunnel.down();
    if (wasStart) {
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = const Traffic();
      tunnel.baseline(null);
      addCheckIp();
      // A core that died with the tunnel has no counters to reset, and
      // asking would hold its recovery for the wait.
      if (coreController.isCompleted) await coreController.resetTraffic();
    }
  }

  /// Repairs the "service is up, UI thinks it is down" case. Deliberately
  /// one-way: a start in flight reports runTime 0 for a few ms, and letting the
  /// pull act on that would tear the UI down mid-connect. Genuine stops arrive
  /// on the push instead, which cannot race a start.
  Future<void> syncRunStateUp() async {
    if (_ref.read(isStartProvider)) return;
    final fromService = await _serviceStartTime();
    if (fromService == null) return;
    await applyRunState(fromService);
  }

  Future<void> syncRunState() async => applyRunState(await _serviceStartTime());

  Future<DateTime?> _serviceStartTime() async {
    final fromService = await service?.getRunTime();
    commonPrint.log(
      'service.getRunTime=$fromService '
      'previous=${_ref.read(runStateProvider).startTime}',
    );
    return fromService;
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

/// Marks the run that started at [startTime] as up; true when it is a new
/// run. A new run asks for its usage baseline: per run, not per change of
/// the start flag, as the app's own start shows as running before Android
/// confirms it. Only a tunnel that just came up yields an honest baseline:
/// joining one that was running already would label "since the app opened"
/// as "since connect", so it is left without one and reported as since-boot.
bool reportRunUp(
  TunnelRunNotifier tunnel,
  DateTime startTime, {
  required DateTime now,
  required Future<HealthStats?>? Function() readStats,
}) {
  final isNew = tunnel.up(startTime);
  if (!isNew) return false;
  if (now.difference(startTime) > const Duration(seconds: 10)) {
    tunnel.baseline(null);
  } else if (readStats() case final stats?) {
    unawaited(tunnel.readBaseline(startTime, stats));
  }
  return true;
}

/// Reads ([read]) the app set the tunnel that started at [startTime] was
/// established with, and has an apply that landed before the read, with
/// nothing to compare then, compared now ([check]): the set accepted with
/// the config the core runs ([accepted]), which a rebuild would take. None
/// accepted yet: the apply to come compares.
///
/// A set that cannot be read is logged and stays unknown, so an app-set
/// change rebuilds nothing until the next start. Taking unknown for changed
/// would rebuild at every apply, the one after each rebuild's own start
/// included, for as long as the file does not read.
Future<void> readTunnelRunApps(
  TunnelRunNotifier tunnel,
  DateTime startTime, {
  required Future<AccessControlProps?> Function() read,
  required AccessControlProps? Function() accepted,
  required void Function(AccessControlProps current) check,
}) async {
  final AccessControlProps? apps;
  try {
    apps = await read();
  } catch (e) {
    commonPrint.log(
      "the tunnel's app set does not read: ${errorText(e)}",
      logLevel: LogLevel.warning,
    );
    return;
  }
  if (apps == null) {
    commonPrint.log(
      "the tunnel's app set is not known ($tunnelAppsFileName is missing "
      'or does not read): a change of the apps applies at the next start',
      logLevel: LogLevel.warning,
    );
    return;
  }
  if (!tunnel.appsRead(startTime, apps)) return;
  if (accepted() case final current?) check(current);
}
