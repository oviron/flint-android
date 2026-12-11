// Wires Dart rule state to the resident Kotlin service: mirror on change,
// master-switch toggle, and pushed status fed back into providers.

import 'dart:async';

import 'package:flint/controllers/run_controller.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/network_rules_cache_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/run_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkRulesBridge extends ConsumerStatefulWidget {
  final Widget child;

  const NetworkRulesBridge({super.key, required this.child});

  @override
  ConsumerState<NetworkRulesBridge> createState() => _NetworkRulesBridgeState();
}

class _NetworkRulesBridgeState extends ConsumerState<NetworkRulesBridge> {
  static const _plugin = NetworkRulesPlugin();
  bool? _lastEnabled;

  final _writeQueue = MirrorWriteQueue();
  ({List<NetworkRule> rules, Map<int, NetworkRulesBundle> bundles})? _lastBake;

  // A network rule's profile switches; other mirror writes wait for them.
  late final _switches = RuleSwitches(
    writeMirror: () => _writeQueue.schedule(_write, rebake: false),
    settle: _plugin.switchSettled,
  );

  // What the engine decided last, for the start a switch carries.
  late final _decisions = ref.read(engineDecisionsProvider);

  @override
  void initState() {
    super.initState();
    _plugin.setHandlers(onStatus: _onStatus, onSwitchProfile: _onSwitchProfile);
    ref.listenManual(networkRulesStreamProvider, (_, _) => _onRulesChanged());
    ref.listenManual(
      networkRulesSettingsProvider,
      (_, _) => _onSettingsChanged(),
    );
    // Keep activeProfileId fresh so the resident can tell a manual switch from
    // its own. Publish-only (no cache rebuild, no reevaluate): a manual switch
    // must not make the engine immediately re-apply.
    ref.listenManual(currentProfileIdProvider, (_, _) => _publishMirror());
    // A headless switch reads the baked config, so it must follow settings and
    // subscription updates, not only rule edits.
    ref.listenManual(networkRulesBakeInputsProvider, (previous, next) {
      final before = previous?.value;
      if (before != null && next.hasValue && next.value != before) {
        unawaited(_rebakeMirror());
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_bootstrap());
    });
  }

  @override
  void dispose() {
    _plugin.clearHandlers();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final settings = ref.read(networkRulesSettingsProvider);
    _lastEnabled = settings.enabled;
    // What the rules decide, before the mirror's rebuild: the launch's
    // auto-start waits for it.
    if (settings.enabled) await readRulesStatus(_plugin, _onStatus);
    await _rebakeMirror();
    if (settings.enabled) {
      await _plugin.setEnabled(true);
      final status = await _plugin.getStatus();
      if (status != null) _onStatus(status);
    }
  }

  Future<void> _rebakeMirror() async {
    await _switches.idle();
    await _writeQueue.schedule(_write, rebake: true);
  }

  Future<void> _publishMirror() async {
    await _switches.idle();
    await _writeQueue.schedule(_write, rebake: false);
  }

  Future<void> _write({required bool rebake}) async {
    if (rebake || _lastBake == null) await _bake();
    final bake = _lastBake!;
    final settings = ref.read(networkRulesSettingsProvider);
    final json = encodeNetworkRulesMirror(
      enabled: settings.enabled,
      defaultAction: settings.defaultAction,
      rules: bake.rules,
      bundles: bake.bundles,
      activeProfileId: ref.read(currentProfileIdProvider),
    );
    final plugin = app;
    await publishNetworkRulesMirror(
      homeDir: await appPath.homeDirPath,
      cacheDir: await appPath.networkRulesCacheDirPath,
      content: json,
      bundles: {for (final bundle in bake.bundles.values) ?bundle.dir},
      sync: (paths) async => plugin?.syncFiles(paths),
      // A transaction of its own on the Android side, so no network rule's
      // switch reads a bundle while it goes; nothing is held across calls.
      prune: (keep) async => plugin?.pruneNetworkRulesBundles(keep),
    );
  }

  // Bake the profiles' bundles BEFORE the mirror that names them, so the
  // resident never reads a rule whose bundle is absent.
  Future<void> _bake() async {
    _lastBake = await ref
        .read(networkRulesCacheControllerProvider)
        .rebuildNetworkRulesCache();
  }

