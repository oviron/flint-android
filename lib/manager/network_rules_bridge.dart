// Wires Dart rule state to the resident Kotlin service: mirror on change,
// master-switch toggle, and pushed status fed back into providers.

import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/network_rules/plugin.dart';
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
  ({List<NetworkRule> rules, Map<int, ProfileCacheEntry> entries})? _lastBake;

  // A network rule's profile switches in flight. The mirror shows the active
  // profile, so it is written only once the service knows where they ended:
  // one that showed the rule's profile and then the one before, after a
  // refusal, would read as a pick by hand.
  Future<void> _switches = Future.value();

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
    await _rebakeMirror();
    if (settings.enabled) {
      await _plugin.setEnabled(true);
      final status = await _plugin.getStatus();
      if (status != null) _onStatus(status);
    }
  }

  Future<void> _rebakeMirror() async {
    await _switches;
    await _writeQueue.schedule(_write, rebake: true);
  }

  Future<void> _publishMirror() async {
    await _switches;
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
      selectedMaps: {
        for (final e in bake.entries.entries) e.key: e.value.selectedMap,
      },
      profileNames: {for (final e in bake.entries.entries) e.key: e.value.name},
      accessControls: {
        for (final e in bake.entries.entries)
          if (e.value.accessControl case final acl?) e.key: acl.toJson(),
      },
      activeProfileId: ref.read(currentProfileIdProvider),
    );
    await writeNetworkRulesMirror(await appPath.homeDirPath, json);
  }

  // Bake the per-profile config cache (<id>.yaml files) BEFORE the mirror that
  // references them, so the resident never reads a rule whose config is absent.
  Future<void> _bake() async {
    final rules = ref.read(networkRulesStreamProvider).value ?? const [];
    _lastBake = (
      rules: rules,
      entries: await appController.rebuildNetworkRulesCache(
        networkRuleProfileIds(rules),
      ),
    );
  }

  // Engine asked (Flutter alive) for a profile switch: route it through the
  // app's own machinery so currentProfile + config + UI stay coherent, rather
  // than the resident swapping config.yaml behind Dart's back.
  void _onSwitchProfile(int profileId, int request, bool start) {
    final switching = switchForNetworkRule(
      profileId,
      request: request,
      current: () => mounted ? ref.read(currentProfileIdProvider) : null,
      lastApplied: preferences.getAppliedProfileId,
      switchProfile: appController.switchProfile,
      settled: (active) => _plugin.switchSettled(request, active),
      // Queued now, not awaited: a start may wait on Android's consent.
      thenStart: start
          ? (request) async =>
                unawaited(appController.ensureStatus(true, request: request))
          : null,
    ).catchError((Object e) => commonPrint.log('rule switch: $e'));
    _switches = Future.wait([_switches, switching]);
  }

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
    if (!mounted) return;
    ref.read(currentNetworkSnapshotProvider.notifier).update(status.snapshot);
    ref.read(lastNetworkRuleStatusProvider.notifier).update(status);
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
}) async {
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
