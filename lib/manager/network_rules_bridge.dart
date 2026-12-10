// Wires Dart rule state to the resident Kotlin service: mirror on change,
// master-switch toggle, and pushed status fed back into providers.

import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/network_state.dart';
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

  Future<void> _rebakeMirror() => _writeQueue.schedule(_write, rebake: true);

  Future<void> _publishMirror() => _writeQueue.schedule(_write, rebake: false);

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
      bundles: {for (final bundle in bake.bundles.values) bundle.dir},
      sync: (paths) async => plugin?.syncFiles(paths),
      underHold: (step) async {
        if (plugin == null) return step();
        final hold = await plugin.holdConfig();
        try {
          await step();
        } finally {
          await plugin.releaseConfig(hold);
        }
      },
    );
  }

  // Bake the profiles' bundles BEFORE the mirror that names them, so the
  // resident never reads a rule whose bundle is absent.
  Future<void> _bake() async {
    final rules = ref.read(networkRulesStreamProvider).value ?? const [];
    _lastBake = (
      rules: rules,
      bundles: await appController.rebuildNetworkRulesCache(
        networkRuleProfileIds(rules),
      ),
    );
  }

  // Engine asked (Flutter alive) for a profile switch: route it through the
  // app's own machinery so currentProfile + config + UI stay coherent, rather
  // than the resident swapping config.yaml behind Dart's back.
  void _onSwitchProfile(int profileId) => unawaited(
    switchForNetworkRule(
      profileId,
      current: ref.read(currentProfileIdProvider),
      lastApplied: loadAppliedProfileId,
      switchProfile: appController.switchProfile,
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
    if (!mounted) return;
    ref.read(currentNetworkSnapshotProvider.notifier).update(status.snapshot);
    ref.read(lastNetworkRuleStatusProvider.notifier).update(status);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A network rule's switch to [profileId] with the app open: one apply that
/// carries the profile the core last took, so a refused one brings that
/// back in the same step instead of the tunnel going down.
Future<void> switchForNetworkRule(
  int profileId, {
  required int? current,
  required Future<int?> Function() lastApplied,
  required Future<bool> Function(int profileId, {int? fallbackProfileId})
  switchProfile,
}) async {
  if (current == profileId) return;
  await switchProfile(profileId, fallbackProfileId: await lastApplied());
}