  // Engine asked (Flutter alive) for a profile switch: route it through the
  // app's own machinery so currentProfile + config + UI stay coherent, rather
  // than the resident swapping config.yaml behind Dart's back.
  void _onSwitchProfile(int profileId, int request, bool start, int? number) =>
      unawaited(
        _switches.run(
          request,
          (settled) => switchForNetworkRule(
            profileId,
            request: request,
            current: () => mounted ? ref.read(currentProfileIdProvider) : null,
            lastApplied: loadAppliedProfileId,
            switchProfile: ref.read(profileApplierProvider).switchProfile,
            settled: settled,
            // Queued now, not awaited: a start may wait on Android's consent.
            // Whether it still stands is asked in its turn, which may come
            // after decisions the service told meanwhile.
            thenStart: start
                ? (request) async => unawaited(
                    ref
                        .read(runControllerProvider)
                        .want(
                          true,
                          source: WishSource.service,
                          request: request,
                          stands: ruleStartGuard(
                            _decisions,
                            number,
                            profileId: profileId,
                          ),
                        ),
                  )
                : null,
            stands: () => _decisions.switchStands(number),
            dropped: (running) => _plugin.switchDropped(request, running),
          ),
        ),
      );

  Future<void> _onRulesChanged() async {
    await _rebakeMirror();
    if (ref.read(networkRulesSettingsProvider).enabled) {
      await _plugin.reevaluate();
    }
  }

  Future<void> _onSettingsChanged() async {
    final enabled = ref.read(networkRulesSettingsProvider).enabled;
    await _publishMirror();
    final wasEnabled = _lastEnabled;
    _lastEnabled = enabled;
    if (wasEnabled != enabled) {
      await _plugin.setEnabled(enabled);
    } else if (enabled) {
      await _plugin.reevaluate();
    }
  }

