import 'package:flint/models/models.dart';
import 'package:flint/providers/run_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _keep = Object();

/// What the tunnel that runs, or ran last, was built with and found at its
/// start.
@immutable
class TunnelRun {
  /// The start of the tunnel [apps] belongs to; null while down.
  final DateTime? start;

  /// The app set baked into the tunnel at establish, as the Android side
  /// wrote it; null while down or until it is read.
  final AccessControlProps? apps;

  /// The options the tunnel was last established with: a change of the
  /// system proxy, IPv6, MTU and the like needs a new one.
  final VpnState? vpnState;

  /// The counters read when the tunnel came up, so usage can be reported
  /// for this session. Null after a cold start into a running tunnel: the
  /// baseline is gone with the old isolate, and we say so rather than
  /// invent one.
  final HealthStats? healthBaseline;

  /// The tunnel was running when the core's process died; a restart of the
  /// core brings it back. Cleared once a tunnel is up again or by a stop
  /// asked for, so a refused consent or a stop by hand is never undone.
  final bool lostToCrash;

  const TunnelRun({
    this.start,
    this.apps,
    this.vpnState,
    this.healthBaseline,
    this.lostToCrash = false,
  });

  TunnelRun _copyWith({
    Object? start = _keep,
    Object? apps = _keep,
    Object? vpnState = _keep,
    Object? healthBaseline = _keep,
    bool? lostToCrash,
  }) => TunnelRun(
    start: identical(start, _keep) ? this.start : start as DateTime?,
    apps: identical(apps, _keep) ? this.apps : apps as AccessControlProps?,
    vpnState: identical(vpnState, _keep)
        ? this.vpnState
        : vpnState as VpnState?,
    healthBaseline: identical(healthBaseline, _keep)
        ? this.healthBaseline
        : healthBaseline as HealthStats?,
    lostToCrash: lostToCrash ?? this.lostToCrash,
  );
}

class TunnelRunNotifier extends Notifier<TunnelRun> {
  @override
  TunnelRun build() => const TunnelRun();

  /// A tunnel that started at [start] runs. True when it is a new one, whose
  /// app set is still to be read ([appsRead]).
  bool up(DateTime start) {
    final isNew = state.start != start;
    state = isNew
        ? state._copyWith(start: start, apps: null, lostToCrash: false)
        : state._copyWith(lostToCrash: false);
    return isNew;
  }

  /// The app set read for the tunnel that started at [start]; dropped, and
  /// false, when another runs by now.
  bool appsRead(DateTime start, AccessControlProps? apps) {
    if (state.start != start) return false;
    state = state._copyWith(apps: apps);
    return true;
  }

  /// No tunnel runs.
  void down() => state = state._copyWith(start: null, apps: null);

  /// Whether the tunnel went down with the core's process.
  void lost(bool lostToCrash) =>
      state = state._copyWith(lostToCrash: lostToCrash);

  /// The tunnel is established with [vpnState].
  void established(VpnState vpnState) =>
      state = state._copyWith(vpnState: vpnState);

  void baseline(HealthStats? stats) =>
      state = state._copyWith(healthBaseline: stats);

  /// The counters [read] for the tunnel that started at [start]; dropped
  /// when another runs by now, or none.
  Future<void> readBaseline(DateTime start, Future<HealthStats?> read) async {
    final stats = await read;
    if (state.start == start) baseline(stats);
  }

  /// The core's process died. True, and marked [TunnelRun.lostToCrash], when
  /// it took a running tunnel with it; a stop under way wins, so a restart
  /// does not bring back what the person just turned off.
  bool coreDied() {
    final run = ref.read(runStateProvider);
    final wasRunning = run.runningSince != null && run.startTime != null;
    lost(wasRunning);
    return wasRunning;
  }
}

final tunnelRunProvider = NotifierProvider<TunnelRunNotifier, TunnelRun>(
  TunnelRunNotifier.new,
);
