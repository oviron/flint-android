import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _keep = Object();

/// What the core was last handed in this session, by a profile's apply or
/// an update of the settings.
@immutable
class AppliedCore {
  /// The config the core took last (config.yaml holds it for a start without
  /// the app), with the hot changes it took since; null before one was
  /// taken, when a start applies one first.
  final Map<String, dynamic>? config;

  /// The profile [config] belongs to.
  final int? profileId;

  /// The port last handed to the core, by a config or an update. Whether the
  /// core holds it is the claim in `corePort`.
  final int? port;

  /// Whether the LAN could use [port], as last handed to the core with it.
  final bool? lan;

  /// What the last apply was built from; a profile whose state differs from
  /// it needs setting up again.
  final SetupState? setupState;

  /// A profile's apply is rebuilding the core's config: the IP check and the
  /// updater's second try wait for it.
  final bool applying;

  const AppliedCore({
    this.config,
    this.profileId,
    this.port,
    this.lan,
    this.setupState,
    this.applying = false,
  });

  AppliedCore _copyWith({
    Object? config = _keep,
    Object? profileId = _keep,
    Object? port = _keep,
    Object? lan = _keep,
    Object? setupState = _keep,
    bool? applying,
  }) => AppliedCore(
    config: identical(config, _keep)
        ? this.config
        : config as Map<String, dynamic>?,
    profileId: identical(profileId, _keep) ? this.profileId : profileId as int?,
    port: identical(port, _keep) ? this.port : port as int?,
    lan: identical(lan, _keep) ? this.lan : lan as bool?,
    setupState: identical(setupState, _keep)
        ? this.setupState
        : setupState as SetupState?,
    applying: applying ?? this.applying,
  );
}

class AppliedCoreNotifier extends Notifier<AppliedCore> {
  @override
  AppliedCore build() => const AppliedCore();

  /// The core took [config], of [profileId] and built from [setupState],
  /// listening on [port] with or without the [lan]. Only an accepted apply
  /// is published: a refused one leaves the last accepted whole.
  void accepted(
    Map<String, dynamic> config, {
    required int? profileId,
    required int port,
    required bool lan,
    required SetupState setupState,
  }) => state = state._copyWith(
    config: config,
    profileId: profileId,
    port: port,
    lan: lan,
    setupState: setupState,
  );

  /// The core took an update that listens on [port], with or without the
  /// [lan]. The config takes its hot changes ([withChanges]) while it is
  /// still the one of the profile the core runs ([appliedProfileId], read
  /// before the update under the same hold), and is forgotten otherwise.
  /// Synchronous, so the next value is published whole in the step the
  /// core's answer arrives: a start in between never reads the old port.
  /// Returns the config to write for a start without the app, null for none.
  Map<String, dynamic>? tookUpdate({
    required int port,
    required bool lan,
    required int? appliedProfileId,
    required Map<String, dynamic> Function(Map<String, dynamic> config)
    withChanges,
  }) {
    final config = state.config;
    // Another profile may have been applied without the app meanwhile
    // (the network rules' switch): this one's config is not what runs.
    final next = config != null && appliedProfileId == state.profileId
        ? withChanges(config)
        : null;
    state = state._copyWith(port: port, lan: lan, config: next);
    return next;
  }

  /// What the core runs is not known to be [AppliedCore.config] any more.
  void forget() => state = state._copyWith(config: null);

  /// Runs [apply] marked as [AppliedCore.applying].
  Future<T> whileApplying<T>(Future<T> Function() apply) async {
    state = state._copyWith(applying: true);
    try {
      return await apply();
    } finally {
      state = state._copyWith(applying: false);
    }
  }
}

final appliedCoreProvider = NotifierProvider<AppliedCoreNotifier, AppliedCore>(
  AppliedCoreNotifier.new,
);
