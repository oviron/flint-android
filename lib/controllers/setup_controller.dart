part of '../controller.dart';

extension SetupControllerExt on AppController {
  void fullSetup() {
    if (!_ref.read(initProvider)) {
      return;
    }
    _resetForSetup();
    applyProfile(force: true);
  }

  void _resetForSetup() {
    _ref.read(delayDataSourceProvider.notifier).value = {};
    _ref.read(logsProvider.notifier).value = FixedList(500);
    _ref.read(requestsProvider.notifier).value = FixedList(500);
  }

  /// [request]: the number the service handed over with the request this
  /// carries out; none for the app's own.
  Future<void> updateStatus(bool isStart, {bool isInit = false, int? request}) {
    final lane = _ref.read(statusQueueProvider)..ask(isStart);
    return lane.run(
      () => _updateStatus(isStart, isInit: isInit, request: request),
    );
  }

  // For requests made against a state that may change before they run, such as
  // a tile action queued behind the stop before it, or one sent while attach runs.
  // [restoring]: the service brings back a tunnel that died.
  Future<void> ensureStatus(
    bool isStart, {
    int? request,
    bool restoring = false,
  }) {
    final lane = _ref.read(statusQueueProvider);
    if (!lane.ask(isStart, restoring: restoring)) return Future.value();
    if (!_startup.isOpen) {
      commonPrint.log('ensureStatus($isStart) waits for attach');
    }
    return _startup.after(
      () => lane.run(() {
        final current = _ref.read(isStartProvider);
        if (isStart ? current && coreController.isCompleted : !current) {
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
    bool isInit = false,
    int? request,
  }) => forRequest(
    request,
    () => _runStatus(isStart, isInit: isInit, request: request),
  );

  Future<void> _runStatus(
    bool isStart, {
    bool isInit = false,
    int? request,
  }) async {
    // A stop asked for is final; a start clears it once the tunnel is up.
    if (!isStart) _ref.read(tunnelRunProvider.notifier).lost(false);
    if (isStart) {
      await coreController.pendingTrafficReset;
      if (!isInit) {
        // «Только порт» is its port: one another program holds is no start.
        // Asked again at every start. The first start of a launch asks
        // nothing here: its profile is applied whatever the port, and the
        // listeners' start decides on the config it applied.
        if (!await _portIsFree()) return;
        final res = await tryStartCore(true);
        if (res) {
          return;
        }
        if (!_ref.read(initProvider)) {
          return;
        }
        // No config the core took this session: none goes up before one
        // is applied, as at the first start.
        if (_ref.read(appliedCoreProvider).config == null) {
          await applyProfile(
            force: true,
            onConfigApplied: () {
              _markTunnelState();
              return _startListening(request);
            },
          );
          return;
        }
        _markTunnelState();
        if (!await _startListening(request)) return;
        applyProfileDebounce(force: true, silence: true);
      } else {
        _launchStatusPending = false;
        await applyProfile(
          force: true,
          onConfigApplied: () {
            _markTunnelState();
            return _startListening(request);
          },
        );
      }
    } else {
      _ref.read(tunnelRunProvider.notifier).down();
      await handleStop(request: request);
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = const Traffic();
      _ref.read(runStateProvider.notifier).report(null);
      addCheckIp();
      // Last, so a reconnecting core does not stall the stop UI; a start waits for it.
      await coreController.resetTraffic();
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

  Future<bool> needSetup() async {
    final profileId = _ref.read(currentProfileIdProvider);
    if (profileId == null) {
      return false;
    }
    final setupState = await _ref.read(setupStateProvider(profileId).future);
    return setupState.needSetup(_ref.read(appliedCoreProvider).setupState) ==
        true;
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

  // The listeners open the port the core's config has: «Только порт» does
  // not start on one another program holds.
  Future<bool> _startListening(int? request) async {
    final config = _ref.read(patchClashConfigProvider);
    final vpn = _ref.read(vpnSettingProvider).enable;
    final use = PortUse(
      _ref.read(appliedCoreProvider).port ?? config.mixedPort,
      lan: config.allowLan,
      bindAddress: await _bindAddress(),
      refuse: !vpn,
      // «Только порт» is its port: running is the core answering on it.
      verify: !vpn,
    );
    if (system.isAndroid && vpn) {
      // The service builds the tunnel from the state it was last sent: send
      // the one with the app set accepted with the config now, not when a
      // listener passes it on.
      await service?.syncState(this.sharedState.needSyncSharedState);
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

  /// Starts what runs: the core's listeners, which open the [port], then the
  /// service. False, with nothing started, when the gate refused the port.
  /// [request]: the number the service handed over for this start.
  Future<bool> _handleStart(PortUse port, int? request) async {
    final runState = _ref.read(runStateProvider.notifier);
    final before = runState.request();
    final starter = service;
    final id = _callNumber(request);
    // From the mark on, news of an earlier call no longer clears it.
    starter?.awaitStart(id);
    final (:started, taken: _) = await coreController.startListener(port: port);
    if (!started) {
      runState.revert(before);
      starter?.awaitStart(null);
      // Refused, or the core did not answer on its port: its listeners
      // stay down.
      await coreController.stopListener();
      return false;
    }
    // The first start asks for the VPN in Android's own dialog.
    if (starter != null && id != null) {
      await overFlint(() => starter.start(id));
    }
    runState.publish();
    return true;
  }

  /// [request]: the number the service handed over for this stop.
  /// [rebuild]: a start of the app's follows, so the service keeps its
  /// recovery armed until that start settles.
  Future<void> handleStop({int? request, bool rebuild = false}) async {
    _ref.read(runStateProvider.notifier).stop();
    final id = _callNumber(request);
    // Only the tunnel closes: the core keeps its port (listener.Cleanup),
    // which stays ours.
    await coreController.stopListener();
    // :remote closes the core's connections once the tunnel is down
    // (stopWithCore), whoever asked for the stop.
    if (id != null) await service?.stop(id, rebuild: rebuild);
  }

  /// The number a start or stop is sent with: the request the service handed
  /// over, the one it runs for ([forRequest]), or one of the app's own.
  int? _callNumber(int? request) =>
      request ?? requestInScope ?? service?.ownRequest();

  /// What is accepted with [profile]'s config once the core takes it: its
  /// revision and name, the picks the core is given ([params]) and the VPN
  /// options with the app set read for it ([accessControl]), whichever
  /// profile is chosen by then.
  AcceptedSnapshot _acceptedFor(
    Profile? profile, {
    required SetupParams params,
    required AccessControlProps? accessControl,
    required int port,
  }) {
    final options = this.sharedState.vpnOptions;
    return AcceptedSnapshot(
      profileId: profile?.id,
      revision: profile?.revision,
      profileName: profile?.label ?? '',
      selectedMap: params.selectedMap,
      testUrl: params.testUrl,
      // The port of the config itself: one source for it.
      vpnOptions: options?.copyWith(
        accessControlProps: accessControl ?? options.accessControlProps,
        port: port > 0 ? port : options.port,
      ),
    );
  }

  /// Hands the app's VPN options and test URL to what a start without the
  /// app runs: a new version of the accepted snapshot for the config in
  /// place, its app set and port kept (they go with the config). Nothing
  /// when none was accepted, or nothing changed. Made on the accepted config
  /// the coordinator holds when it is written, never one replaced meanwhile.
  Future<void> publishAcceptedSettings() =>
      globalState.profileQueue.run(() async {
        final transactions = app;
        final options = this.sharedState.vpnOptions;
        if (transactions == null || options == null) return;
        await onCurrentAccepted(transactions, (base) async {
          final current = base.snapshot;
          if (current == null) return null;
          final next = current.withSettings(
            options: options,
            testUrl: _ref.read(
              appSettingProvider.select((state) => state.testUrl),
            ),
            // Picks changed by hand since the apply go with the config they
            // run on.
            picks: (
              profileId: _ref.read(currentProfileIdProvider),
              revision: _ref.read(currentProfileProvider)?.revision,
              selectedMap: _ref.read(selectedMapProvider),
            ),
          );
          if (next == current) return null;
          return transactions.writeAccepted(next, base: base.generation);
        });
      });

  /// Whether «Только порт» may listen on its port now: true with the VPN,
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

  Future<void> updateConfigDebounce() async {
    debouncer.call(FunctionTag.updateConfig, () async {
      // In turn with a profile's apply, which writes the same file.
      await globalState.safeRun(
        () => globalState.profileQueue.run(_updateConfig),
      );
    });
  }

  // The core's change and the config written for it are one transaction of
  // the coordinator, built on the accepted config it holds.
  Future<void> _updateConfig() async {
    final transactions = app;
    if (transactions == null) return;
    final updateParams = _ref.read(updateParamsProvider);
    final sent = sentUpdate(
      updateParams,
      profileSetsFindProcessMode: await _profileSetsFindProcessMode(),
    );
    final port = sent.mixedPort;
    final applied = _ref.read(appliedCoreProvider.notifier);
    final listened = _ref.read(appliedCoreProvider).port;
    final changed = port != listened;
    final running = _ref.read(isStartProvider);
    final vpn = _ref.read(vpnSettingProvider).enable;
    final options = this.sharedState.vpnOptions;
    ({ConfigOutcome? outcome, bool lost})? sentTo;
    Map<String, dynamic>? runs;
    AccessControlProps? accessControl;
    await onCurrentAccepted(transactions, (base) async {
      final yaml = base.yaml;
      final current = yaml == null ? null : decodeYamlMap(yaml);
      // A LAN opened on a port that runs without a login (the system
      // proxy's) waits for the full apply that gives it one.
      if (updateOpensUnauthenticated(
        running: current,
        systemProxy: _ref.read(vpnSettingProvider).systemProxy,
        lan: sent.allowLan,
        bindAddress: bindAddressOf(current),
      )) {
        commonPrint.log('LAN update waits for the port to get a login');
        sentTo = null;
        return null;
      }
      accessControl = await _acceptedAccessControl(
        base.snapshot,
        isGlobalMode: sent.mode == Mode.global,
      );
      // What the core runs once it takes the update, and what a start
      // without the app loads with it: the options and the port it took, in
      // the snapshot of the same profile.
      final next = await hotUpdateOn(
        base,
        sent,
        (accepted) => options == null
            ? accepted
            : accepted.withSettings(
                options: options,
                testUrl: _ref.read(
                  appSettingProvider.select((state) => state.testUrl),
                ),
                port: port,
                accessControl: accessControl,
              ),
      );
      runs = next.config;
      Future<ConfigOutcome> call() => transactions.update(
        base: base.generation,
        params: sent,
        yaml: next.yaml,
        snapshot: next.snapshot,
      );
      // With its listeners up, any update may open the port again (a new
      // number, the LAN's bind address, or a port it could not take
      // before): through the gate, tried unless ours. With them down, only a
      // new port is tried, so a taken one is refused at once; the start
      // opens it and tries it again then. Taken, «Только порт» keeps the
      // port it has (the update that follows from it applies whatever else
      // changed meanwhile); with the VPN it goes on.
      if (!running && !changed) {
        final outcome = await call();
        sentTo = (outcome: outcome, lost: false);
        return outcome;
      }
      final (:result, taken: _, :lost) = await throughPortGate(
        PortUse(
          port,
          lan: sent.allowLan,
          bindAddress: bindAddressOf(current),
          refuse: changed && !vpn,
          moves: running,
          // While «Только порт» runs it is its port: the core must answer
          // on it after the update (a new port or the LAN's).
          verify: running && !vpn,
        ),
        call: call,
        ok: (outcome) => outcome is ConfigAccepted,
      );
      sentTo = (outcome: result, lost: lost);
      return result;
    });
    final answer = sentTo;
    if (answer == null) return;
    if (answer.lost) {
      // The core took it and answers on no port. The settings go back to the
      // port and LAN that worked, and the update that follows from it hands
      // them to the core and writes them for a start without the app; with
      // nothing to go back to, «Только порт» does not run.
      commonPrint.log(
        'port $port: the core does not answer on it',
        logLevel: LogLevel.warning,
      );
      final lan = _ref.read(appliedCoreProvider).lan;
      if (listened == null ||
          lan == null ||
          (listened == port && lan == sent.allowLan)) {
        _ref.read(portTakenProvider.notifier).set(port);
        unawaited(updateStatus(false));
      } else {
        _ref
            .read(portTakenProvider.notifier)
            .lose(port, listened: listened, lan: lan);
      }
      return;
    }
    switch (answer.outcome) {
      case null:
        // The gate refused the port: nothing was sent.
        final taken = _ref.read(portTakenProvider.notifier);
        if (listened == null) {
          taken.set(port);
        } else {
          taken.refuse(port, listened: listened);
        }
      case ConfigAccepted():
        // Checked to answer on it, the port works now.
        if (running && !vpn) _ref.read(portTakenProvider.notifier).worked(port);
        applied.tookUpdate(
          port: port,
          lan: sent.allowLan,
          config: runs,
          accessControl: accessControl,
        );
      case ConfigUnresolved():
        // An earlier apply is still in doubt and the core did not answer the
        // fence either: nothing was sent. The next change asks again.
        applied.forget();
        throw coreNoReply;
      case ConfigStale():
        commonPrint.log('update not made: the accepted config kept changing');
      case ConfigUnknown():
        applied.forget();
        throw coreNoReply;
      case ConfigNotSent():
        throw coreNoReply;
      case ConfigRefused(:final reason):
        throw reason;
    }
  }

  /// The app set that goes with the accepted config of [snapshot] after an
  /// update in [isGlobalMode]: read for its profile while the profile is still
  /// at the accepted revision, else the set accepted with it. A set that
  /// cannot be read refuses the update.
  Future<AccessControlProps?> _acceptedAccessControl(
    AcceptedSnapshot? snapshot, {
    required bool isGlobalMode,
  }) async {
    if (!system.isAndroid || snapshot == null) return null;
    final profile = _ref.read(profilesProvider).getProfile(snapshot.profileId);
    if (!isGlobalMode && profile?.revision != snapshot.revision) {
      return snapshot.vpnOptions?.accessControlProps;
    }
    return accessControlFor(profile, isGlobalMode: isGlobalMode);
  }

  Future<bool> _profileSetsFindProcessMode() async {
    final profileId = _ref.read(currentProfileIdProvider);
    if (profileId == null) return false;
    final file = File(await appPath.getProfilePath('$profileId'));
    return await file.exists() &&
        profileSetsKey(await file.readAsString(), 'find-process-mode');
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

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    debouncer.call(FunctionTag.applyProfile, (silence, force) {
      applyProfile(silence: silence, force: force);
    }, args: [silence, force]);
  }

  void changeMode(Mode mode) {
    _ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
    if (mode == Mode.global) {
      updateCurrentGroupName(GroupName.GLOBAL.name);
    }
    addCheckIp();
  }

  /// Builds and applies the current profile; true when the profile chosen
  /// at the start is what runs. A refused profile whose refreshed scripts
  /// can go back is tried again with them. A switch the app did not ask for
  /// (network rules) names the profile that ran before as
  /// [fallbackProfileId], applied next in the same step with the tunnel up.
  /// Otherwise a refused switch goes back to the last profile that worked.
  /// A refusal keeps the tunnel on the config the core accepted before;
  /// only one before any config was accepted in this run stops it, unless
  /// [stopOnFailure] is off, for a caller that puts the previous state back
  /// and reports it itself (`ColdApplyQueue`, a profile edit).
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    Future<void> Function()? onConfigApplied,
    bool stopOnFailure = true,
    int? fallbackProfileId,
  }) async =>
      await applyProfileVerdict(
        silence: silence,
        force: force,
        onConfigApplied: onConfigApplied,
        stopOnFailure: stopOnFailure,
        fallbackProfileId: fallbackProfileId,
      ) ==
      ApplyVerdict.accepted;

  /// [applyProfile], with what the core made of it: no answer is not a
  /// refusal, so a caller that takes changes back does not guess.
  Future<ApplyVerdict> applyProfileVerdict({
    bool silence = false,
    bool force = false,
    Future<void> Function()? onConfigApplied,
    bool stopOnFailure = true,
    int? fallbackProfileId,
  }) async {
    if (!force && !await needSetup()) {
      return ApplyVerdict.accepted;
    }
    var noServers = false;
    var onApplied = onConfigApplied;
    // A config accepted before this engine (the tile's start, a switch
    // without the app) runs in the core: a refusal must not stop it. The
    // Android side owns the snapshot that names it.
    final accepted = await readAcceptedSnapshot(await appPath.homeDirPath);
    if (accepted != null) {
      _ref.read(profileSwitchGuardProvider).knowAccepted(accepted.profileId);
    }
    // One turn of the lane for every try: a retry with the old scripts and
    // the fallback come before anything else queued meanwhile.
    final (:outcome, :fellBack) = await globalState.profileQueue.run(
      () => applyUntilSettled(
        fallbackProfileId: fallbackProfileId,
        step: (fallback) async =>
            await loadingRun<ApplyOutcome>(
              () => applyInTurn(
                globalState.profileQueue,
                setup: (onProfile) async {
                  // A group poll that began on the old config must not answer
                  // for this one, neither on screen nor in the check below.
                  _groupsEpoch.replace();
                  try {
                    await _setupConfig(onApplied, onProfile);
                  } finally {
                    onApplied = null;
                    _groupsEpoch.replace();
                  }
                },
                check: () async {
                  final groups = await updateGroups();
                  // Only an answer can show the profile has no servers.
                  if (groups == null) throw const CoreNoAnswer('getProxies');
                  await updateProviders();
                  noServers = !groups.hasProxy;
                },
                finish: (attempted, failure) {
                  noServers = tellsNoServers(
                    attempted: attempted,
                    failure: failure,
                    missing: noServers,
                  );
                  _ref.read(profileApplyResultProvider.notifier).put((
                    profileId: attempted,
                    failure: failure,
                    unanswered: failure == coreNoReply,
                    noServers: noServers,
                  ));
                  return settleApplyStep(
                    _ref.read(profileSwitchGuardProvider),
                    _ref.read(scriptRollbacksProvider.notifier),
                    attempted: attempted,
                    // Read when settling: another profile may have been picked
                    // meanwhile, and only the one built is settled.
                    current: _ref.read(currentProfileIdProvider),
                    failure: failure,
                    fallbackProfileId: fallback,
                    profileIds: _ref.read(profilesProvider).map((p) => p.id),
                  );
                },
              ),
              silence: true,
              tag: !silence ? LoadingTag.proxies : null,
            ) ??
            const ApplyStale(),
        select: (profileId) {
          // The fallback is applied right here, not by the change it makes.
          final switching = _ref.read(selfAppliedSwitchProvider.notifier);
          if (switching.value != null) switching.value = profileId;
          _ref.read(currentProfileIdProvider.notifier).value = profileId;
        },
      ),
    );
    switch (outcome) {
      case ApplyDone(:final refusal):
        // Valid and taken by the core, just without a server to go through.
        if (noServers) {
          globalState.showNotifier(appLocalizations.homeNoServersNotice);
        }
        if (fellBack) return ApplyVerdict.refused;
        if (refusal != null) {
          final kept =
              _ref.read(profilesProvider).getProfile(refusal.kept)?.realLabel ??
              '';
          _ref
              .read(profileRefusalProvider.notifier)
              .report(ProfileRefusal(reason: refusal.reason, kept: kept));
          globalState.showNotifier(
            appLocalizations.homeProfileRefused(refusal.reason, kept),
          );
        }
        return ApplyVerdict.accepted;
      case ApplyStale() || ApplyRetry() || ApplyFallBack():
        return ApplyVerdict.refused;
      case ApplyUnanswered():
        // The profile stays selected and the tunnel as it is; applying it
        // again is the person's call.
        globalState.showNotifier(appLocalizations.homeErrNoReplyTitle);
        return ApplyVerdict.unknown;
      case ApplyRollback(:final keep):
        // A caller that puts its change back keeps the profile chosen.
        if (!stopOnFailure) return ApplyVerdict.refused;
        // Selecting it again applies it through fullSetup; the tunnel stays.
        _ref.read(currentProfileIdProvider.notifier).value = keep;
        return ApplyVerdict.refused;
      case ApplyKept(:final reason):
        // The core runs the config it accepted before, and the tunnel stays.
        if (stopOnFailure && reason.isNotEmpty) {
          globalState.showNotifier(reason);
        }
        return ApplyVerdict.refused;
      case ApplyStop(:final reason):
        if (!stopOnFailure) return ApplyVerdict.refused;
        if (reason.isNotEmpty) globalState.showNotifier(reason);
        if (_ref.read(isStartProvider)) {
          await updateStatus(false);
        }
        return ApplyVerdict.refused;
    }
  }

  /// Switches to [profileId] for the network rules: choosing it and
  /// applying it are one step, and should the core refuse it,
  /// [fallbackProfileId] is applied in the same step with the tunnel kept
  /// up. True when [profileId] is what runs.
  Future<bool> switchProfile(int profileId, {int? fallbackProfileId}) async {
    final switching = _ref.read(selfAppliedSwitchProvider.notifier);
    switching.value = profileId;
    try {
      _ref.read(currentProfileIdProvider.notifier).value = profileId;
      if (!_ref.read(initProvider)) return false;
      _resetForSetup();
      return await applyProfile(
        force: true,
        fallbackProfileId: fallbackProfileId,
      );
    } finally {
      switching.value = null;
    }
  }

  /// The config the core runs for a profile; with [rawYaml], for that text
  /// in place of the saved file. [scriptContents] stands in for the saved
  /// content of the scripts it names, by script ID.
  Future<Map<String, dynamic>> getProfile({
    required SetupState setupState,
    required ClashConfig patchConfig,
    String? rawYaml,
    Map<int, String> scriptContents = const {},
  }) async {
    if (setupState.profileId == null) {
      return {};
    }
    final networkVM2 = _ref.read(
      networkSettingProvider.select(
        (state) => VM2(state.appendSystemDns, state.routeMode),
      ),
    );
    final overrideDns = _ref.read(overrideDnsProvider);
    final appendSystemDns = networkVM2.a;
    final routeMode = networkVM2.b;
    final service = ProfileSetupService(
      // One read of the profile for the core's parse and for what it sets
      // itself, so a save meanwhile cannot mix two versions.
      loadRawProfile: (id) async {
        final yaml =
            rawYaml ??
            await File(await appPath.getProfilePath('$id')).readAsString();
        return dropCoreDefaults(
          await coreController.getConfigWithData(yaml),
          yaml,
        );
      },
      evaluateScript: globalState.handleEvaluate,
      loadScriptContent: (script) async =>
          scriptContents[script.id] ?? await script.content,
    );
    return service.buildConfig(
      ProfileSetupRequest(
        setupState: setupState,
        patchConfig: patchConfig,
        routeMode: routeMode,
        overrideDns: overrideDns,
        appendSystemDns: appendSystemDns,
        profilesPath: await appPath.profilesPath,
        defaultUserAgent: ua,
        geoUpdateInterval: _ref.read(
          appSettingProvider.select((state) => state.geoUpdateInterval),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> getProfileWithId(
    int profileId, {
    Map<int, String> scriptContents = const {},
  }) async {
    var res = <String, dynamic>{};
    try {
      final setupState = await _ref.read(setupStateProvider(profileId).future);
      final patchClashConfig = _ref.read(patchClashConfigProvider);
      res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
        scriptContents: scriptContents,
      );
    } catch (e) {
      globalState.showNotifier(errorText(e));
    }
    return res;
  }

  Future<void Function()> reserveProviderFiles(
    int profileId,
    Map<String, dynamic> config,
  ) async {
    try {
      return await reserveProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
        config,
      );
    } catch (e) {
      commonPrint.log('reserveProviderCache: ${errorText(e)}');
      return () {};
    }
  }

  Future<void> _claimProviderFiles(
    int profileId,
    Map<String, dynamic> config,
  ) async {
    try {
      await claimProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
        config,
        _ref.read(profilesProvider).map((profile) => profile.id),
      );
    } catch (e) {
      commonPrint.log('claimProviderCache: ${errorText(e)}');
    }
  }

  Future<void> _setupConfig([
    Future<void> Function()? onConfigApplied,
    void Function(int? profileId)? onProfile,
  ]) => globalState.profileQueue.run(
    () => _ref
        .read(appliedCoreProvider.notifier)
        .whileApplying(() => _setupConfigInner(onConfigApplied, onProfile)),
  );

  Future<void> _setupConfigInner([
    Future<void> Function()? onConfigApplied,
    void Function(int? profileId)? onProfile,
  ]) async {
    commonPrint.log('setup ===>');
    var profile = _ref.read(currentProfileProvider);
    onProfile?.call(profile?.id);
    final nextProfile = await profile?.checkAndUpdateAndCopy();
    if (nextProfile != null) {
      profile = nextProfile;
      _ref.read(profilesProvider.notifier).put(nextProfile);
    }
    final patchConfig = _ref.read(patchClashConfigProvider);
    final setupState = await _ref.read(setupStateProvider(profile?.id).future);
    AccessControlProps? accessControl;
    if (system.isAndroid) {
      // The app set is read for this profile as it is now, before anything
      // goes to the core, and goes with its config in the snapshot. One that
      // cannot be read refuses the apply: the core and the tunnel keep what
      // they run, rather than take another profile's set or every app.
      accessControl = await accessControlFor(
        profile,
        isGlobalMode: patchConfig.mode == Mode.global,
      );
    }
    final config = await getProfile(
      setupState: setupState,
      patchConfig: patchConfig,
    );
    final port = (config['mixed-port'] as num?)?.toInt() ?? 0;
    // Before materializing: a subscription's cached copy is its failover.
    var applied = false;
    final releaseCache = profile == null
        ? () {}
        : await reserveProviderFiles(profile.id, config);
    try {
      await _finishConfig(config, profile);
      // The core downloads a database the config needs and the device lacks
      // while it parses; offline, that is what refuses the config.
      final missingGeo = missingGeoItems(
        geoItemsInUse(config),
        await appPath.homeDirPath,
      );
      final params = SetupParams(
        selectedMap: _ref.read(selectedMapProvider),
        testUrl: _ref.read(appSettingProvider.select((state) => state.testUrl)),
      );
      // What a start without the app reads goes with the config the core
      // takes, as one: a refused profile never leaves its app set and picks
      // in it. It is this profile's, whichever is chosen by now: its name,
      // the picks it is given and the app set read for it before.
      final snapshot = _acceptedFor(
        profile,
        params: params,
        accessControl: accessControl,
        port: port,
      );
      // The candidate, the core's answer, keep-or-put-back and the snapshot
      // accepted with it are one transaction of the coordinator, which a
      // network rule's switch and a start without the app take turns with.
      // The core opens the port with the config, the service on or off.
      // Taken, it is said in «Только порт»; the core's own try at it fails.
      final transactions = app;
      if (transactions == null) throw 'config: no coordinator off Android';
      final result = await applyBuiltConfig(
        transactions,
        yaml: await encodeYamlTask(config),
        snapshot: snapshot,
        setup: params,
        port: PortUse(
          port,
          lan: config['allow-lan'] == true,
          bindAddress: bindAddressOf(config),
        ),
      );
      if (port > 0 && !_ref.read(vpnSettingProvider).enable) {
        _ref.read(portTakenProvider.notifier).set(result.taken ? port : null);
      }
      final outcome = result.outcome;
      applied = outcome is ConfigAccepted;
      // A refused config leaves the core on the one it ran, which config.yaml
      // and its snapshot hold again. No answer says nothing of what it runs:
      // no profile is known until the core takes one, and the next start
      // applies one first. It is not asked again.
      final unanswered =
          outcome is ConfigUnknown || outcome is ConfigUnresolved;
      final message = switch (outcome) {
        ConfigAccepted() => '',
        ConfigRefused(:final reason) => reason.isEmpty ? coreNoReply : reason,
        _ => coreNoReply,
      };
      if (unanswered) {
        _ref.read(appliedCoreProvider.notifier).forget();
      }
      final previousProfileId = result.previousProfileId;
      final appliedProfileId = applied
          ? profile?.id
          : unanswered
          ? null
          : previousProfileId;
      // The core keeps open connections across configs, so the last
      // profile's would go on through its servers.
      if (previousProfileId != null && previousProfileId != appliedProfileId) {
        coreController.closeAllConnections();
      }
      if (applied) {
        _ref
            .read(appliedCoreProvider.notifier)
            .accepted(
              config,
              profileId: profile?.id,
              port: port,
              lan: config['allow-lan'] == true,
              setupState: setupState,
              accessControl: accessControl,
            );
      }
      _ref
          .read(appliedPortAuthProvider.notifier)
          .publish(config, accepted: applied);
      if (message.isNotEmpty) {
        throw refusalText(appLocalizations, message, missingGeo);
      }
      if (profile != null && applied) {
        await _claimProviderFiles(profile.id, config);
      }
    } finally {
      releaseCache();
    }
    // A profile switched meanwhile queues an apply of its own, which checks it.
    if (applied &&
        accessControl != null &&
        profile?.id == _ref.read(currentProfileIdProvider)) {
      checkTunnelApps(accessControl);
    }
    await onConfigApplied?.call();
    addCheckIp();
  }

  /// The last steps of a built [config], once its provider files are
  /// reserved: the port's login and the subscriptions the core cannot fetch
  /// itself, turned into provider files with their remark groups. The live
  /// apply and the network rules' bake both end here, so a start without the
  /// app runs the config the app would. With [cached], as for the bake, a
  /// subscription is read from the copy the last apply fetched, not the net.
  Future<void> _finishConfig(
    Map<String, dynamic> config,
    Profile? profile, {
    bool cached = false,
  }) async {
    await ensureInboundAuth(
      config,
      systemProxy: _ref.read(vpnSettingProvider).systemProxy,
    );
    await _materializeSubscriptions(config, profile, preview: cached);
  }

  // Non-clash subscriptions (xray-JSON / base64 / SIP008 / sing-box / share
  // lists) can't be served to the core as a live provider, so the app fetches
  // and normalizes them here through the pipeline (dual-fetch), writes a
  // `proxies:` file, and flips the provider to `type: file`. Clash providers are
  // left for the core to fetch natively. The `xray` marker, set at add/edit
  // time, selects the subscriptions to materialize; markers never reach the core.
  //
  // With [preview] the config is only being looked at, so nothing outside it
  // learns of what was fetched.
  Future<void> _materializeSubscriptions(
    Map<String, dynamic> config,
    Profile? profile, {
    bool preview = false,
  }) async {
    if (profile == null) return;
    final providers = config['proxy-providers'];
    if (providers is! Map || providers.isEmpty) return;

    final String rawYaml;
    try {
      rawYaml = await File(
        await appPath.getProfilePath(profile.id.toString()),
      ).readAsString();
    } catch (_) {
      return;
    }
    final onDisk = ProfileRulesDocument(rawYaml).proxyProviders;
    final keys = onDisk.keys
        .where(
          (k) => onDisk[k]!.raw['xray'] != null && providers.containsKey(k),
        )
        .toList();
    if (keys.isEmpty) return;

    // Single-writer group injection: mutating the shared config['proxy-groups']
    // concurrently would race, so collect per-provider remarks and inject after.
    final injects = await Future.wait(
      keys.map(
        (k) => _materializeOneProvider(
          providers[k],
          onDisk[k]!,
          k,
          profile.id,
          preview: preview,
        ),
      ),
    );
    for (final inj in injects) {
      if (inj != null) injectRemarkGroups(config, inj.key, inj.remarks);
    }
  }

  Future<({String key, List<RemarkGroup> remarks})?> _materializeOneProvider(
    dynamic entry,
    ProviderSpec onDisk,
    String key,
    int profileId, {
    required bool preview,
  }) async {
    if (entry is! Map) return null;
    // Fetch what the built config, scripts applied, asks for: its cache path
    // is keyed by that request, and another profile may share it.
    final spec = ProviderSpec({
      ...onDisk.raw,
      ...entry.cast<String, dynamic>(),
    });
    final path = (entry['path'] ?? spec.path)?.toString();
    if (path == null) return null;

    final grouped = splitsByRemark(spec);

    final base = <String, String>{};
    final rawHeader = spec.raw['header'];
    if (rawHeader is Map) {
      rawHeader.forEach((k, v) {
        base['$k'] = v is List && v.isNotEmpty ? '${v.first}' : '$v';
      });
    }

    var proxies = const <Map<String, dynamic>>[];
    var remarks = const <RemarkGroup>[];
    final url = spec.url;
    // A preview only looks at the config: it reads the cache, never the net.
    if (!preview && url != null && url.isNotEmpty) {
      try {
        final ingested = await ingest(url, headers: base.isEmpty ? null : base);
        notifyRefusedLinks(ingested.normalized.refused);
        final userinfo = ingested.meta.userinfo;
        if (userinfo != null) {
          _ref
              .read(providerQuotaProvider.notifier)
              .set(profileId, key, SubscriptionInfo.formHString(userinfo));
        }
        if (grouped && ingested.normalized.groups != null) {
          // <key>-rNN-MM names let the provider be sliced per remark by filter.
          final slugged = slugXrayGroups(ingested.body, key);
          proxies = slugged.proxies;
          remarks = slugged.remarks;
        } else {
          proxies = _uniqueProxyNames(ingested.normalized.proxies);
        }
      } catch (e) {
        commonPrint.log('provider $key materialize failed: ${errorText(e)}');
      }
    }

    final file = File(path);
    final metaFile = File('$path.remarks.json');
    if (proxies.isNotEmpty) {
      for (final warning in collectWeakCipherWarnings(proxies)) {
        commonPrint.log(warning, logLevel: LogLevel.warning);
      }
      await file.safeWriteAsStringAtomic(
        await encodeYamlTask({'proxies': proxies}),
      );
      if (grouped) {
        // Config is rebuilt each apply; persist the group descriptors so a later
        // apply whose fetch fails restores them from cache instead of reverting
        // Go to a flat list (mirrors the node sidecar's cache failover).
        await metaFile.safeWriteAsStringAtomic(
          jsonEncode([
            for (final r in remarks)
              {'label': r.label, 'slug': r.slug, 'count': r.count},
          ]),
        );
      }
    } else if (!await file.exists()) {
      // First fetch failed with no cache: write a valid empty provider (never a
      // dangling path) and surface the failure rather than a silent empty group.
      await file.safeWriteAsStringAtomic('proxies: []\n');
      if (!preview) {
        globalState.showNotifier('$key: ${appLocalizations.networkException}');
      }
    } // else: upstream unreachable but a cache exists -> serve it (failover).

    // Failed/empty grouped fetch but a cached sidecar exists: recover the remark
    // descriptors from the meta cache so the grouping survives.
    if (grouped && remarks.isEmpty) {
      remarks = await _readCachedRemarks(metaFile);
    }

    entry['type'] = 'file';
    entry
      ..remove('url')
      ..remove('proxy')
      ..remove('header')
      ..remove('xray')
      ..remove('format');

    return remarks.isEmpty ? null : (key: key, remarks: remarks);
  }

  // A provider file needs unique proxy names; a subscription's own names are
  // usually unique, so collisions only get a numeric suffix.
  List<Map<String, dynamic>> _uniqueProxyNames(
    List<Map<String, dynamic>> proxies,
  ) {
    final used = <String>{};
    final out = <Map<String, dynamic>>[];
    for (var i = 0; i < proxies.length; i++) {
      var name = (proxies[i]['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) name = 'node-${i + 1}';
      var unique = name;
      var n = 2;
      while (used.contains(unique)) {
        unique = '$name-${n++}';
      }
      used.add(unique);
      out.add({...proxies[i], 'name': unique});
    }
    return out;
  }

  Future<List<RemarkGroup>> _readCachedRemarks(File metaFile) async {
    try {
      final decoded = jsonDecode(await metaFile.readAsString());
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (e is Map)
            (
              label: '${e['label']}',
              slug: '${e['slug']}',
              count: (e['count'] as num?)?.toInt() ?? 0,
            ),
      ];
    } catch (_) {
      return const [];
    }
  }
}

/// Whether an apply that built [attempted] says «В профиле нет серверов»:
/// the core took a profile whose groups lead to no server ([missing]). No
/// profile has no servers to miss.
bool tellsNoServers({
  required int? attempted,
  required String? failure,
  required bool missing,
}) => attempted != null && failure == null && missing;

/// One apply in its turn: the config, the check of the groups it produced
/// and the verdict on it run as one step of [queue]. An overlapping apply
/// can neither see this one's groups nor record its result first. [setup]
/// reports the profile it applies through its callback, also when it then
/// fails.
Future<ApplyOutcome> applyInTurn(
  SerialQueue queue, {
  required Future<void> Function(void Function(int? profileId) onProfile) setup,
  required Future<void> Function() check,
  required FutureOr<ApplyOutcome> Function(int? attempted, String? failure)
  finish,
}) => queue.run(() async {
  int? attempted;
  String? failure;
  try {
    await setup((id) => attempted = id);
    await check();
  } catch (e) {
    failure = errorText(e);
  }
  return finish(attempted, failure);
});
