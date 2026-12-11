import 'dart:io';
import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/providers/own_route.dart';
import 'package:flint/plugins/service.dart' show TunnelPhase;
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_harness.dart';

// The controller's flows as they run on a fake platform: what the launch, a
// start, a stop, a switch of profile and a refused config ask of the core,
// the service and the coordinator, and in what order.
void main() {
  setUpHome();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the launch', () {
    test('connects the core, then applies the profile, no start', () async {
      final h = harness();

      await h.controller.launch();

      expect(calls, ['core.preload', 'apply 1']);
      expect(h.read(initProvider), isTrue);
      expect(h.read(isStartProvider), isFalse);
      expect(h.read(appliedCoreProvider).profileId, first.id);
    });

    test('with auto-run, applies the profile and starts on it', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );

      await h.controller.launch();

      expect(calls, [
        'core.preload',
        'apply 1',
        'core.startListener',
        'service.start',
      ]);
      expect(h.read(isStartProvider), isTrue);
    });

    test('whose start the service does not take closes the listeners it '
        'opened, though the apply takes the error for its own', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.service.startThrows = StateError('binder gone');

      await h.controller.launch();

      expect(h.core.listening, isFalse);
      expect(h.service.stops, [false]);
      expect(h.read(isStartProvider), isFalse);
      expect(h.read(statusQueueProvider).wish?.on, isFalse);
    });

    test('a start asked for while it runs waits for it', () async {
      final h = harness();

      final launch = h.controller.launch();
      final start = h.run.want(true);
      await Future.wait([launch, start]);

      expect(calls, [
        'core.preload',
        'apply 1',
        'core.startListener',
        'service.start',
      ]);
      expect(h.read(isStartProvider), isTrue);
    });
  });

  test(
    'the error handlers the launch puts in go when its graph does',
    () async {
      final flutter = FlutterError.onError;
      final platform = PlatformDispatcher.instance.onError;
      final h = harness();
      await h.controller.launch();
      expect(FlutterError.onError, isNot(same(flutter)));

      h.container.dispose();

      expect(FlutterError.onError, same(flutter));
      expect(PlatformDispatcher.instance.onError, same(platform));
    },
  );

  test('another network looks at the IP again; the VPN coming or going '
      'leaves it to the run state', () async {
    final h = harness();
    int checks() => h.read(checkIpNumProvider);
    final before = checks();

    h.controller.connectivityChanged([ConnectivityResult.wifi]);
    expect(checks(), before + 1);
    h.controller.connectivityChanged([ConnectivityResult.vpn]);
    expect(checks(), before + 1, reason: 'the VPN came');
    h.controller.connectivityChanged([
      ConnectivityResult.vpn,
      ConnectivityResult.mobile,
    ]);
    expect(checks(), before + 2);
    h.controller.connectivityChanged([ConnectivityResult.mobile]);
    expect(checks(), before + 2, reason: 'the VPN went');
  });

  group('a restart of the core', () {
    test('waits for an apply in flight before it lets the core go', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();
      h.transactions.holdApply = Completer();

      final apply = h.applier.applyProfile(force: true);
      while (!calls.contains('apply 1')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      final restart = h.run.restartCore();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(calls, isNot(contains('core.shutdown')));

      h.transactions.holdApply!.complete();
      h.transactions.holdApply = null;
      await Future.wait([apply, restart]).timeout(const Duration(seconds: 5));

      expect(
        calls.indexOf('apply 1 answered'),
        lessThan(calls.indexOf('core.shutdown')),
      );
    });

    test('asked from within a turn of the profile lane runs there', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();

      await h
          .read(profileQueueProvider)
          .run(() => h.run.restartCore())
          .timeout(const Duration(seconds: 5));

      expect(calls, contains('core.shutdown'));
    });

    // An edit in the profile lane whose apply is refused while a restart
    // waits for that lane: the tunnel runs on no config this run accepted,
    // so the refusal asks for a stop, which runs once the turn ends.
    Future<Harness> refusedWhileRestarting({
      required void Function(Harness h) afterRefusal,
    }) async {
      final h = harness();
      h.read(runStateProvider.notifier).report(DateTime.now());
      h.read(startupGateProvider).open();
      h.transactions.refuse[first.id] = 'bad rule';
      final edit = Completer<void>();

      final editing = h.read(profileQueueProvider).run(() async {
        await edit.future;
        await h.applier.applyProfile(force: true);
        afterRefusal(h);
      });
      final restart = h.run.restartCore();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      edit.complete();

      await Future.wait([editing, restart]).timeout(const Duration(seconds: 5));
      // Whatever was queued behind them is through: no stop of the test's.
      await h
          .read(statusQueueProvider)
          .run(() async {})
          .timeout(const Duration(seconds: 5));
      return h;
    }

    test('an edit\'s refusal that must stop the tunnel and a restart waiting '
        'for it: neither waits for the other, and the stop is made', () async {
      // The new core does not connect: nothing the restart applies.
      final h = await refusedWhileRestarting(
        afterRefusal: (h) => h.core.preloadAnswer = 'gone',
      );

      expect(calls, contains('core.shutdown'));
      expect(calls, contains('core.stopListener'));
      expect(h.read(isStartProvider), isFalse);
    });

    test('a refusal\'s stop that a restart\'s working apply overtook is '
        'dropped', () async {
      // The restart's apply takes the profile.
      final h = await refusedWhileRestarting(
        afterRefusal: (h) => h.transactions.refuse.clear(),
      );

      final up = calls.lastIndexOf('core.startListener');
      expect(up, isNonNegative);
      expect(calls.sublist(up), isNot(contains('core.stopListener')));
      expect(h.read(isStartProvider), isTrue);
    });

    test('a refusal while a start already asked for waits for the profile '
        'lane leaves the start the last word: a later crash of the core '
        'still brings the tunnel back', () async {
      final h = harness();
      h.read(runStateProvider.notifier).report(DateTime.now());
      h.read(startupGateProvider).open();
      h.transactions.refuse[first.id] = 'bad rule';
      final edit = Completer<void>();
      final editing = h.read(profileQueueProvider).run(() async {
        await edit.future;
        await h.applier.applyProfile(force: true);
        // The start's own apply, after this turn, is taken.
        h.transactions.refuse.clear();
      });
      // A start asked for now (the launch's, a restart's), whose apply
      // waits for the edit's turn.
      final start = h.run.launchRun(on: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      edit.complete();
      await Future.wait([editing, start]).timeout(const Duration(seconds: 5));
      await h
          .read(statusQueueProvider)
          .run(() async {})
          .timeout(const Duration(seconds: 5));
      expect(h.read(isStartProvider), isTrue);
      calls.clear();

      // The core's process dies with the tunnel; the service brings it back.
      h.core.connected = false;
      h.service.runTime = null;
      await h.run.applyRunState(null);
      await h.run.recover().timeout(const Duration(seconds: 5));

      expect(calls, contains('core.startListener'));
      expect(calls, contains('service.start'));
      expect(h.read(isStartProvider), isTrue);
    });

    test('a restart whose apply is taken but whose listeners do not start '
        'shows off, not the tunnel it had', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      await h.controller.launch();
      expect(h.read(isStartProvider), isTrue);
      h.core.listenersStart = false;
      calls.clear();

      await h.run.restartCore().timeout(const Duration(seconds: 5));

      expect(calls, contains('apply 1'));
      expect(calls, contains('core.startListener'));
      expect(h.read(isStartProvider), isFalse);
      expect(calls, contains('service.stop'));
      // The listeners that did not start are stopped once, not again.
      expect(calls.where((c) => c == 'core.stopListener'), hasLength(1));
    });

    Future<Harness> runningAutoRun({
      ClashConfig patch = defaultClashConfig,
    }) async {
      final h = harness(
        patch: patch,
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      await h.controller.launch();
      expect(h.read(isStartProvider), isTrue);
      calls.clear();
      h.service.stops.clear();
      return h;
    }

    test('a healthy rebuild ends without a final stop', () async {
      final h = await runningAutoRun();

      await h.run.rebuild().timeout(const Duration(seconds: 5));

      expect(h.service.stops, [true]);
      expect(h.read(isStartProvider), isTrue);
    });

    test('a switch to Port only whose port is taken ends the rebuild as a '
        'final stop', () async {
      final taken = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(taken.close);
      final h = await runningAutoRun(
        patch: defaultClashConfig.copyWith(mixedPort: taken.port),
      );
      h.read(vpnSettingProvider.notifier).value = const VpnProps(enable: false);

      await h.run.rebuild().timeout(const Duration(seconds: 10));

      expect(h.service.stops, [true, false]);
      expect(h.read(isStartProvider), isFalse);
      expect(h.read(portTakenProvider), taken.port);
    });

    test('a recovery asked for while a rebuild fails does not start the '
        'tunnel after its final stop', () async {
      final h = await runningAutoRun();
      h.core.listenersStart = false;

      final rebuild = h.run.rebuild();
      final recovery = h.run.recover();
      await Future.wait([
        rebuild,
        recovery,
      ]).timeout(const Duration(seconds: 5));

      expect(h.service.stops, [true, false]);
      expect(calls, isNot(contains('service.start')));
      expect(calls.where((c) => c == 'core.startListener'), hasLength(1));
      expect(h.read(isStartProvider), isFalse);
    });

    test('a start asked for while a rebuild fails stays the last word: it '
        'runs, and a later crash of the core brings the tunnel back', () async {
      final h = await runningAutoRun();
      // The rebuild's start fails, the one asked for after it opens.
      h.core.listenerAnswers.addAll([false, true]);
      h.core.holdListeners = Completer();
      final held = h.core.holdListeners!;

      final rebuild = h.run.rebuild();
      while (!calls.contains('core.startListener')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      final manual = h.run.want(true);
      held.complete();
      await Future.wait([rebuild, manual]).timeout(const Duration(seconds: 5));
      expect(h.read(isStartProvider), isTrue);

      calls.clear();
      h.core.connected = false;
      h.service.runTime = null;
      await h.run.applyRunState(null);
      await h.run.recover().timeout(const Duration(seconds: 5));

      expect(calls, contains('service.start'));
      expect(h.read(isStartProvider), isTrue);
    });

    test('a rebuild whose own stop throws ends as a final stop all the '
        'same', () async {
      final h = await runningAutoRun();
      h.core.stopListenerThrows = TimeoutException('core silent');

      await expectLater(
        h.run.rebuild().timeout(const Duration(seconds: 5)),
        throwsA(isA<TimeoutException>()),
      );

      expect(h.service.stops, [false]);
      expect(h.read(isStartProvider), isFalse);
      expect(h.read(statusQueueProvider).wish?.on, isFalse);
    });

    test('a rebuild whose service start throws after the listeners opened '
        'closes them itself before the final stop', () async {
      final h = await runningAutoRun();
      h.service.startThrows = StateError('binder gone');

      await expectLater(
        h.run.rebuild().timeout(const Duration(seconds: 5)),
        throwsA(isA<StateError>()),
      );

      final opened = calls.lastIndexOf('core.startListener');
      final closed = calls.lastIndexOf('core.stopListener');
      expect(closed, greaterThan(opened));
      expect(closed, lessThan(calls.lastIndexOf('service.stop')));
      expect(h.service.stops, [true, false]);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a start whose service start throws after the listeners opened '
        'ends as a final stop too', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();
      h.service.startThrows = StateError('binder gone');

      await expectLater(
        h.run.want(true).timeout(const Duration(seconds: 5)),
        throwsA(isA<StateError>()),
      );

      final opened = calls.indexOf('core.startListener');
      final closed = calls.indexOf('core.stopListener');
      expect(closed, greaterThan(opened));
      expect(closed, lessThan(calls.lastIndexOf('service.stop')));
      expect(calls.where((c) => c == 'core.stopListener'), hasLength(1));
      expect(h.service.stops, [false]);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a final stop whose listeners\' stop throws still stops the service, '
        'and the start\'s own error is what is told', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();
      h.service.startThrows = StateError('binder gone');
      h.core.stopListenerThrows = TimeoutException('core silent');

      await expectLater(
        h.run.want(true).timeout(const Duration(seconds: 5)),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'binder gone'),
        ),
      );

      expect(h.service.stops, [false]);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a crash of the core while the final stop waits for Android is '
        'not a tunnel lost to bring back', () async {
      final h = await runningAutoRun();
      h.core.listenersStart = false;
      h.service.holdFinalStop = Completer();

      final rebuild = h.run.rebuild();
      while (!h.service.stops.contains(false)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      final lost = h.read(tunnelRunProvider.notifier).coreDied();
      h.service.holdFinalStop!.complete();
      await rebuild.timeout(const Duration(seconds: 5));

      expect(lost, isFalse);
      expect(h.read(tunnelRunProvider).lostToCrash, isFalse);
    });

    test('a rebuild whose start fails ends as a final stop: off at once, '
        'the service\'s recovery disarmed', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      await h.controller.launch();
      h.core.listenersStart = false;
      calls.clear();
      h.service.stops.clear();

      await h.run.rebuild().timeout(const Duration(seconds: 5));

      // No word from Android needed: off on screen now.
      expect(h.read(isStartProvider), isFalse);
      expect(h.read(runStateProvider).runningSince, isNull);
      // The rebuild's stop, then a final one.
      expect(h.service.stops, [true, false]);
      expect(h.read(tunnelRunProvider).lostToCrash, isFalse);
      // Its own stop, and the failed start's: none more.
      expect(calls.where((c) => c == 'core.stopListener'), hasLength(2));
    });
  });

  group('while the launch runs', () {
    test('a rebuild of a tunnel that was up runs after the launch, '
        'without holding it', () async {
      final h = harness();
      // The tile's tunnel runs already; the core connects slowly.
      h.service.runTime = DateTime.now();
      h.core.holdPreload = Completer();

      final launch = h.controller.launch();
      await Future<void>.delayed(Duration.zero);
      final rebuild = h.run.rebuild();
      h.core.holdPreload!.complete();
      await Future.wait([launch, rebuild]).timeout(const Duration(seconds: 5));

      expect(calls, [
        'core.preload',
        'apply 1',
        'core.startListener',
        'service.start',
        'core.stopListener',
        'service.stop',
        'core.startListener',
        'service.start',
      ]);
      expect(h.read(isStartProvider), isTrue);
    });

    test('Home\'s connect during an auto-run launch starts once', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );

      final launch = h.controller.launch();
      final connect = h.read(tunnelControlProvider).start();
      await Future.wait([launch, connect]);

      expect(calls.where((c) => c == 'service.start'), hasLength(1));
      expect(h.read(isStartProvider), isTrue);
    });

    test('a start the service asks for runs after it, not dropped', () async {
      final h = harness();

      final launch = h.controller.launch();
      final start = h.run.want(true, source: WishSource.service, request: 7);
      await Future.wait([launch, start]);

      expect(calls, [
        'core.preload',
        'apply 1',
        'core.startListener',
        'service.start',
      ]);
      expect(h.read(isStartProvider), isTrue);
    });

    // A cold start with auto-start on: the first network's rule hands over a
    // start, then the phone moves to a network whose rule keeps the VPN off.
    // The tunnel is down, so the service sends no stop.
    test('with the rules on, its auto-start does not override a network '
        'that keeps the VPN off', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.read(networkRulesSettingsProvider.notifier).setEnabled(true);
      final decisions = h.read(engineDecisionsProvider);
      void heard(int number, String decision) => decisions.heard(
        NetworkRulesPlugin.parseStatus({
          'decision': decision,
          'number': number,
          'profileId': 1,
        }),
      );
      heard(1, 'START');

      final launch = h.controller.launch();
      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: () => decisions.startStands(1, profileId: 1),
      );
      heard(2, 'STOP');
      await Future.wait([launch, start]);

      expect(calls, isNot(contains('service.start')));
      expect(h.read(isStartProvider), isFalse);
    });

    // A rule that turns the VPN on with no profile switch hands its start
    // over as the tile does (TileManager), numbered with its decision; it
    // waits for the launch while the phone moves to a network whose rule
    // keeps the VPN off.
    test('a network rule\'s plain start queued behind the launch goes once '
        'a later decision keeps the VPN off', () async {
      final h = harness();
      final decisions = h.read(engineDecisionsProvider);
      decisions.heard(
        NetworkRulesPlugin.parseStatus({'decision': 'START', 'number': 1}),
      );

      final launch = h.controller.launch();
      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: ruleStartGuard(decisions, 1),
      );
      decisions.heard(
        NetworkRulesPlugin.parseStatus({'decision': 'STOP', 'number': 2}),
      );
      // The service carries the stop out too, the tunnel off or not.
      final stop = h.run.want(false, source: WishSource.service, request: 8);
      await Future.wait([launch, start, stop]);

      expect(calls, ['core.preload', 'apply 1']);
      expect(h.read(isStartProvider), isFalse);
    });

    // Every stop the rules decide reaches the app, the tunnel off too.
    test(
      'a network rule\'s stop with nothing running changes nothing',
      () async {
        final h = harness();
        await h.controller.launch();
        calls.clear();

        await h.run.want(false, source: WishSource.service, request: 8);

        expect(calls, isEmpty);
        expect(h.service.stops, isEmpty);
        expect(h.read(isStartProvider), isFalse);
      },
    );

    test('a start not of a network rule has no guard', () {
      final h = harness();
      expect(ruleStartGuard(h.read(engineDecisionsProvider), null), isNull);
    });

    // The bridge reads Android's status while the launch runs: a decision
    // told only then is the one the auto-start follows.
    test('with the rules on, its auto-start waits for the rules\' status: a '
        'stop told meanwhile keeps the VPN off', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.read(networkRulesSettingsProvider.notifier).setEnabled(true);

      final launch = h.controller.launch();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      h
          .read(engineDecisionsProvider)
          .heard(
            NetworkRulesPlugin.parseStatus({'decision': 'STOP', 'number': 1}),
          );
      await launch.timeout(const Duration(seconds: 5));

      expect(calls, isNot(contains('service.start')));
      expect(h.read(isStartProvider), isFalse);
    });

    test('with the rules on and a status that leaves the VPN as it is, its '
        'auto-start goes ahead', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.read(networkRulesSettingsProvider.notifier).setEnabled(true);
      h
          .read(engineDecisionsProvider)
          .heard(
            NetworkRulesPlugin.parseStatus({'decision': 'LEAVE', 'number': 1}),
          );

      await h.controller.launch().timeout(const Duration(seconds: 5));

      expect(calls, contains('service.start'));
    });

    // After a force-stop the rules' service is not running yet and tells no
    // status within the wait: the VPN stays off, for the rules' first
    // decision to start it.
    test('with the rules on and no status told in time, its auto-start does '
        'not run', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.read(networkRulesSettingsProvider.notifier).setEnabled(true);
      h.read(engineDecisionsProvider).statusWait = const Duration(
        milliseconds: 100,
      );

      await h.controller.launch().timeout(const Duration(seconds: 5));

      expect(calls, isNot(contains('service.start')));
      expect(h.read(isStartProvider), isFalse);
    });

    test('with the rules on, a tunnel that runs already is the service\'s to '
        'stop, not the launch\'s', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.service.runTime = DateTime.now();
      h.read(networkRulesSettingsProvider.notifier).setEnabled(true);
      h
          .read(engineDecisionsProvider)
          .heard(
            NetworkRulesPlugin.parseStatus({'decision': 'STOP', 'number': 1}),
          );

      await h.controller.launch();

      expect(h.service.stops, isEmpty);
      expect(h.read(isStartProvider), isTrue);
    });

    test('a stop asked for before a rule\'s start that no longer stands at '
        'its turn stays the last word', () async {
      final h = harness();
      // The tile's tunnel runs.
      h.service.runTime = DateTime.now();
      var stands = true;

      final launch = h.controller.launch();
      final stop = h.run.want(false);
      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: () => stands,
      );
      stands = false;
      await Future.wait([launch, stop, start]);

      expect(calls, isNot(contains('service.start')));
      expect(calls, contains('service.stop'));
      expect(h.read(isStartProvider), isFalse);
    });

    // A network rule's start, carried by its profile switch, waits for the
    // launch; meanwhile the phone moves to a network whose rule keeps the
    // VPN off. The tunnel is down, so the service sends no stop: the start
    // is checked when its turn comes, not when it was asked for.
    test('a start the service asks for that no longer stands at its turn '
        'does not run', () async {
      final h = harness();
      var stands = true;

      final launch = h.controller.launch();
      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: () => stands,
      );
      stands = false;
      await Future.wait([launch, start]);

      expect(calls, ['core.preload', 'apply 1']);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a stop asked for is the last word over its auto-run: the profile '
        'is applied, nothing starts', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );

      final launch = h.controller.launch();
      final stop = h.run.want(false);
      await Future.wait([launch, stop]);

      expect(calls, ['core.preload', 'apply 1']);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a stop asked for is the last word over a tunnel that runs '
        'already', () async {
      final h = harness();
      // The tile's tunnel runs.
      h.service.runTime = DateTime.now();

      final launch = h.controller.launch();
      final stop = h.run.want(false);
      await Future.wait([launch, stop]);

      expect(calls, isNot(contains('service.start')));
      expect(calls, contains('service.stop'));
      expect(h.read(isStartProvider), isFalse);
    });

    test('of a start and a stop the service handed over meanwhile, only '
        'the last is carried out', () async {
      final h = harness();

      final launch = h.controller.launch();
      final start = h.run.want(true, source: WishSource.service, request: 3);
      final stop = h.run.want(false, source: WishSource.service, request: 4);
      await Future.wait([launch, start, stop]);

      expect(calls, ['core.preload', 'apply 1']);
      expect(h.read(isStartProvider), isFalse);
    });
  });

  group('a recovery from the service', () {
    Future<Harness> running() async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      return h;
    }

    // As the core's process dies with the tunnel: the crash, then the
    // service's word that the tunnel is down.
    Future<void> crash(Harness h) {
      h.read(tunnelRunProvider.notifier).coreDied();
      h.core.connected = false;
      h.service.runTime = null;
      return h.run.applyRunState(null);
    }

    test('queued behind a stop asked for brings nothing back', () async {
      final h = await running();
      h.service.holdFinalStop = Completer();
      calls.clear();

      final stop = h.run.want(false);
      while (!calls.contains('service.stop')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      // The core dies while the stop waits for Android.
      final recovery = h.run.recover();
      h.service.holdFinalStop!.complete();
      await Future.wait([stop, recovery]).timeout(const Duration(seconds: 5));

      expect(calls, isNot(contains('service.start')));
      expect(h.read(isStartProvider), isFalse);
    });

    test('before anything was asked for brings the tunnel back', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();

      await h.run.recover(request: 5).timeout(const Duration(seconds: 5));

      expect(calls, ['core.startListener', 'service.start']);
      expect(h.read(isStartProvider), isTrue);
    });

    test('after a stop and then a start brings the tunnel back', () async {
      final h = await running();
      await h.run.want(false);
      await h.run.want(true);
      await crash(h);
      calls.clear();

      await h.run.recover().timeout(const Duration(seconds: 5));

      // The new core is given the profile before anything goes up on it.
      expect(calls, [
        'core.shutdown',
        'core.preload',
        'apply 1',
        'core.startListener',
        'service.start',
      ]);
      expect(h.read(isStartProvider), isTrue);
    });

    test('after a start that did not run brings nothing back', () async {
      final h = harness();
      await h.controller.launch();
      h.core.listenersStart = false;
      await h.run.want(true);
      h.core.listenersStart = true;
      calls.clear();

      await h.run.recover().timeout(const Duration(seconds: 5));

      expect(calls, isEmpty);
      expect(h.read(isStartProvider), isFalse);
    });
  });

  group('a rule\'s start whose decision turns while it is under way', () {
    // Android restores the tunnel; a rule hands Dart a start meanwhile, and
    // the network then changes to one that leaves the VPN as it is.
    test(
      'during a restore of the service\'s own leaves the restore alone',
      () async {
        final h = harness();
        await h.controller.launch();
        h.service.nativeStarting = true;
        h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);
        final held = h.core.holdListeners = Completer();
        var stands = true;
        calls.clear();

        final start = h.run.want(
          true,
          source: WishSource.service,
          request: 7,
          stands: () => stands,
        );
        while (!calls.contains('core.startListener')) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        stands = false;
        held.complete();
        await start.timeout(const Duration(seconds: 5));

        expect(h.core.listening, isFalse);
        expect(h.service.stops, isEmpty);
        expect(h.service.consent(), isTrue);
      },
    );

    // The listeners take their time to close, and Android brings the
    // tunnel back meanwhile.
    test('closing what it opened does not hide a restore the service told '
        'of meanwhile', () async {
      final h = harness();
      await h.controller.launch();
      h.service.nativeStarting = true;
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);
      final listening = h.core.holdListeners = Completer();
      final closing = h.core.holdStopListener = Completer();
      var stands = true;
      calls.clear();

      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: () => stands,
      );
      while (!calls.contains('core.startListener')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      stands = false;
      listening.complete();
      while (!calls.contains('core.stopListener')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(h.service.consent(), isTrue);
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.none);
      await h.run.applyRunState(h.service.runTime);
      closing.complete();
      await start.timeout(const Duration(seconds: 5));

      expect(h.read(isStartProvider), isTrue);
    });

    test('a start the core did not come back for is not carried out: a later '
        'decision still takes it back', () async {
      final h = harness();
      await h.controller.launch();
      h.core.connected = false;
      h.core.preloadAnswer = 'gone';
      var stands = true;

      await h.run
          .want(
            true,
            source: WishSource.service,
            request: 7,
            stands: () => stands,
          )
          .timeout(const Duration(seconds: 5));
      stands = false;

      expect(h.read(statusQueueProvider).wish, isNull);
    });

    test('before the listeners go up: nothing goes up', () async {
      final h = harness();
      await h.controller.launch();
      // The core is gone: the start brings a new one first.
      h.core.connected = false;
      h.core.holdPreload = Completer();
      var stands = true;
      calls.clear();

      final start = h.run.want(
        true,
        source: WishSource.service,
        request: 7,
        stands: () => stands,
      );
      while (!calls.contains('core.preload')) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      stands = false;
      h.core.holdPreload!.complete();
      await start.timeout(const Duration(seconds: 5));

      expect(calls, isNot(contains('core.startListener')));
      expect(calls, isNot(contains('service.start')));
      expect(h.read(isStartProvider), isFalse);
    });

    test(
      'before the service starts: the listeners close, nothing shows',
      () async {
        final h = harness();
        await h.controller.launch();
        final held = h.core.holdListeners = Completer();
        var stands = true;
        calls.clear();

        final start = h.run.want(
          true,
          source: WishSource.service,
          request: 7,
          stands: () => stands,
        );
        while (!calls.contains('core.startListener')) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        stands = false;
        held.complete();
        await start.timeout(const Duration(seconds: 5));

        expect(calls, isNot(contains('service.start')));
        expect(h.core.listening, isFalse);
        expect(h.read(isStartProvider), isFalse);
        expect(h.read(runStateProvider).runningSince, isNull);
      },
    );
  });

  group('a start the service began itself, shown only by its phase', () {
    test('Home\'s cancel during its restore stops it at the service: a '
        'consent given later brings nothing up', () async {
      final h = harness();
      await h.controller.launch();
      h.service.nativeStarting = true;
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);
      calls.clear();

      await h.read(tunnelControlProvider).stop();

      expect(h.service.stops, [false]);
      expect(h.service.consent(), isFalse);
      expect(h.read(isStartProvider), isFalse);
    });

    // The app opens, auto-start off, while the service restores a tunnel
    // it began bringing back before Flutter connected.
    Future<Harness> openedDuringRestore() async {
      final h = harness();
      h.service.nativeStarting = true;
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);
      await h.controller.launch();
      return h;
    }

    test('opening the app with auto-start on whose profile the core refuses '
        'leaves its restore alone', () async {
      final h = harness(
        settings: const AppSettingProps(
          disclaimerAccepted: true,
          crashReports: false,
          usageStats: false,
          autoRun: true,
        ),
      );
      h.transactions.refuse[first.id] = 'bad rule';
      h.service.nativeStarting = true;
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.restoring);

      await h.controller.launch();

      expect(h.service.stops, isEmpty);
      expect(h.service.consent(), isTrue);
    });

    test('opening the app with no wish leaves its restore alone: it comes '
        'up, and Home shows it', () async {
      final h = await openedDuringRestore();

      expect(h.service.stops, isEmpty);
      // The restore completes.
      expect(h.service.consent(), isTrue);
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.none);
      await h.run.applyRunState(h.service.runTime);
      expect(h.read(isStartProvider), isTrue);
    });

    test('a cancel after the app opened still stops its restore', () async {
      final h = await openedDuringRestore();

      await h.read(tunnelControlProvider).stop();

      expect(h.service.stops, [false]);
      expect(h.service.consent(), isFalse);
    });

    test('a tile\'s stop while Android asks for consent stops it under the '
        'tile\'s request', () async {
      final h = harness();
      await h.controller.launch();
      h.service.nativeStarting = true;
      h.read(tunnelPhaseProvider.notifier).set(TunnelPhase.consent);

      await h.run.want(false, source: WishSource.service, request: 7);

      expect(h.service.stopRequests, [7]);
      expect(h.service.consent(), isFalse);
    });
  });

  group('after the launch', () {
    test('an apply leaves the port claim to the coordinator, and hears from '
        'it whether the port is taken', () async {
      final h = harness(vpn: const VpnProps(enable: false));
      h.transactions.portTaken = true;

      await h.controller.launch();

      expect(calls, contains('apply 1'));
      expect(claimRecords, isEmpty);
      expect(h.read(portTakenProvider), 7890);
    });

    test('an apply that tried no port leaves the port-taken warning as it '
        'was', () async {
      final h = harness(vpn: const VpnProps(enable: false));
      h.read(portTakenProvider.notifier).set(7890);
      h.transactions.portTaken = null;

      await h.controller.launch();

      expect(calls, contains('apply 1'));
      expect(h.read(portTakenProvider), 7890);
    });

    test('a start opens the listeners, then the service', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();

      await h.run.want(true);

      expect(calls, ['core.startListener', 'service.start']);
      expect(h.read(isStartProvider), isTrue);
    });

    test('a start of what runs already starts nothing again', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      calls.clear();

      await h.run.want(true);

      expect(calls, isEmpty);
      expect(h.read(isStartProvider), isTrue);
    });

    test('a stop with nothing running asks nothing of the core or the '
        'service', () async {
      final h = harness();
      await h.controller.launch();
      calls.clear();

      await h.run.want(false);

      expect(calls, isEmpty);
    });

    test('a rebuild queued before a stop leaves the stop the last word: the '
        'tunnel is not built again first', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      calls.clear();

      final rebuild = h.run.rebuild();
      final stop = h.run.want(false);
      await Future.wait([rebuild, stop]);

      expect(calls, ['core.stopListener', 'service.stop', 'core.resetTraffic']);
      expect(h.service.stops, [false]);
      expect(h.read(isStartProvider), isFalse);
    });

    test('a rebuild no longer due by its turn leaves the tunnel up', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      calls.clear();

      var announced = 0;
      await h.run.rebuild(stillDue: () => false, proceeding: () => announced++);

      expect(calls, isEmpty);
      expect(announced, 0);

      await h.run.rebuild(stillDue: () => true, proceeding: () => announced++);
      expect(announced, 1);
      expect(calls.first, 'core.stopListener');
      expect(h.read(isStartProvider), isTrue);
    });

    test('a stop closes the listeners and the service, then resets the '
        'traffic', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      calls.clear();

      await h.run.want(false);

      expect(calls, ['core.stopListener', 'service.stop', 'core.resetTraffic']);
      expect(h.read(isStartProvider), isFalse);
    });

    test('the app\'s requests take the tunnel once the service reports it '
        'up, and leave it with its stop', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      expect(h.read(ownRouteProvider).tunnel, isFalse, reason: 'not yet said');

      await h.run.applyRunState(h.service.runTime);
      expect(h.read(ownRouteProvider).tunnel, isTrue);

      await h.run.want(false);
      await h.run.applyRunState(h.service.runTime);
      expect(h.read(ownRouteProvider).tunnel, isFalse);
    });

    test(
      'a switch of profile applies the new one and keeps the tunnel',
      () async {
        final h = harness();
        await h.controller.launch();
        await h.run.want(true);
        calls.clear();

        final runs = await h.applier.switchProfile(second.id);

        expect(runs, isTrue);
        expect(calls, ['apply 2', 'core.closeAllConnections']);
        expect(h.read(currentProfileIdProvider), second.id);
        expect(h.read(appliedCoreProvider).profileId, second.id);
        expect(h.read(isStartProvider), isTrue);
      },
    );

    test('a refused profile goes back to the one that ran, the tunnel '
        'stays up', () async {
      final h = harness();
      await h.controller.launch();
      await h.run.want(true);
      h.transactions.refuse[second.id] = 'bad rule';
      calls.clear();

      final runs = await h.applier.switchProfile(second.id);

      expect(runs, isFalse);
      expect(calls, ['apply 2']);
      expect(h.read(currentProfileIdProvider), first.id);
      expect(h.read(appliedCoreProvider).profileId, first.id);
      final result = h.read(profileApplyResultProvider);
      expect(result?.profileId, second.id);
      expect(result?.failure, contains('bad rule'));
      expect(h.ui.notices, isEmpty);
      expect(h.read(isStartProvider), isTrue);
    });
  });
}
