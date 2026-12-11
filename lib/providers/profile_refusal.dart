import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The core refused a newly selected profile and the app went back to [kept].
class ProfileRefusal {
  final String reason;

  /// The name of the profile that stayed active.
  final String kept;

  const ProfileRefusal({required this.reason, required this.kept});
}

/// The last refused switch; cleared when the next switch starts.
class ProfileRefusalNotifier extends Notifier<ProfileRefusal?> {
  @override
  ProfileRefusal? build() => null;

  void report(ProfileRefusal refusal) => state = refusal;

  void clear() => state = null;
}

final profileRefusalProvider =
    NotifierProvider<ProfileRefusalNotifier, ProfileRefusal?>(
      ProfileRefusalNotifier.new,
    );

/// What a finished profile apply means for the selection.
sealed class ApplyOutcome {
  const ApplyOutcome();
}

/// Applied. [refusal] is set when this was the way back after a refused
/// switch: now it can be said that the old profile stayed.
class ApplyDone extends ApplyOutcome {
  final ({String reason, int kept})? refusal;

  const ApplyDone([this.refusal]);
}

/// A newer switch overtook this apply; its result no longer matters.
class ApplyStale extends ApplyOutcome {
  const ApplyStale();
}

/// The core refused a profile whose refreshed scripts are now back: apply
/// it again.
class ApplyRetry extends ApplyOutcome {
  const ApplyRetry();
}

/// The core refused a switch the app made itself: apply [profileId], the
/// profile that ran before, in the same step.
class ApplyFallBack extends ApplyOutcome {
  final int profileId;

  const ApplyFallBack(this.profileId);
}

/// The core refused a switch: select [keep] again.
class ApplyRollback extends ApplyOutcome {
  final int keep;

  const ApplyRollback(this.keep);
}

/// The core did not answer: nothing is known about the profile, so it is
/// neither rolled back nor removed, and the tunnel is left as it is.
class ApplyUnanswered extends ApplyOutcome {
  const ApplyUnanswered();
}

/// Refused with no other profile to go back to, after a config was
/// accepted in this run: the core keeps running the accepted config, so the
/// tunnel stays as it is; report [reason].
class ApplyKept extends ApplyOutcome {
  final String reason;

  const ApplyKept(this.reason);
}

/// Refused before any config was accepted in this run: nothing runs that
/// the app knows of; report [reason] and stop the tunnel.
class ApplyStop extends ApplyOutcome {
  final String reason;

  const ApplyStop(this.reason);
}

/// Remembers the last profile that fully applied and turns each apply's
/// result into what to do next. The core's own record (`appliedProfileId`)
/// is not enough: it also names a profile the core took but that then
/// failed the proxy check.
class ProfileSwitchGuard {
  int? _lastGood;
  var _accepted = false;
  ({String reason, int kept})? _pending;

  /// The core runs a config accepted before this engine (a start from the
  /// tile, a switch without the app): the snapshot the Android side keeps
  /// names its [profileId]. A refusal then keeps the tunnel, and that
  /// profile is the way back until one applies here.
  void knowAccepted(int? profileId) {
    _accepted = true;
    _lastGood ??= profileId;
  }

  ApplyOutcome finish({
    required int? attempted,
    required int? current,
    String? failure,
    bool unanswered = false,
    required Iterable<int> profileIds,
  }) {
    if (failure != null && unanswered) return const ApplyUnanswered();
    final pending = _pending;
    final restoring = pending != null && pending.kept == attempted;
    if (failure == null) {
      _accepted = true;
      _lastGood = attempted;
      _pending = null;
      return ApplyDone(restoring ? pending : null);
    }
    if (restoring) _pending = null;
    if (attempted != current) return const ApplyStale();
    final keep = _lastGood;
    // A refusal leaves the core on what it ran: once any config was
    // accepted, in this run or before it, the tunnel stays on it.
    if (!_accepted) return ApplyStop(failure);
    if (restoring) return ApplyKept(failure);
    if (keep != null && keep != attempted && profileIds.contains(keep)) {
      _pending = (reason: failure, kept: keep);
      return ApplyRollback(keep);
    }
    return ApplyKept(failure);
  }
}

final profileSwitchGuardProvider = Provider<ProfileSwitchGuard>(
  (_) => ProfileSwitchGuard(),
);

/// The last apply's result, for a screen that waits on a profile it
/// selected.
/// [unanswered]: the core did not reply, which says nothing about the
/// profile.
/// [noServers]: applied, but the profile has no server to go through.
typedef ProfileApplyResult = ({
  int? profileId,
  String? failure,
  bool unanswered,
  bool noServers,
});

class ProfileApplyResults extends Notifier<ProfileApplyResult?> {
  @override
  ProfileApplyResult? build() => null;

  void put(ProfileApplyResult result) => state = result;
}

final profileApplyResultProvider =
    NotifierProvider<ProfileApplyResults, ProfileApplyResult?>(
      ProfileApplyResults.new,
    );
