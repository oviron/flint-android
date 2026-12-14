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
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final runControllerProvider = Provider<RunController>(RunController.new);

/// Brings what runs, the core's listeners and the service's tunnel, to the
/// last wish ([StatusQueue.wish]). Each entry point records a wish (a
/// recovery, a rebuild and a refused apply ask none of their own) and
/// queues a turn of the status lane, which weighs the latest wish against
/// what actually runs and makes the one move between them: a start, a
/// final stop, a rebuild, or nothing. A start that did not come up ends as
/// a final stop with the wish off on its behalf. Also connects the core and
/// mirrors the run state the service reports.
class RunController {
  final Ref _ref;

  RunController(this._ref) {
    _ref.listen(tunnelPhaseProvider, (previous, phase) {
      final busy = phase != TunnelPhase.none;
      if (busy == (previous != null && previous != TunnelPhase.none)) return;
      _serviceStart = busy ? _lane.wish?.seq ?? 0 : null;
    }, fireImmediately: true);
  }

  CoreController get _core => _ref.read(coreControllerProvider);

  Service? get _service => _ref.read(servicePluginProvider);

  Gate get _startup => _ref.read(startupGateProvider);

  StatusQueue get _lane => _ref.read(statusQueueProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  ProxiesController get _proxies => _ref.read(proxiesControllerProvider);

  // The listeners this session started on the core and has not stopped:
  // with a config the core took, what actually runs from the app. A
  // restart's shutdown takes them with the old process.
  bool _listenersUp = false;

  // The number of the wish last carried out. A run it brought up that went
  // down by itself (the core's process died, Android's consent refused)
  // comes back only for a newer wish or a turn that recovers.
  int? _served;

  // The number of the last wish when the service began a start of its own
  // (a restore, one waiting for Android's consent); null while none is
  // under way.
  int? _serviceStart;

  /// Asks for what runs to be on or off: the newest wish, carried out in
  /// its turn after the launch, which owns the first start. [request]: the
  /// number the service handed over with it (the tile, a network rule).
  /// [stands]: asked in the wish's turn ([RunWish.stands]).
  Future<void> want(
    bool on, {
    WishSource source = WishSource.user,
    int? request,
    bool Function()? stands,
  }) {
    _lane.want(on, source: source, request: request, stands: stands);
    if (!_startup.isOpen) commonPrint.log('the wish waits for the launch');
    return _startup.after(() => _lane.run(() => _reconcile(const _Turn())));
  }

  /// The service brings back a tunnel that went down by itself. It asks
  /// nothing of its own: the last wish decides in its turn, after whatever
  /// came before (a stop, a start that did not run); before any was made,
  /// the tunnel comes back. [request]: the number its start echoes.
  Future<void> recover({int? request}) => _startup.after(
    () => _lane.run(() => _reconcile(_Turn(request: request, recovers: true))),
  );

  /// The launch's turn, which does not wait for the launch: [on] when a
  /// tunnel runs already or starts with the app, unless something was
  /// asked for meanwhile, which is newer, and while it [stands] (the
  /// network rules may keep the VPN off). The profile is applied first,
  /// whatever the port, and also when nothing starts.
  Future<void> launchRun({required bool on, bool Function()? stands}) {
    if (on && _lane.wish == null) {
      _lane.want(true, source: WishSource.launch, stands: stands);
    }
    return _lane.run(() => _reconcile(const _Turn(applying: true)));
  }

  /// Builds the tunnel again for options it takes only when established:
  /// its stop, which keeps the service's recovery armed, and its start, in
  /// one turn after the launch. Only of a tunnel that shows as running and
  /// is still wished on (a stop asked for since has its own turn), and only
  /// while [stillDue] says what brought it has not changed back.
  /// [proceeding] hears when it goes ahead. [request]: the network rule's
  /// switch it is for. A start that does not run ends it as a final stop.
  Future<void> rebuild({
    int? request,
    bool Function()? stillDue,
    void Function()? proceeding,
  }) => _startup.after(
    () => _lane.run(() async {
      final wish = _lane.wish;
      if (wish?.on == false || !_ref.read(isStartProvider)) return;
      if (stillDue != null && !stillDue()) return;
      proceeding?.call();
      await forRequest(request, () => _start(wish, rebuild: true));
    }),
  );

  /// An apply was refused before any config of this run was taken. In its
  /// turn, without waiting for the launch (which may be what runs it): what
  /// shows as running stops when nothing actually runs, that is when no
  /// config the core took is known or its listeners are not up, with the
  /// wish then last off on its behalf. A start that came first in the lane
  /// and runs is left as it is. Within a turn of the lane, the refusal is
  /// that turn's start's, which ends itself.
  Future<void> refused() {
    final lane = _lane;
    if (lane.inTurn) return Future.value();
    final seq = lane.wish?.seq;
    return lane.run(() async {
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
      lane.failed(seq);
      await _stop(service: _serviceMayStop);
    });
  }

  // One turn: the latest wish against what actually runs, and the move
  // between them, echoing the turn's own request (a recovery's) or the
  // wish's.
  Future<void> _reconcile(_Turn turn) {
    final wish = _lane.wish;
    return forRequest(turn.request ?? wish?.request, () async {
      if (!(wish?.on ?? turn.recovers)) {
        if (_shown || _endsServiceStart(wish)) await _stop();
        if (turn.applying) await _applier.applyProfile(force: true);
        return;
      }
      if (_running) return;
      if (wish != null && wish.seq == _served && !turn.recovers) {
        commonPrint.log('$wish went down by itself: kept down');
        if (turn.applying) await _applier.applyProfile(force: true);
        return;
      }
      await _start(wish, applying: turn.applying);
    });
  }

  // A start marked, or a run the service reported, and no stop done since.
  bool get _shown {
    final run = _ref.read(runStateProvider);
    return run.startTime != null || run.runningSince != null;
  }

  // Whether [wish] ends a start the service began itself, which Dart sees
  // only as its phase until it is up: a stop asked for (by the person, by
  // the service) after it began does. With no wish yet, an older one, or a
  // start of the app's that did not run, it is left to come up, and Dart
  // shows what it brings.
  bool _endsServiceStart(RunWish? wish) {
    final since = _serviceStart;
    return since != null &&
        wish != null &&
        !wish.on &&
        wish.seq > since &&
        (wish.source == WishSource.user || wish.source == WishSource.service);
  }

  // What actually runs from the app: shown, on a core that answers, with
  // the listeners this session started.
  bool get _running =>
      _ref.read(isStartProvider) && _core.isCompleted && _listenersUp;

  bool _isAtomicVpnRebuild() =>
      system.isAndroid &&
      _ref.read(tunnelRunProvider).vpnState?.vpnProps.enable == true &&
      _ref.read(vpnSettingProvider).enable;

  // Brings what runs up for [wish], after a stop of its own that keeps the
  // service's recovery armed for a [rebuild]. When both the running and target
  // modes are Android VPN, skips stopping the old tunnel so VpnService.establish()
  // replaces it atomically without a leak window.
  Future<void> _start(
    RunWish? wish, {
    bool applying = false,
    bool rebuild = false,
  }) async {
    _served = wish?.seq;
    // Asked again before each step that cannot be taken back: the wish, or
    // a newer one for a run, still stands. A stop asked for meanwhile, or a
    // network rule's start a later decision does not want (with the tunnel
    // down the service sends no stop), ends the start before it goes up.
    bool wanted() {
      final now = _lane.wish;
      if (wish == null) return now?.on ?? true;
      return now != null && now.on && now.seq >= wish.seq;
    }

    final atomicRebuild = rebuild && _isAtomicVpnRebuild();
    var ran = false;
    try {
      if (rebuild && !atomicRebuild) {
        _ref.read(runStateProvider.notifier).stop();
        await _core.stopListener();
        _listenersUp = false;
        final id = _callNumber();
        if (id != null) await _service?.stop(id, rebuild: true);
      }
      final up = await _bringUp(applying, wanted, atomicRebuild: atomicRebuild);
      // Carried out only once the listeners and the service's start ran.
      if (up == true && wish != null) _lane.carriedOut(wish.seq);
      ran = up ?? !rebuild;
    } finally {
      if (!ran) await _failed(wish, rebuild: rebuild);
    }
  }

  // True once the listeners are up and the start is through; null when the
  // core it needs did not come back. [applying]: the profile goes first,
  // whatever the port (the launch's start, a restarted core's). Otherwise
  // "Port only" does not start on a port another program holds, a core
  // gone comes back first, and the profile goes first when the core runs
  // none of this session's; else it is applied again after.
  Future<bool?> _bringUp(
    bool applying,
    bool Function() wanted, {
    bool atomicRebuild = false,
  }) async {
    // A start clears a stop asked for once the tunnel is up.
    await _core.pendingTrafficReset;
    if (!applying) {
      if (!await _portIsFree()) return false;
      if (_core.isCompleted && _ref.read(appliedCoreProvider).config != null) {
        final up = await _listen(wanted, atomicRebuild: atomicRebuild);
        if (up) _applier.applyProfileDebounce(force: true, silence: true);
        return up;
      }
      // A new core runs no config yet, whatever the old one took.
      if (!_core.isCompleted && !await _reconnect()) return null;
    }
    // Up on the config it applied, which decides the port. What they
    // throw, the apply takes for its own failure: no start all the same.
    var up = false;
    await _applier.applyProfile(
      force: true,
      onConfigApplied: () async =>
          up = await _listen(wanted, atomicRebuild: atomicRebuild),
    );
    return up;
  }

  // The one end of a start that did not run: the wish off on behalf of
  // [wish], unless a newer one has its own turn coming, and a final stop of
  // whatever is or may be up (open listeners, a run shown, the service's
  // recovery a rebuild's stop left armed). The reason (a port taken, a
  // refusal) stays as it was told.
  Future<void> _failed(RunWish? wish, {required bool rebuild}) async {
    _lane.failed(wish?.seq);
    final up = _shown || _listenersUp || _endsServiceStart(_lane.wish);
    if (!up && !rebuild) return;
    commonPrint.log('the start did not run: a final stop');
    await _stop(listeners: _listenersUp, service: _serviceMayStop);
  }

  // Whether a stop of the app's that no one asked for (a start that did
  // not run, a refused apply) may reach the service: not while a start the
  // service began itself is under way, which only a stop asked for ends.
  bool get _serviceMayStop =>
      _serviceStart == null || _endsServiceStart(_lane.wish);

  // A final stop. Off first, so a crash of the core meanwhile is no tunnel
  // lost to bring back; then the listeners, unless a start that did not
  // run closed them already ([listeners]); the service, stopped for good so
  // its recovery brings nothing back (:remote closes the core's
  // connections once the tunnel is down), unless a start of its own is
  // left alone ([service]); and what shows. Each step on its
  // own: one that fails is logged and the next still runs, and the error
  // of a start that did not run is the one told.
  Future<void> _stop({bool listeners = true, bool service = true}) async {
    final runState = _ref.read(runStateProvider.notifier)..stop();
    final marked = _ref.read(runStateProvider);
    final tunnel = _ref.read(tunnelRunProvider.notifier)
      ..lost(false)
      ..down();
    if (listeners) {
      _listenersUp = false;
      // Only the tunnel closes: the core keeps its port (listener.Cleanup),
      // which stays ours.
      await _bestEffort('close the listeners', _core.stopListener);
    }
    final plugin = service ? _service : null;
    final id = _callNumber();
    if (plugin != null && id != null) {
      await _bestEffort('stop the service', () => plugin.stop(id));
    }
    // The service told of a run meanwhile (a restore of its own came up):
    // what it says shows, and is not cleared here.
    if (!identical(_ref.read(runStateProvider), marked)) return;
    runState.report(null);
    tunnel.baseline(null);
    _ref.read(trafficsProvider.notifier).clear();
    _ref.read(totalTrafficProvider.notifier).value = const Traffic();
    addCheckIp();
    // Last, so a reconnecting core does not stall the stop UI; a start
    // waits for it. A core gone has no counters to reset.
    if (_core.isCompleted) {
      await _bestEffort('reset the traffic', _core.resetTraffic);
    }
  }

  Future<void> _bestEffort(String step, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      commonPrint.log(
        'stop: could not $step: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  // The number a start or stop is sent with: the request it runs for
  // ([forRequest]), or one of the app's own.
  int? _callNumber() => requestInScope ?? _service?.ownRequest();

  // The listeners on the port of the config the core runs, then the
  // service. False, with nothing left open, when the port is refused or the
  // core does not answer on it: "Port only" does not start on one another
  // program holds.
  Future<bool> _listen(
    bool Function() wanted, {
    bool atomicRebuild = false,
  }) async {
    _markTunnelState();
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
    final starter = _service;
    if (system.isAndroid && vpn) {
      // The service builds the tunnel from the state it was last sent: send
      // the one with the app set accepted with the config now, not when a
      // listener passes it on.
      await starter?.syncState(
        _ref.read(sharedStateProvider).needSyncSharedState,
      );
    }
    if (!wanted()) {
      commonPrint.log('the start is no longer wanted: nothing goes up');
      return false;
    }
    final runState = _ref.read(runStateProvider.notifier);
    final before = runState.request();
    final id = _callNumber();
    // From the mark on, news of an earlier call no longer clears it.
    starter?.awaitStart(id);
    final (:started, taken: _) = await _core.startListener(port: use);
    // Started, nothing is taken any more.
    _ref.read(portTakenProvider.notifier).set(started ? null : use.port);
    if (!started) {
      commonPrint.log(
        'port ${use.port} is taken by another program',
        logLevel: LogLevel.warning,
      );
      starter?.awaitStart(null);
      // Refused, or the core did not answer on its port: its listeners
      // stay down.
      await _core.stopListener();
      _listenersUp = false;
      runState.revert(before);
      return false;
    }
    _listenersUp = true;
    // The first start asks for the VPN in Android's own dialog. Its wish is
    // asked once more right before, after the wait for the screen.
    var going = true;
    Future<void> start() async {
      going = wanted();
      if (going && starter != null && id != null) {
        await starter.start(id, rebuild: atomicRebuild);
      }
    }

    await (starter != null && id != null ? overFlint(start) : start());
    if (!going) {
      commonPrint.log('the start is no longer wanted: the listeners close');
      starter?.awaitStart(null);
      runState.revert(before);
      return false;
    }
    runState.publish();
    return true;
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
  // the lane's turns own. Every path that learns the real state — the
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

  /// Restarts the core, in turn after the launch, so a dashboard restart
  /// and a resume cannot both connect it (CoreLib.preload completes its
  /// completer only once). What runs comes back when [start] says so, true
  /// being a start asked for; with no word, when it went down with the
  /// core's process ([TunnelRun.lostToCrash]); and when it shows as
  /// running. A stop that is the last wish keeps it off.
  Future<void> restartCore([bool? start]) {
    if (start == true) _lane.want(true);
    return _startup.after(() => _lane.run(() => _restartCore(start)));
  }

  Future<void> _restartCore(bool? start) async {
    if (!await _reconnect()) return;
    final recovers =
        restartStartsTunnel(
          asked: start,
          lostToCrash: _ref.read(tunnelRunProvider).lostToCrash,
        ) ||
        _ref.read(isStartProvider);
    await _reconcile(_Turn(applying: true, recovers: recovers));
  }

  // A new core: the old one goes once no apply or update is with it, and
  // takes its listeners with it. False when the new one did not connect or
  // set up; Home says why.
  Future<bool> _reconnect() async {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    // Not while an apply or an update is with the core: the old process
    // could take it after the new one took the restart's. In turn with the
    // profile lane; asked from within its turn, it runs there.
    await _ref.read(profileQueueProvider).run(() => _core.shutdown(true));
    _listenersUp = false;
    _proxies.clearDelay();
    await connectCore();
    if (_ref.read(coreStatusProvider) != CoreStatus.connected) return false;
    return initCore();
  }

  /// What a recycle of the core's process has this controller do.
  CoreRecycle get coreRecycle =>
      (stop: () => want(false), restartCore: restartCore);

  /// Brings back a core that is gone (the app back in front): what runs
  /// comes back with it only when it shows as running.
  Future<void> tryStartCore() async {
    if (!_startup.isOpen) return;
    await _lane.run(() async {
      if (!_core.isCompleted) await _restartCore(false);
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

// What a turn of the lane may do beyond carrying out the last wish.
class _Turn {
  /// The number its start or stop echoes instead of the wish's: a
  /// recovery's.
  final int? request;

  /// Brings back a run that went down by itself (the service's recovery, a
  /// restart of the core); with no wish yet, it stands for one on.
  final bool recovers;

  /// The profile is applied first, whatever the port, and also when
  /// nothing starts: the launch's turn, a restarted core's.
  final bool applying;

  const _Turn({this.request, this.recovers = false, this.applying = false});
}
