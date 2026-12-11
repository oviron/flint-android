import 'dart:async';
import 'dart:io';

import 'package:flint/services/profile_queue.dart';
import 'package:flint/providers/own_route.dart';
import 'package:flint/common/common.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/library/swap.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final runControllerProvider = Provider<RunController>(RunController.new);

/// Starts and stops what runs, the core's listeners and the service's
/// tunnel, in turn ([statusQueueProvider]); connects the core and mirrors the
/// run state the service reports.
class RunController {
  final Ref _ref;

  RunController(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  Service? get _service => _ref.read(servicePluginProvider);

  Gate get _startup => _ref.read(startupGateProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  ProxiesController get _proxies => _ref.read(proxiesControllerProvider);

  /// Starts or stops what runs, as the person or the service asks: after
  /// the launch, which owns connecting the core and the first start until it
  /// settles, and in turn with every other start and stop. [request]: the
  /// number the service handed over with the request this carries out; none
  /// for the app's own.
  Future<void> updateStatus(bool isStart, {int? request}) {
    final lane = _ref.read(statusQueueProvider)..ask(isStart);
    return _startup.after(
      () => lane.run(() => _updateStatus(isStart, request: request)),
    );
  }

  /// Builds the tunnel again for options it takes only when established:
  /// its stop, which keeps the service's recovery armed, and its start, as
  /// one turn of the lane after the launch. A stop queued ahead wins, and
  /// what brought it may have changed back by its turn: then [stillDue]
  /// says so, and the tunnel stays. [proceeding] hears when it goes ahead.
  /// [request]: the network rule's switch it is for. Once its stop is out,
  /// it has one end other than a start that runs: a final stop, whatever
  /// kept the start from running (a port taken, listeners that did not
  /// open, an error).
  Future<void> rebuild({
    int? request,
    bool Function()? stillDue,
    void Function()? proceeding,
  }) {
    final lane = _ref.read(statusQueueProvider);
    return _startup.after(
      () => lane.run(() async {
        if (!_ref.read(isStartProvider)) return;
        if (stillDue != null && !stillDue()) return;
        proceeding?.call();
        // What was asked when it began: its final stop speaks for that.
        final since = lane.lastWish;
        await handleStop(request: request, rebuild: true);
        _rebuilding = true;
        var running = false;
        try {
          await _updateStatus(true, request: request);
          running =
              _listenersUp && _ref.read(runStateProvider).startTime != null;
        } finally {
          _rebuilding = false;
          if (!running) await _finalStop(request, since: since);
        }
      }),
    );
  }

  /// Starts on a config applied first, whatever the port: the launch's own
  /// start, and the start of a core restarted. In turn, without waiting for
  /// the launch, which may be what runs it.
  Future<void> startApplying() {
    final lane = _ref.read(statusQueueProvider)..ask(true);
    return lane.run(() => _updateStatus(true, kind: _StartKind.applying));
  }

  // The listeners this session started on the core and has not stopped:
  // with a config the core took, what actually runs from the app. A
  // restart's shutdown takes them with the old process.
  bool _listenersUp = false;

  // A rebuild's stop has gone out, with the service's recovery kept armed
  // for the start that follows it.
  bool _rebuilding = false;

  /// For an apply refused before any config of this run was taken: in its
  /// turn of the lane, without waiting for the launch (which may run it),
  /// stops what shows as running when nothing actually runs, that is when
  /// no config the core took is known or its listeners are not up. A start
  /// that came first in the lane and runs is left as it is. Not a stop
  /// asked for: what was last asked (a start) stays the last word, for a
  /// recovery after a crash. Logs what it found either way.
  Future<void> stopIfNothingRuns() =>
      _ref.read(statusQueueProvider).run(() async {
        if (!_ref.read(isStartProvider)) {
          commonPrint.log('refused apply: nothing shows as running');
          return;
        }
        final config = _ref.read(appliedCoreProvider).config;
        if (config != null && _listenersUp) {
          commonPrint.log('refused apply: what runs since was taken; kept');
          return;
        }
        commonPrint.log(
          'refused apply: shown running with '
          '${config == null ? 'no config the core took' : 'no listeners up'}'
          '; stopping',
        );
        await _updateStatus(false);
      });

  // For requests made against a state that may change before they run, such as
  // a tile action queued behind the stop before it, or one sent while the
  // launch runs.
  // [restoring]: the service brings back a tunnel that died.
  Future<void> ensureStatus(
    bool isStart, {
    int? request,
    bool restoring = false,
  }) {
    final lane = _ref.read(statusQueueProvider);
    // A restore asks nothing of its own: whether it still may run is
    // weighed in its turn, after whatever came before it (a stop, the final
    // stop of a rebuild that failed).
    if (!restoring) lane.ask(isStart);
    if (!_startup.isOpen) {
      commonPrint.log('ensureStatus($isStart) waits for the launch');
    }
    return _startup.after(
      () => lane.run(() {
        if (restoring && !lane.mayRestore()) {
          return Future.value();
        }
        final current = _ref.read(isStartProvider);
        if (isStart ? current && _core.isCompleted : !current) {
          return Future.value();
        }
        return _updateStatus(isStart, request: request);
      }),
    );
  }

  // Runs for [request]: when the core is gone, the start restarts it and asks
  // for the start again through updateStatus, which must still echo it.
  Future<void> _updateStatus(
    bool isStart, {
    _StartKind kind = _StartKind.checked,
    int? request,
  }) => forRequest(request, () async {
    if (!isStart) return _stop(request);
    // A start clears a stop asked for once the tunnel is up.
    await _core.pendingTrafficReset;
    switch (kind) {
      case _StartKind.applying:
        await _applyThenListen(request);
      case _StartKind.checked:
        await _checkedStart(request);
    }
  });

  // A start after the launch. "Port only" is its port: one another program
  // holds is no start, asked again at every start. A core gone is brought
  // back with the tunnel; with no config the core took this session, one is
  // applied before anything goes up; else the listeners go up on the config
  // it runs and the profile is applied again after.
  Future<void> _checkedStart(int? request) async {
    if (!await _portIsFree()) return;
    if (await tryStartCore(true)) return;
    if (!_ref.read(initProvider)) return;
    if (_ref.read(appliedCoreProvider).config == null) {
      return _applyThenListen(request);
    }
    _markTunnelState();
    if (!await _startListening(request)) return;
    _applier.applyProfileDebounce(force: true, silence: true);
  }

  // The profile applied first, whatever the port, and the listeners and the
  // tunnel up on the config it applied: they decide on its port.
  Future<void> _applyThenListen(int? request) => _applier.applyProfile(
    force: true,
    onConfigApplied: () {
      _markTunnelState();
      return _startListening(request);
    },
  );

  Future<void> _stop(int? request) async {
    // A stop asked for is final.
    _ref.read(tunnelRunProvider.notifier).lost(false);
    _ref.read(tunnelRunProvider.notifier).down();
    await handleStop(request: request);
    _ref.read(trafficsProvider.notifier).clear();
    _ref.read(totalTrafficProvider.notifier).value = const Traffic();
    _ref.read(runStateProvider.notifier).report(null);
    addCheckIp();
    // Last, so a reconnecting core does not stall the stop UI; a start waits for it.
    await _core.resetTraffic();
  }

  /// [request]: the number the service handed over for this stop.
  /// [rebuild]: a start of the app's follows, so the service keeps its
  /// recovery armed until that start settles.
  Future<void> handleStop({int? request, bool rebuild = false}) async {
    _ref.read(runStateProvider.notifier).stop();
    final id = _callNumber(request);
    // Only the tunnel closes: the core keeps its port (listener.Cleanup),
    // which stays ours.
    await _core.stopListener();
    _listenersUp = false;
    // :remote closes the core's connections once the tunnel is down
    // (stopWithCore), whoever asked for the stop.
    if (id != null) await _service?.stop(id, rebuild: rebuild);
  }

  /// The number a start or stop is sent with: the request the service handed
  /// over, the one it runs for ([forRequest]), or one of the app's own.
  int? _callNumber(int? request) =>
      request ?? requestInScope ?? _service?.ownRequest();

  // The listeners open the port the core's config has: "Port only" does
  // not start on one another program holds.
  Future<bool> _startListening(int? request) async {
    final config = _ref.read(patchClashConfigProvider);
    final vpn = _ref.read(vpnSettingProvider).enable;
    final use = PortUse(
      _ref.read(appliedCoreProvider).port ?? config.mixedPort,
      lan: config.allowLan,
      bindAddress: await _bindAddress(),
      refuse: !vpn,
      // "Port only" is its port: running is the core answering on it.
      verify: !vpn,
    );
    if (system.isAndroid && vpn) {
      // The service builds the tunnel from the state it was last sent: send
      // the one with the app set accepted with the config now, not when a
      // listener passes it on.
      await _service?.syncState(
        _ref.read(sharedStateProvider).needSyncSharedState,
      );
    }
    final started = await _handleStart(use, request);
    // Started, nothing is taken any more.
    _ref.read(portTakenProvider.notifier).set(started ? null : use.port);
    if (!started) {
      commonPrint.log(
        'port ${use.port} is taken by another program',
        logLevel: LogLevel.warning,
      );
    }
    return started;
  }

  /// The `bind-address` of the config the core runs: the one applied here,
  /// else the file it loads (a start from the tile before the app).
  Future<String> _bindAddress() async {
    final applied = _ref.read(appliedCoreProvider).config;
    if (applied != null) return bindAddressOf(applied);
    try {
      final file = File(await appPath.configFilePath);
      return await file.exists()
          ? bindAddressOfYaml(await file.readAsString())
          : '*';
    } on FileSystemException {
      return '*';
    }
  }

  /// Starts what runs: the core's listeners, which open the [port], then the
  /// service. False, with nothing started, when the gate refused the port.
  /// [request]: the number the service handed over for this start.
  Future<bool> _handleStart(PortUse port, int? request) async {
    final runState = _ref.read(runStateProvider.notifier);
    final before = runState.request();
    final since = _ref.read(statusQueueProvider).lastWish;
    final starter = _service;
    final id = _callNumber(request);
    // From the mark on, news of an earlier call no longer clears it.
    starter?.awaitStart(id);
    final (:started, taken: _) = await _core.startListener(port: port);
    if (!started) {
      starter?.awaitStart(null);
      // Refused, or the core did not answer on its port: its listeners
      // stay down.
      await _core.stopListener();
      _listenersUp = false;
      runState.revert(before);
      // What ran before went with the listeners. A rebuild ends that itself.
      if (before != null && !_rebuilding) {
        await _finalStop(request, since: since);
      }
      return false;
    }
    _listenersUp = true;
    // The first start asks for the VPN in Android's own dialog.
    if (starter != null && id != null) {
      try {
        await overFlint(() => starter.start(id));
      } catch (_) {
        // The listeners are open and the service did not take the start:
        // the same end as any start that did not run. A rebuild ends its
        // own.
        if (!_rebuilding) await _finalStop(request, since: since);
        rethrow;
      }
    }
    runState.publish();
    return true;
  }

  // The one end of a start that did not run after something ran, or after
  // a rebuild's stop. Off first, so a crash of the core meanwhile is no
  // tunnel lost to bring back; the wish off on behalf of the one it ran for
  // ([since]), unless a newer one was asked meanwhile, so a recovery
  // waiting in the lane drops itself; listeners still open closed here, as
  // the service may be past what would close them; the service stopped for
  // good, so its recovery brings nothing back. The reason (a port taken)
  // stays as it was told.
  Future<void> _finalStop(int? request, {required int since}) async {
    final runState = _ref.read(runStateProvider.notifier)..stop();
    _ref.read(statusQueueProvider).askFor(false, since: since);
    // Each step on its own: one that fails is logged and the next still
    // runs, and the error of the start that did not run is the one told.
    if (_listenersUp) {
      _listenersUp = false;
      await _bestEffort('close the listeners', _core.stopListener);
    }
    final tunnel = _ref.read(tunnelRunProvider.notifier)
      ..lost(false)
      ..down();
    commonPrint.log('the start did not run: a final stop');
    final service = _service;
    final id = _callNumber(request);
    if (service != null && id != null) {
      await _bestEffort('stop the service', () => service.stop(id));
    }
    await _bestEffort('show it off', () async {
      runState.report(null);
      tunnel.baseline(null);
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = const Traffic();
      addCheckIp();
    });
  }

  Future<void> _bestEffort(String step, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      commonPrint.log(
        'final stop: could not $step: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  /// Whether "Port only" may listen on its port now: true with the VPN,
  /// which does not live by it. A port another program holds is reported.
  Future<bool> _portIsFree() async {
    if (_ref.read(vpnSettingProvider).enable) {
      _ref.read(portTakenProvider.notifier).set(null);
      return true;
    }
    final config = _ref.read(patchClashConfigProvider);
    // A port our core holds is ours, not taken: as on a switch from the VPN,
    // a start after the launch opened it, or one after the tile's.
    final free = await claimPort(
      config.mixedPort,
      lan: config.allowLan,
      bindAddress: await _bindAddress(),
    );
    _ref.read(portTakenProvider.notifier).set(free ? null : config.mixedPort);
    if (!free) {
      commonPrint.log(
        'port ${config.mixedPort} is taken by another program',
        logLevel: LogLevel.warning,
      );
    }
    return free;
  }

  // The tunnel takes its VpnOptions when it is established, not when a config
  // is applied; noting them only here lets VpnManager see a later change of
  // the system proxy, IPv6, MTU and the like and re-establish for it.
  void _markTunnelState() {
    if (system.isAndroid) {
      _ref
          .read(tunnelRunProvider.notifier)
          .established(_ref.read(vpnStateProvider));
    }
  }

  // The tunnel keeps the app list it was established with; another needs a new one.
  void checkTunnelApps(AccessControlProps current) {
    final tunnel = _ref.read(tunnelRunProvider).apps;
    if (tunnel != null && !tunnel.sameTunnelApps(current)) {
      // A network rule's switch brings about the new tunnel: it is the rule's.
      _ref
          .read(vpnReestablishSignalProvider.notifier)
          .bump(request: requestInScope);
    }
  }

  void addCheckIp() {
    _ref.read(checkIpNumProvider.notifier).add();
  }

  void tryCheckIp() {
    // No answer, or a tunnel that passed nothing: back in the app, look again.
    final isTimeout = _ref.read(
      networkDetectionProvider.select(
        (state) =>
            (state.ipInfo == null && state.isLoading == false) ||
            state.route == CheckRoute.tunnelBroken,
      ),
    );
    if (!isTimeout) {
      return;
    }
    _ref.read(checkIpNumProvider.notifier).add();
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
    final route = _ref.read(ownRouteProvider.notifier);
    if (route.reported(startTime, vpn: _ref.read(vpnSettingProvider).enable)) {
      request.dropConnections();
      // Up from anywhere (the tile, a network rule, a restore): the check
      // looks at this tunnel.
      if (_ref.read(ownRouteProvider).tunnel) addCheckIp();
    }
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
      if (_core.isCompleted) await _core.resetTraffic();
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
    final fromService = await _service?.getRunTime();
    commonPrint.log(
      'service.getRunTime=$fromService '
      'previous=${_ref.read(runStateProvider).startTime}',
    );
    return fromService;
  }

  /// False when the core could not be set up (the bundled geo databases
  /// could not be copied): nothing is applied or started then, and Home says
  /// why.
  Future<bool> initCore() async {
    final isInit = await _core.isInit;
    final version = _ref.read(versionProvider);
    if (isInit) {
      await _proxies.updateGroups();
      return true;
    }
    try {
      await _core.init(version);
      return true;
    } catch (e) {
      _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      _ref.read(coreFailureProvider.notifier).report(errorText(e));
      return false;
    }
  }

  Future<void> connectCore() async {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    final message = await _core.preload(_ref.read(sharedStateProvider));
    if (message.isNotEmpty) {
      _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      _ref.read(coreFailureProvider.notifier).report(coreFailureText(message));
      return;
    }
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    _ref.read(coreFailureProvider.notifier).clear();
  }

  // Runs in the status queue, so a dashboard restart and a resume start cannot
  // both connect the core: CoreLib.preload completes its completer only once.
  /// Restarts the core; the tunnel comes back up when [start] says so, or,
  /// with no word, when it went down with the core's process
  /// ([TunnelRun.lostToCrash]).
  Future<void> restartCore([bool? start]) => _startup.after(
    () => _ref
        .read(statusQueueProvider)
        .run(
          () => _restartCore(
            restartStartsTunnel(
              asked: start,
              lostToCrash: _ref.read(tunnelRunProvider).lostToCrash,
            ),
          ),
        ),
  );

  Future<void> _restartCore(bool start) async {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    // Not while an apply or an update is with the core: the old process
    // could take it after the new one took the restart's. In turn with the
    // profile lane; asked from within its turn, it runs there.
    await _ref.read(profileQueueProvider).run(() => _core.shutdown(true));
    // The old process took its listeners with it.
    _listenersUp = false;
    _proxies.clearDelay();
    await connectCore();
    // Nothing to set up or start without it; Home says why.
    if (_ref.read(coreStatusProvider) != CoreStatus.connected) return;
    if (!await initCore()) return;
    if (start || _ref.read(isStartProvider)) {
      await startApplying();
    } else {
      await _applier.applyProfile(force: true);
    }
  }

  /// What a recycle of the core's process has this controller do.
  CoreRecycle get coreRecycle =>
      (stop: () => updateStatus(false), restartCore: restartCore);

  Future<bool> tryStartCore([bool start = false]) async {
    if (!_startup.isOpen) {
      return false;
    }
    return _ref.read(statusQueueProvider).run(() async {
      if (_core.isCompleted) {
        return false;
      }
      await _restartCore(start);
      return true;
    });
  }
}

/// Opens when the launch settles: until then the launch owns connecting the
/// core, and what is asked of the tunnel waits for it.
final startupGateProvider = Provider<Gate>((_) => Gate());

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

// How a start goes: [applying] applies the profile first whatever the port
// (the launch's own, a restarted core's); [checked] checks the port and the
// core first (any start after the launch).
enum _StartKind { applying, checked }
