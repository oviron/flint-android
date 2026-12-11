import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flutter_test/flutter_test.dart';

// When a new tunnel is due, and what it carries: the decision VpnManager
// runs on its timer.
void main() {
  ({bool recreate, int? request})? begin(
    ReestablishPlanner p, {
    bool started = true,
    Object current = 'same',
    bool apps = true,
  }) {
    final plan = p.begin(
      isStarted: started,
      current: current,
      established: 'same',
      appsChanged: () => apps,
    );
    return plan == null
        ? null
        : (recreate: plan.recreate, request: plan.request);
  }

  bool stillDue(
    ReestablishPlan plan, {
    Object current = 'same',
    bool apps = true,
  }) => ReestablishPlanner.stillDue(
    plan,
    isStarted: true,
    current: current,
    established: 'same',
    appsChanged: () => apps,
  );

  test('nothing asked and the same state: none due', () {
    expect(begin(ReestablishPlanner()), isNull);
  });

  test('a new VPN state is due, for the app itself', () {
    expect(begin(ReestablishPlanner(), current: 'other'), (
      recreate: false,
      request: null,
    ));
  });

  test('an app set asked for is due only while it still differs', () {
    final p = ReestablishPlanner()..ask(force: true, request: 4);
    expect(begin(p, apps: false), isNull);
    expect(begin(p), (recreate: false, request: 4));
  });

  test('a later change of another kind makes the request the app\'s', () {
    final p = ReestablishPlanner()
      ..ask(force: true, request: 4)
      ..ask();
    expect(begin(p), (recreate: false, request: null));
  });

  test('a tunnel that passed nothing is set up again, apps or not', () {
    final p = ReestablishPlanner()..ask(force: true, recreate: true);
    expect(begin(p, apps: false), (recreate: true, request: null));
  });

  test('one at a time, and what it carried is spent', () {
    final p = ReestablishPlanner()..ask(force: true, request: 4);
    expect(begin(p), isNotNull);
    p.ask(force: true);
    expect(begin(p), isNull, reason: 'one is under way');
    p.finish();
    expect(begin(p), (recreate: false, request: null));
    p.finish();
    expect(begin(p), isNull);
  });

  test('stopped, none is due; a stop or a start drops what was asked', () {
    final p = ReestablishPlanner()..ask(force: true, recreate: true);
    expect(begin(p, started: false), isNull);
    p.clear();
    expect(begin(p), isNull);
  });

  group('still due by its turn', () {
    test('for an app set: only while the set still differs', () {
      const plan = (force: true, recreate: false, request: null);
      expect(stillDue(plan), isTrue);
      expect(stillDue(plan, apps: false), isFalse);
    });

    test('for a new VPN state: only while it differs from the tunnel\'s', () {
      const plan = (force: false, recreate: false, request: null);
      expect(stillDue(plan, current: 'other'), isTrue);
      expect(stillDue(plan), isFalse);
    });

    test('a tunnel set up again always is, but not once stopped', () {
      const plan = (force: false, recreate: true, request: null);
      expect(stillDue(plan, apps: false), isTrue);
      expect(
        ReestablishPlanner.stillDue(
          plan,
          isStarted: false,
          current: 'same',
          established: 'same',
          appsChanged: () => true,
        ),
        isFalse,
      );
    });
  });
}
