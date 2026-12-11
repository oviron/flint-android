import 'package:flint/common/constant.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('$packageName/app');

class _NoClaim implements CorePortStore {
  @override
  Future<Set<int>> owned() async => const {};

  @override
  Future<void> record(Set<int> ports) async {}
}

// The port is checked on the Android side (PortCalls.kt, LocalPort), where a
// start without the app checks it too.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final asked = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) =>
      messenger.setMockMethodCallHandler(_channel, (call) async {
        asked.add(call);
        return reply(call);
      });

  setUp(() {
    asked.clear();
    corePort = _NoClaim();
    portProbe = AppPortProbe(App());
  });
  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('a start asks Android whether the port is free and answers', () async {
    answer((_) => true);
    final (:result, :taken, :lost) = await throughPortGate(
      const PortUse(7891, lan: true, bindAddress: '192.0.2.10', verify: true),
      call: (_) async => true,
      ok: (started) => started,
    );
    expect(result, isTrue);
    expect(taken, isFalse);
    expect(lost, isFalse);
    expect(
      [for (final c in asked) c.method],
      [AppMethod.portUsable, AppMethod.portAnswers],
    );
    for (final call in asked) {
      expect(call.arguments, {
        'port': 7891,
        'lan': true,
        'bindAddress': '192.0.2.10',
      });
    }
  });

  test('a call hears the claim it leaves should it go through', () async {
    Future<Set<int>?> heard(PortUse use) async {
      Set<int>? ifRan = {-1};
      await throughPortGate(
        use,
        call: (ports) async => ifRan = ports,
        ok: (_) => false,
      );
      return ifRan;
    }

    answer((_) => true);
    expect(await heard(const PortUse(7891)), {7891});
    // Handed to the core for the next start of its listeners: the claim stays.
    expect(await heard(const PortUse(7891, moves: false)), isNull);
    answer((_) => false);
    expect(await heard(const PortUse(7891)), <int>{});
  });

  test('a port Android finds taken refuses "Port only"', () async {
    answer((_) => false);
    var called = false;
    final (:result, :taken, lost: _) = await throughPortGate(
      const PortUse(7891, refuse: true),
      call: (_) async => called = true,
      ok: (started) => started,
    );
    expect(result, isNull);
    expect(taken, isTrue);
    expect(called, isFalse);
  });

  test('with the VPN a taken port goes on, and is not ours', () async {
    answer((_) => false);
    final (:result, :taken, lost: _) = await throughPortGate(
      const PortUse(7891),
      call: (_) async => true,
      ok: (started) => started,
    );
    expect(result, isTrue);
    expect(taken, isTrue);
  });

  test('a core that does not answer on the port loses it', () async {
    answer((call) => call.method == AppMethod.portUsable);
    final (:result, taken: _, :lost) = await throughPortGate(
      const PortUse(7891, refuse: true, verify: true),
      call: (_) async => true,
      ok: (started) => started,
    );
    expect(result, isNull);
    expect(lost, isTrue);
  });

  test('a call that goes on with the port taken asks for one try', () async {
    answer((_) => false);
    await throughPortGate(
      const PortUse(7891),
      call: (_) async => true,
      ok: (started) => started,
      tries: 1,
    );
    expect(asked.single.arguments, {
      'port': 7891,
      'lan': false,
      'bindAddress': '*',
      'tries': 1,
    });
  });

  test('a check that fails refuses nothing', () async {
    messenger.setMockMethodCallHandler(
      _channel,
      (_) async => throw PlatformException(code: 'gone'),
    );
    expect(await portUsable(7891), isTrue);
    expect(await coreAnswers(const PortUse(7891)), isTrue);
  });
}