  void _onStatus(NetworkRuleStatus status) {
    _decisions.heard(status);
    if (!mounted) return;
    ref.read(currentNetworkSnapshotProvider.notifier).update(status.snapshot);
    ref.read(lastNetworkRuleStatusProvider.notifier).update(status);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Reads the rules' status as the app opens, telling [heard] of it. The
/// rules' service is started first: after a force-stop it is not running
/// yet, and no status then is no decision, which it tells once it has one.
Future<void> readRulesStatus(
  NetworkRulesPlugin plugin,
  void Function(NetworkRuleStatus status) heard,
) async {
  await plugin.setEnabled(true);
  final status = await plugin.getStatus();
  if (status != null) heard(status);
}

/// The engine's decisions as the service told them last.
final engineDecisionsProvider = Provider<EngineDecisions>(
  (_) => EngineDecisions(),
);

/// The guard of a network rule's start ([RunWish.stands]), handed over as
/// decision [decision], with its profile switch to [profileId] or as the
/// tile's start without one: it stands while no later decision says
/// otherwise ([EngineDecisions.startStands]). Null for any other start. The
/// service also carries out every stop the rules decide, the tunnel off
/// too, which supersedes a start queued before it; a switch's start is asked
/// for only once the switch ends, after such a stop, and this guard is what
/// drops it then.
///
/// Asked for only when the service hands such a start over, so it also notes
/// that the decision handed one ([EngineDecisions.handedStart]).
bool Function()? ruleStartGuard(
  EngineDecisions decisions,
  int? decision, {
  int? profileId,
}) {
  if (decision == null) return null;
  decisions.handedStart(decision);
  return () => decisions.startStands(decision, profileId: profileId);
}

/// A network rule's profile switches with the app open, one at a time, and
/// the mirror writes that wait for them. The mirror shows the active profile:
/// one that showed the rule's profile and then the one before, after a
/// refusal, would read as a pick by hand, and the service takes the profile a
/// switch ended with for the rule's only while the mirror on disk shows it.
class RuleSwitches {
  /// Writes the mirror as things are now.
  final Future<void> Function() writeMirror;

  /// Tells the service where the switch handed over as [request] ended.
  final Future<void> Function(int request, int? profileId) settle;

  Future<void> _last = Future.value();
  var _inFlight = 0;

  RuleSwitches({required this.writeMirror, required this.settle});

  /// Runs [body] for switch [request] once the ones before it have ended.
  /// [body] ends the switch with the step it is given: the mirror is written
  /// first, then the service told.
  Future<void> run(
    int request,
    Future<void> Function(Future<void> Function(int? profileId) settled) body,
  ) {
    _inFlight++;
    return _last = _last
        .then(
          (_) => body((profileId) async {
            await writeMirror();
            await settle(request, profileId);
          }),
        )
        .catchError((Object e) => commonPrint.log('rule switch: $e'))
        .whenComplete(() => _inFlight--);
  }

  /// Done once no switch is in flight, ones that start meanwhile included,
  /// so a mirror write waiting here never shows a switch half way.
  Future<void> idle() async {
    while (_inFlight > 0) {
      await _last;
    }
  }
}

/// The engine's decisions as the service tells them ([NetworkRuleStatus]), in
/// the order of their numbers: told out of turn, an older one counts for
/// nothing.
class EngineDecisions {
  int? _latest;
  var _starts = false;
  int? _profileId;
  NetworkDecision? _decision;
  NetworkManualOverride? _override;
  var _held = false;
  final _known = Completer<void>();

  /// Whether a status of the rules was heard.
  bool get known => _known.isCompleted;

  /// How long the launch's auto-start waits for the rules' status.
  Duration statusWait = const Duration(seconds: 3);

  /// Done once the status is [known], or after [statusWait] at the most.
  Future<void> whenKnown() =>
      _known.future.timeout(statusWait, onTimeout: () {});

  void heard(NetworkRuleStatus status) {
    if (!known) _known.complete();
    final number = status.number;
    final latest = _latest;
    if (number == null || (latest != null && number < latest)) return;
    _latest = number;
    _starts =
        status.decision == NetworkDecision.start &&
        status.manualOverride == null &&
        !status.held;
    _profileId = status.profileId;
    _decision = status.decision;
    _override = status.manualOverride;
    _held = status.held;
  }

  /// Whether a start of the app's own (the launch's auto-start) may go
  /// ahead while the rules are on: the current decision owns on and off, so
  /// not where it keeps the VPN off (a stop, or a start held back) unless
  /// the person turned it on there by hand. Nor before any status was
  /// heard: against a decision unknown the VPN stays off, for the rules'
  /// first decision to start it.
  bool allowsOwnStart() {
    if (!known) return false;
    if (_latest == null) return true;
    return switch (_override) {
      NetworkManualOverride.vpnOn => true,
      NetworkManualOverride.vpnOff => false,
      _ => switch (_decision) {
        NetworkDecision.stop => false,
        NetworkDecision.start => !_held,
        _ => true,
      },
    };
  }

  /// Whether the start that decision [number] handed over with its switch to
  /// [profileId] still stands, asked when the start's turn comes: no later
  /// decision has said otherwise (off, leave as is, a change by hand, a start
  /// held back, or another profile, whose switch carries its own start). The
  /// phone may have moved to a network whose rule keeps the VPN off; with the
  /// tunnel down the service had nothing to stop, and the start must not
  /// bring it up there.
  ///
  /// A start the latest decision itself handed over ([handedStart]) stands
  /// though the decision wants none of its own: a decision that leaves the
  /// VPN as it is hands one over to restart a tunnel an older decision's
  /// rebuild left down.
  bool startStands(int? number, {int? profileId}) {
    final latest = _latest;
    if (number == null || latest == null || latest < number) return true;
    final wanted = _profileId;
    final handed =
        latest == number && _handed.contains(number) && _override == null;
    return (_starts || handed) &&
        !_held &&
        (wanted == null || wanted == profileId);
  }

  /// Whether the profile switch decision [number] handed over may still be
  /// carried out when its turn comes: its decision is the latest and not
  /// overridden by hand. A later decision hands over its own.
  bool switchStands(int? number) {
    final latest = _latest;
    if (number == null || latest == null || latest < number) return true;
    return latest == number && _override == null;
  }

  // The decisions that handed a start over, the latest's among them.
  final _handed = <int>{};

  /// Decision [number] handed a start over (a switch that carries it, or
  /// the tile's start the service sends for it).
  void handedStart(int number) {
    final latest = _latest;
    if (latest != null) _handed.removeWhere((n) => n < latest);
    _handed.add(number);
  }
}

/// A network rule's switch to [profileId] with the app open, handed over as
/// [request]: one apply that carries the profile the core last took, so a
/// refused one brings that back in the same step instead of the tunnel going
/// down. The stop and start it brings about echo [request]. Where it ended is
/// [settled] before this returns: the profile chosen then, when it is the
/// rule's or the one before, so the service takes either for the rule's.
/// With the tunnel down and the rule wanting it up, the switch carries the
/// start ([thenStart], under [request]): a start of its own could bring the
/// tunnel up on the profile loaded before the rule's is applied.
Future<void> switchForNetworkRule(
  int profileId, {
  required int request,
  required int? Function() current,
  required Future<int?> Function() lastApplied,
  required Future<bool> Function(int profileId, {int? fallbackProfileId})
  switchProfile,
  required Future<void> Function(int? profileId) settled,
  Future<void> Function(int request)? thenStart,
  bool Function()? stands,
  Future<void> Function(int? running)? dropped,
}) async {
  // Asked when its turn comes, as its start is: one whose decision a change
  // by hand or a later decision superseded switches nothing and starts
  // nothing, and the service is told it was [dropped], not that it ended,
  // with the profile the core runs ([lastApplied], not the one picked, whose
  // apply may still be refused and taken back): it expects that one instead,
  // so it is not taken for a pick by hand, and a later pick of another is.
  if (stands?.call() == false) {
    await dropped?.call(await lastApplied());
    return;
  }
  int? fallback;
  try {
    if (current() == profileId) return;
    fallback = await lastApplied();
    await forRequest(
      request,
      () => switchProfile(profileId, fallbackProfileId: fallback),
    );
  } finally {
    final now = current();
    await settled(now == profileId || now == fallback ? now : null);
    if (thenStart != null) await thenStart(request);
  }
}
