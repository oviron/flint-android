import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/controllers/proxies_controller.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/core/interface.dart' show CoreNoAnswer, coreNoReply;
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/providers/applied_port_auth.dart';
import 'package:flint/providers/cold_config.dart' show ApplyVerdict;
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/read_settled.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileApplierProvider = Provider<ProfileApplier>(ProfileApplier.new);

/// Applies the chosen profile: builds its config, has the coordinator hand
/// it to the core, and settles what a refusal leaves (the profile that ran
/// before, the tunnel as it was).
class ProfileApplier {
  final Ref _ref;

  ProfileApplier(this._ref) {
    _ref.onDispose(_apply.cancel);
  }

  final _apply = Debouncer('applying the profile');

  CoreController get _core => _ref.read(coreControllerProvider);

  ConfigTransactions? get _transactions =>
      _ref.read(configTransactionsProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  Loading? _loading(LoadingTag? tag) =>
      tag == null ? null : _ref.read(loadingProvider(tag).notifier);

  RunController get _run => _ref.read(runControllerProvider);

  ConfigBuilder get _builder => _ref.read(configBuilderProvider);

  ProxiesController get _proxies => _ref.read(proxiesControllerProvider);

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

  Future<bool> needSetup() async {
    final profileId = _ref.read(currentProfileIdProvider);
    if (profileId == null) {
      return false;
    }
    final setupState = await _ref.readSettled(
      setupStateProvider(profileId).future,
    );
    return setupState.needSetup(_ref.read(appliedCoreProvider).setupState) ==
        true;
  }

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    _apply(() => applyProfile(silence: silence, force: force));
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
    final (:outcome, :fellBack) = await _profileQueue.run(
      () => applyUntilSettled(
        fallbackProfileId: fallbackProfileId,
        step: (fallback) async =>
            await _ui.loadingRun<ApplyOutcome>(
              () => applyInTurn(
                _profileQueue,
                setup: (onProfile) async {
                  // A group poll that began on the old config must not answer
                  // for this one, neither on screen nor in the check below.
                  _proxies.newConfig();
                  try {
                    await setupConfig(onApplied, onProfile);
                  } finally {
                    onApplied = null;
                    _proxies.newConfig();
                  }
                },
                check: () async {
                  final groups = await _proxies.updateGroups();
                  // Only an answer can show the profile has no servers.
                  if (groups == null) throw const CoreNoAnswer('getProxies');
                  await _proxies.updateProviders();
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
              loading: _loading(!silence ? LoadingTag.proxies : null),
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
          _ui.showNotifier(appLocalizations.homeNoServersNotice);
        }
        if (fellBack) return ApplyVerdict.refused;
        if (refusal != null) {
          final kept =
              _ref.read(profilesProvider).getProfile(refusal.kept)?.realLabel ??
              '';
          _ref
              .read(profileRefusalProvider.notifier)
              .report(ProfileRefusal(reason: refusal.reason, kept: kept));
          _ui.showNotifier(
            appLocalizations.homeProfileRefused(refusal.reason, kept),
          );
        }
        return ApplyVerdict.accepted;
      case ApplyStale() || ApplyRetry() || ApplyFallBack():
        return ApplyVerdict.refused;
      case ApplyUnanswered():
        // The profile stays selected and the tunnel as it is; applying it
        // again is the person's call.
        _ui.showNotifier(appLocalizations.homeErrNoReplyTitle);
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
          _ui.showNotifier(reason);
        }
        return ApplyVerdict.refused;
      case ApplyStop(:final reason):
        if (!stopOnFailure) return ApplyVerdict.refused;
        if (reason.isNotEmpty) _ui.showNotifier(reason);
        if (_ref.read(isStartProvider)) {
          // Only while no apply was taken since this refusal: a restart's
          // working apply may come first, and the tunnel runs on it.
          final refusedAt = _ref.read(appliedCoreProvider).accepts;
          final stop = _run.stopInTurn(
            stillDue: () => _ref.read(appliedCoreProvider).accepts == refusedAt,
          );
          // Inside a turn of the profile lane (an edit's apply) and not of
          // the status lane, the stop waits for that turn to end rather
          // than hold it: what the status lane runs meanwhile (a restart, a
          // start) may be waiting for the profile lane.
          if (_profileQueue.inTurn && !_ref.read(statusQueueProvider).inTurn) {
            unawaited(
              stop.catchError((Object e) {
                commonPrint.log(
                  'stop after a refused apply: ${errorText(e)}',
                  logLevel: LogLevel.warning,
                );
              }),
            );
          } else {
            await stop;
          }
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

  Future<void> setupConfig([
    Future<void> Function()? onConfigApplied,
    void Function(int? profileId)? onProfile,
  ]) => _profileQueue.run(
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
    final nextProfile = await profile?.checkAndUpdateAndCopy(
      lane: _profileQueue,
      validate: _core.validateConfig,
    );
    if (nextProfile != null) {
      profile = nextProfile;
      _ref.read(profilesProvider.notifier).put(nextProfile);
    }
    final patchConfig = _ref.read(patchClashConfigProvider);
    final setupState = await _ref.readSettled(
      setupStateProvider(profile?.id).future,
    );
    AccessControlProps? accessControl;
    if (system.isAndroid) {
      // The app set is read for this profile as it is now, before anything
      // goes to the core, and goes with its config in the snapshot. One that
      // cannot be read refuses the apply: the core and the tunnel keep what
      // they run, rather than take another profile's set or every app.
      accessControl = await accessControlFor(
        profile,
        core: _core,
        isGlobalMode: patchConfig.mode == Mode.global,
      );
    }
    final config = await _builder.getProfile(
      setupState: setupState,
      patchConfig: patchConfig,
    );
    final port = (config['mixed-port'] as num?)?.toInt() ?? 0;
    // Before materializing: a subscription's cached copy is its failover.
    var applied = false;
    final releaseCache = profile == null
        ? () {}
        : await _builder.reserveProviderFiles(profile.id, config);
    try {
      await _builder.finishConfig(config, profile);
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
      // Taken, it is said in "Port only"; the core's own try at it fails.
      final transactions = _transactions;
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
        _core.closeAllConnections();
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
        await _builder.claimProviderFiles(profile.id, config);
      }
    } finally {
      releaseCache();
    }
    // A profile switched meanwhile queues an apply of its own, which checks it.
    if (applied &&
        accessControl != null &&
        profile?.id == _ref.read(currentProfileIdProvider)) {
      _run.checkTunnelApps(accessControl);
    }
    await onConfigApplied?.call();
    _run.addCheckIp();
  }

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
    final options = _ref.read(sharedStateProvider).vpnOptions;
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
}

/// Whether an apply that built [attempted] says "The profile has no servers":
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
