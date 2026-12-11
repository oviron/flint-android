import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _keep = Object();

/// What the core was last handed in this session, by a profile's apply or
/// an update of the settings. A view of the outcomes the config coordinator
/// gave the app's own transactions: what a start without the app runs, and
/// what a hot update is built on, are the coordinator's (AcceptedConfig),
/// never this.
@immutable
class AppliedCore {
  /// The config the core took last from the app, with the hot changes it
  /// took since; null before one was taken, when a start applies one first,
  /// and once what the core runs is not known.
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

  /// The app set accepted with [config]: read for its profile at the
  /// revision applied, never a set read for another. The tunnel is built
  /// with it.
  final AccessControlProps? accessControl;

  /// How many configs the core has taken from the app's applies this
  /// session: what was decided on an apply's refusal holds only while no
  /// apply was taken since.
  final int accepts;

  const AppliedCore({
    this.config,
    this.profileId,
    this.port,
    this.lan,
    this.setupState,
    this.applying = false,
    this.accessControl,
    this.accepts = 0,
  });

  AppliedCore _copyWith({
    Object? config = _keep,
    Object? profileId = _keep,
    Object? port = _keep,
    Object? lan = _keep,
    Object? setupState = _keep,
    bool? applying,
    Object? accessControl = _keep,
    int? accepts,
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
    accessControl: identical(accessControl, _keep)
        ? this.accessControl
        : accessControl as AccessControlProps?,
    accepts: accepts ?? this.accepts,
  );
}

class AppliedCoreNotifier extends Notifier<AppliedCore> {
  @override
  AppliedCore build() => const AppliedCore();

  /// The core took [config], of [profileId] and built from [setupState],
  /// listening on [port] with or without the [lan], with the app set read
  /// for it ([accessControl]). Only an accepted apply is published: a
  /// refused one leaves the last accepted whole.
  void accepted(
    Map<String, dynamic> config, {
    required int? profileId,
    required int port,
    required bool lan,
    required SetupState setupState,
    AccessControlProps? accessControl,
  }) => state = state._copyWith(
    config: config,
    profileId: profileId,
    port: port,
    lan: lan,
    setupState: setupState,
    accessControl: accessControl,
    accepts: state.accepts + 1,
  );

  /// The core took an update that listens on [port], with or without the
  /// [lan]; it runs [config] now, the accepted config the coordinator holds
  /// with the update on it (none before a config was accepted), with the app
  /// set read for it ([accessControl]). Synchronous, so the next value is
  /// published whole in the step the core's answer arrives: a start in
  /// between never reads the old port.
  void tookUpdate({
    required int port,
    required bool lan,
    required Map<String, dynamic>? config,
    required AccessControlProps? accessControl,
  }) => state = state._copyWith(
    port: port,
    lan: lan,
    config: config,
    accessControl: config == null ? state.accessControl : accessControl,
  );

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
