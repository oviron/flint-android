import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/common/start_config.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/core/interface.dart' show coreNoReply;
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final configUpdaterProvider = Provider<ConfigUpdater>(ConfigUpdater.new);

/// Hands a change of the app's settings to the core without a full apply
/// (a hot update), and the VPN options to what a start without the app
/// reads.
class ConfigUpdater {
  final Ref _ref;

  ConfigUpdater(this._ref) {
    _ref.onDispose(_update.cancel);
  }

  final _update = Debouncer('updating the config');

  ConfigTransactions? get _transactions =>
      _ref.read(configTransactionsProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  RunController get _run => _ref.read(runControllerProvider);

  void updateConfigDebounce() => _update(updateConfigNow);

  /// The hot update of what the settings changed, at once; in turn with a
  /// profile's apply, which writes the same file. What fails is told.
  Future<void> updateConfigNow() =>
      _ui.safeRun(() => _profileQueue.run(_updateConfig));

  // The core's change and the config written for it are one transaction of
  // the coordinator, built on the accepted config it holds.
  Future<void> _updateConfig() async {
    final transactions = _transactions;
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
    final options = _ref.read(sharedStateProvider).vpnOptions;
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
      Future<ConfigOutcome> call([Set<int>? portsIfRan]) => transactions.update(
        base: base.generation,
        params: sent,
        yaml: next.yaml,
        snapshot: next.snapshot,
        portsIfRan: portsIfRan,
      );
      // Taken, "Port only" keeps the port it has: the update that follows
      // from it applies whatever else changed meanwhile.
      final use = updatePortUse(
        port: port,
        changed: changed,
        running: running,
        vpn: vpn,
        lan: sent.allowLan,
        bindAddress: bindAddressOf(current),
      );
      if (use == null) {
        final outcome = await call();
        sentTo = (outcome: outcome, lost: false);
        return outcome;
      }
      final (:result, taken: _, :lost) = await throughPortGate(
        use,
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
      // nothing to go back to, "Port only" does not run.
      commonPrint.log(
        'port $port: the core does not answer on it',
        logLevel: LogLevel.warning,
      );
      final lan = _ref.read(appliedCoreProvider).lan;
      if (listened == null ||
          lan == null ||
          (listened == port && lan == sent.allowLan)) {
        _ref.read(portTakenProvider.notifier).set(port);
        unawaited(_run.want(false));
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
    return accessControlFor(
      profile,
      isGlobalMode: isGlobalMode,
      core: _ref.read(coreControllerProvider),
    );
  }

  Future<bool> _profileSetsFindProcessMode() async {
    final profileId = _ref.read(currentProfileIdProvider);
    if (profileId == null) return false;
    final file = File(await appPath.getProfilePath('$profileId'));
    return await file.exists() &&
        profileSetsKey(await file.readAsString(), 'find-process-mode');
  }

  /// Hands the app's VPN options and test URL to what a start without the
  /// app runs: a new version of the accepted snapshot for the config in
  /// place, its app set and port kept (they go with the config). Nothing
  /// when none was accepted, or nothing changed. Made on the accepted config
  /// the coordinator holds when it is written, never one replaced meanwhile.
  Future<void> publishAcceptedSettings() => _profileQueue.run(() async {
    final transactions = _transactions;
    final options = _ref.read(sharedStateProvider).vpnOptions;
    if (transactions == null || options == null) return;
    await onCurrentAccepted(transactions, (base) async {
      final current = base.snapshot;
      if (current == null) return null;
      final next = current.withSettings(
        options: options,
        testUrl: _ref.read(appSettingProvider.select((state) => state.testUrl)),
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
}

/// How a hot update to [port] goes through the port gate; null when it is
/// sent as it is. With the listeners up ([running]) any update may open the
/// port again (a new number, the LAN's bind address, a port it could not
/// take before): through the gate, tried unless ours. With them down only a
/// new port is tried ([changed]), so a taken one is refused at once; the
/// start opens it and tries it again then. "Port only" (no [vpn]) keeps
/// the port it has when the new one is taken, and while it runs the core
/// must answer on the port after the update; with the VPN it goes on.
PortUse? updatePortUse({
  required int port,
  required bool changed,
  required bool running,
  required bool vpn,
  required bool lan,
  required String bindAddress,
}) {
  if (!running && !changed) return null;
  return PortUse(
    port,
    lan: lan,
    bindAddress: bindAddress,
    refuse: changed && !vpn,
    moves: running,
    verify: running && !vpn,
  );
}
