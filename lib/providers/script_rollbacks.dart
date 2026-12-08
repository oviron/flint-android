// The way back for scripts refreshed by link, kept per profile that uses
// them until that profile is applied once with the new version. A profile
// not active at the refresh is only built later, when it is switched to;
// if the core refuses it then, the old version comes back.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How to put one refreshed script back, and the profiles still to prove
/// the new version.
class ScriptRollback {
  final Set<int> profileIds;
  final Future<void> Function() restore;

  const ScriptRollback({required this.profileIds, required this.restore});
}

final scriptRollbacksProvider =
    NotifierProvider<ScriptRollbacks, Map<int, ScriptRollback>>(
      ScriptRollbacks.new,
    );

class ScriptRollbacks extends Notifier<Map<int, ScriptRollback>> {
  @override
  Map<int, ScriptRollback> build() => const {};

  /// Keeps [restore] for script [scriptId] until each of [profileIds] has
  /// been applied with it.
  void register(
    int scriptId,
    Set<int> profileIds,
    Future<void> Function() restore,
  ) {
    if (profileIds.isEmpty) return;
    state = {
      ...state,
      scriptId: ScriptRollback(profileIds: profileIds, restore: restore),
    };
  }

  /// The script is settled another way (taken back, deleted, edited).
  void clear(int scriptId) => state = {...state}..remove(scriptId);

  /// [profileId] was applied and the core took it: its scripts are proven.
  void applied(int profileId) {
    state = {
      for (final e in state.entries)
        if (e.value.profileIds.difference({profileId}).isNotEmpty)
          e.key: ScriptRollback(
            profileIds: e.value.profileIds.difference({profileId}),
            restore: e.value.restore,
          ),
    };
  }

  /// The core refused [profileId]: puts back the scripts it got new
  /// versions of. True when something was put back, so the profile can be
  /// applied again.
  Future<bool> restoreFor(int profileId) async {
    final due = [
      for (final e in state.entries)
        if (e.value.profileIds.contains(profileId)) e,
    ];
    if (due.isEmpty) return false;
    final keys = {for (final e in due) e.key};
    state = {
      for (final e in state.entries)
        if (!keys.contains(e.key)) e.key: e.value,
    };
    for (final e in due) {
      await e.value.restore();
    }
    return true;
  }
}
