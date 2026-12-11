import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/manager/vpn_manager.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's stop and start, as the reconnect asks for them.
class _Rebuild implements TunnelRebuild {
  final calls = <(String, int?)>[];

  /// Holds a rebuild in the lane, as a start or stop ahead of it would.
  Completer<void>? queued;

  /// The notices shown, whether each was of a tunnel set up again.
  final notices = <bool>[];

  @override
  Future<void> rebuild({
    int? request,
    bool Function()? stillDue,
    void Function()? proceeding,
  }) async {
    await queued?.future;
    // As RunController.rebuild: what is no longer due by its turn is not done.
    if (stillDue != null && !stillDue()) return;
    proceeding?.call();
    calls.addAll([('stop', request), ('start', request)]);
  }

  @override
  void notice({required bool recreate}) => notices.add(recreate);
}

// A new tunnel the app sets up after a change the running one cannot take:
// the stop and the start of a rule's switch echo the switch's number.
void main() {
  late ProviderContainer container;
  late _Rebuild rebuild;

  // The profile's app set as the Settings page shows it, read anew after
  // each edit: [nextShown] is what the next read gives.
  late Future<AccessControlProps> nextShown;

  setUp(() {
    nextShown = Future.value(const AccessControlProps());
    container = ProviderContainer(
      overrides: [
        effectiveAccessControlProvider.overrideWith((ref) => nextShown),
      ],
    );
    rebuild = _Rebuild();
  });

  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: VpnManager(rebuild: rebuild, child: const SizedBox()),
    ),
  );

  Future<void> running(WidgetTester tester) async {
    container.read(runStateProvider.notifier).report(DateTime.now());
    await tester.pump();
  }

  testWidgets('a rule\'s switch that needs other apps rebuilds under its '
      'number', (tester) async {
    await pump(tester);
    await running(tester);

    container.read(vpnReestablishSignalProvider.notifier).bump(request: 9);
    await tester.pump(const Duration(seconds: 3));

    expect(rebuild.calls, [('stop', 9), ('start', 9)]);
  });

  testWidgets('a change of the person\'s after it within the wait makes the '
      'rebuild theirs', (tester) async {
    await pump(tester);
    await running(tester);

    container.read(vpnReestablishSignalProvider.notifier).bump(request: 9);
    await tester.pump(const Duration(seconds: 1));
    container.read(vpnReestablishSignalProvider.notifier).bump();
    await tester.pump(const Duration(seconds: 3));

    expect(rebuild.calls, [('stop', null), ('start', null)]);
  });

  group('an app set the editor changes', () {
    const onlyFlint = AccessControlProps(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['io.github.oviron.flint.dev'],
    );
    const everyApp = AccessControlProps();

    // A tunnel up with [apps], its set read, and a config the core took with
    // [accepted]; the Settings page shows the set read before the edit,
    // [shown], and reads it again meanwhile.
    Future<void> runningWith(
      WidgetTester tester, {
      required AccessControlProps apps,
      required AccessControlProps accepted,
      required AccessControlProps shown,
    }) async {
      final start = DateTime.now();
      container.read(runStateProvider.notifier).report(start);
      container.read(tunnelRunProvider.notifier)
        ..up(start)
        ..appsRead(start, apps)
        ..established(container.read(vpnStateProvider));
      nextShown = Future.value(shown);
      container.listen(effectiveAccessControlProvider, (_, _) {});
      await tester.pump();
      nextShown = Completer<AccessControlProps>().future;
      container.invalidate(effectiveAccessControlProvider);
      container
          .read(appliedCoreProvider.notifier)
          .accepted(
            const {},
            profileId: 1,
            port: 7890,
            lan: false,
            setupState: _setup,
            accessControl: accepted,
          );
      await tester.pump();
    }

    testWidgets('Selected to All rebuilds for every app while the page still '
        'reads the set', (tester) async {
      await pump(tester);
      await runningWith(
        tester,
        apps: onlyFlint,
        accepted: everyApp,
        shown: onlyFlint,
      );

      // As the apply asks once the core took the new set (checkTunnelApps).
      container.read(vpnReestablishSignalProvider.notifier).bump();
      await tester.pump(const Duration(seconds: 3));

      expect(rebuild.calls, [('stop', null), ('start', null)]);
      expect(rebuild.notices, [false]);
    });

    testWidgets('All to Selected rebuilds for the one app', (tester) async {
      await pump(tester);
      await runningWith(
        tester,
        apps: everyApp,
        accepted: onlyFlint,
        shown: everyApp,
      );

      container.read(vpnReestablishSignalProvider.notifier).bump();
      await tester.pump(const Duration(seconds: 3));

      expect(rebuild.calls, [('stop', null), ('start', null)]);
    });

    testWidgets('a network rule\'s switch to a profile with other apps '
        'rebuilds under its number', (tester) async {
      await pump(tester);
      await runningWith(
        tester,
        apps: onlyFlint,
        accepted: everyApp,
        shown: onlyFlint,
      );

      container.read(vpnReestablishSignalProvider.notifier).bump(request: 4);
      await tester.pump(const Duration(seconds: 3));

      expect(rebuild.calls, [('stop', 4), ('start', 4)]);
    });

    testWidgets('an apply that takes the tunnel\'s set back while the rebuild '
        'waits its turn leaves the tunnel as it is', (tester) async {
      await pump(tester);
      await runningWith(
        tester,
        apps: onlyFlint,
        accepted: everyApp,
        shown: onlyFlint,
      );
      rebuild.queued = Completer();

      container.read(vpnReestablishSignalProvider.notifier).bump();
      await tester.pump(const Duration(seconds: 3));
      // The set the tunnel runs is the one accepted again.
      container
          .read(appliedCoreProvider.notifier)
          .accepted(
            const {},
            profileId: 1,
            port: 7890,
            lan: false,
            setupState: _setup,
            accessControl: onlyFlint,
          );
      rebuild.queued!.complete();
      await tester.pump();

      expect(rebuild.calls, isEmpty);
      // Nor is a reconnect announced.
      expect(rebuild.notices, isEmpty);
    });

    testWidgets('a later apply that took the tunnel\'s set back rebuilds '
        'nothing', (tester) async {
      await pump(tester);
      await runningWith(
        tester,
        apps: onlyFlint,
        accepted: onlyFlint,
        shown: everyApp,
      );

      container.read(vpnReestablishSignalProvider.notifier).bump();
      await tester.pump(const Duration(seconds: 3));

      expect(rebuild.calls, isEmpty);
    });
  });
}

const _setup = SetupState(
  profileId: 1,
  profileLastUpdateDate: 1,
  overwriteType: OverwriteType.standard,
  addedRules: [],
  script: null,
  overrideDns: false,
  dns: defaultDns,
  dnsOverrideKeys: {},
);
