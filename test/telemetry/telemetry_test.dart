import 'dart:convert';

import 'package:flint/common/constant.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('$packageName/telemetry');
  late List<MethodCall> calls;
  late bool enabled;
  // The native consent file, and whether a write to it fails.
  late Map<Object?, Object?> held;
  late bool writeFails;

  setUp(() {
    calls = [];
    enabled = true;
    held = {'crashes': null, 'stats': null};
    writeFails = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            // No DSN: Sentry is not started from a test.
            'releaseInfo' => {'enabled': enabled, 'release': 'r', 'dsn': ''},
            'pendingCrashes' => [
              {
                'id': 'a',
                'process': 'remote',
                'kind': 'java',
                'time': 1000,
                'summary': 's',
              },
            ],
            'queueState' => {'crashCached': 2, 'statsQueued': 3},
            'applyConsent' when writeFails => throw PlatformException(
              code: 'IllegalStateException',
            ),
            'applyConsent' => held = Map.of(call.arguments as Map),
            'consent' => held,
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Iterable<String> methods() => calls.map((c) => c.method);

  test('nothing is tracked before consent', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: null, stats: null);
    t.track('app_open');
    await pumpEventQueue();
    expect(methods(), isNot(contains('track')));
    expect(calls.firstWhere((c) => c.method == 'applyConsent').arguments, {
      'crashes': null,
      'stats': null,
    });
  });

  test('at launch the native answer is followed, not overwritten', () async {
    // Statistics were turned off natively; settings a process did not save
    // in time still say on.
    held = {'crashes': false, 'stats': false};
    final t = Telemetry.forTest();
    final adopted = await t.adopt();
    expect(adopted, (crashes: false, stats: false));
    expect(methods(), isNot(contains('applyConsent')));
    t.track('app_open');
    await pumpEventQueue();
    expect(methods(), isNot(contains('track')));
  });

  test('with statistics allowed, events go with their labels only', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: false, stats: true);
    t.track('vpn_start', {'result': 'ok', 'protocol': null});
    await pumpEventQueue();
    final track = calls.singleWhere((c) => c.method == 'track');
    expect(track.arguments, {
      'name': 'vpn_start',
      'props': {'result': 'ok'},
    });
  });

  test('revoking statistics stops tracking at once', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: false, stats: true);
    await t.apply(crashes: false, stats: false);
    t.track('app_open');
    await pumpEventQueue();
    expect(methods(), isNot(contains('track')));
  });

  test('an answer the native side could not write is not followed', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: false, stats: true);
    writeFails = true;
    final kept = await t.apply(crashes: false, stats: false);
    expect(kept, (crashes: false, stats: true));
    t.track('app_open');
    await pumpEventQueue();
    // Statistics stay on where the file says so: Dart goes by it too.
    expect(methods(), contains('track'));
  });

  test('a reset takes the answer back natively', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: true, stats: true);
    await t.revoke();
    expect(held, {'crashes': null, 'stats': null});
    expect(methods(), contains('discardPendingCrashes'));

    await t.apply(crashes: true, stats: true);
    writeFails = true;
    await expectLater(t.revoke(), throwsStateError);
  });

  test('a build that is not ours asks nothing and sends nothing', () async {
    enabled = false;
    final t = Telemetry.forTest();
    await t.apply(crashes: true, stats: true);
    t.track('app_open');
    await pumpEventQueue();
    expect(methods(), ['releaseInfo']);
    expect(await t.pendingCrashes(), isEmpty);
  });

  test('pending crashes and the queue are read from the native side', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: false, stats: false);
    final crashes = await t.pendingCrashes();
    expect(crashes.single.process, 'remote');
    expect(crashes.single.time.millisecondsSinceEpoch, 1000);
    await t.sendPendingCrashes(['a']);
    expect(calls.last.arguments, {
      'ids': ['a'],
    });
    expect((await t.queueState()).total, 5);
  });

  test('a report is cleaned before it leaves Dart', () async {
    final t = Telemetry.forTest();
    await t.apply(crashes: false, stats: false);
    await t.sendReport('fails on 203.0.113.7', log: 'vless://x@h.example:1');
    final report = calls.singleWhere((c) => c.method == 'sendReport');
    expect(report.arguments, {'message': 'fails on <ip>', 'log': '<url>'});
  });

  test('a cleaned event names neither the person nor the phone', () {
    final event = SentryEvent(
      user: SentryUser(id: 'install-1234'),
      serverName: 'host',
      message: SentryMessage('dial tcp 203.0.113.7:443'),
      exceptions: [SentryException(type: 'E', value: 'vless://a@b.example:1')],
      breadcrumbs: [
        Breadcrumb(type: 'http', message: 'GET https://x.example'),
        Breadcrumb(message: 'to 198.51.100.4', data: {'k': 'v'}),
      ],
    );
    event.contexts.device = SentryDevice.fromJson({
      'id': 'install-1234',
      'model': 'Pixel 9',
      'manufacturer': 'Google',
      'boot_time': '2026-12-10T00:00:00Z',
    });
    event.contexts.app = SentryApp.fromJson({
      'app_name': 'Flint',
      'device_app_hash': 'hash',
      'app_start_time': '2026-12-10T00:00:00Z',
    });
    event.contexts['gpu'] = {'name': 'x'};
    final json = cleanEvent(event).toJson();
    final text = jsonEncode(json);
    expect(text, isNot(contains('install-1234')));
    expect(text, isNot(contains('device_app_hash')));
    expect(text, isNot(contains('boot_time')));
    expect(text, isNot(contains('203.0.113.7')));
    expect(text, isNot(contains('b.example')));
    expect(text, isNot(contains('198.51.100.4')));
    expect(json['user'], isNull);
    expect(json['server_name'], isNull);
    expect((json['contexts'] as Map).keys, isNot(contains('gpu')));
    expect(json['contexts']['device']['model'], 'Pixel 9');
    expect(json['breadcrumbs'], hasLength(1));
  });
}
