bool shouldScheduleVpnReestablish({
  required bool isStarted,
  required Object currentVpnState,
  required Object? lastVpnState,
}) {
  return isStarted && currentVpnState != lastVpnState;
}

bool shouldRunVpnReestablish({
  required bool isStarted,
  required bool forceReestablish,
  required Object currentVpnState,
  required Object? lastVpnState,
}) {
  if (forceReestablish) return isStarted;
  return shouldScheduleVpnReestablish(
    isStarted: isStarted,
    currentVpnState: currentVpnState,
    lastVpnState: lastVpnState,
  );
}

/// A new tunnel to set up: for an app set that changed ([force]), for a
/// tunnel set up again whatever the settings ([recreate]), or else for a
/// new VPN state; [request] is the rule's switch it is for.
typedef ReestablishPlan = ({bool force, bool recreate, int? request});

/// What the next new tunnel is for, gathered from the changes since the
/// last one: whether one is due, and what it carries. The manager hears the
/// changes and runs the timer; the decision is here.
class ReestablishPlanner {
  // An app set changed, which the VPN state does not show.
  bool _force = false;
  // The tunnel passed nothing: set it up again whatever the settings.
  bool _recreate = false;
  // The network rule's switch the change came from.
  int? _request;
  bool _running = false;

  /// A change asks for a new tunnel: [force] for one the VPN state does not
  /// show, [recreate] for one set up again whatever the settings. [request]
  /// is the rule's switch it came from; a later change of another kind
  /// makes it the app's own.
  void ask({bool force = false, bool recreate = false, int? request}) {
    _force |= force;
    _recreate |= recreate;
    _request = request;
  }

  /// A start or a stop: a start takes in what was asked, a stop drops it.
  void clear() {
    _force = false;
    _recreate = false;
    _request = null;
  }

  /// Whether a new tunnel is due: the VPN state moved from the one it was
  /// [established] with, or a change asked for one ([appsChanged] tells
  /// whether an app set still differs, as a later apply may bring it back).
  bool due({
    required bool isStarted,
    required Object current,
    required Object? established,
    required bool Function() appsChanged,
  }) => shouldRunVpnReestablish(
    isStarted: isStarted,
    forceReestablish: (_force && appsChanged()) || _recreate,
    currentVpnState: current,
    lastVpnState: established,
  );

  /// Takes the new tunnel due now, or null when one is under way or none
  /// is due; what it carries is cleared. [finish] when it is done.
  ReestablishPlan? begin({
    required bool isStarted,
    required Object current,
    required Object? established,
    required bool Function() appsChanged,
  }) {
    if (_running) return null;
    if (!due(
      isStarted: isStarted,
      current: current,
      established: established,
      appsChanged: appsChanged,
    )) {
      return null;
    }
    _running = true;
    final plan = (force: _force, recreate: _recreate, request: _request);
    clear();
    return plan;
  }

  void finish() => _running = false;

  /// Whether [plan], taken some time ago, is still due: one set up again
  /// always is; one for an app set while the set still differs
  /// ([appsChanged]); one for a new VPN state while it differs from the one
  /// [established]. None is once stopped.
  static bool stillDue(
    ReestablishPlan plan, {
    required bool isStarted,
    required Object current,
    required Object? established,
    required bool Function() appsChanged,
  }) => shouldRunVpnReestablish(
    isStarted: isStarted,
    forceReestablish: plan.recreate || (plan.force && appsChanged()),
    currentVpnState: current,
    lastVpnState: established,
  );
}
