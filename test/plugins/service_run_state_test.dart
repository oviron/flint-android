import 'package:flint/common/constant.dart';
import 'package:flint/plugins/service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingListener with ServiceListener {
  final runStates = <DateTime?>[];
  var runStateCalls = 0;

  @override
  void onRunStateChanged(DateTime? startTime) {
    runStates.add(startTime);
    runStateCalls++;
  }
}

const _channel = MethodChannel('$packageName/service');

Future<void> _push(Object? arguments) {
  return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        '$packageName/service',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('runState', arguments),
        ),
        (_) {},
      );
}

/// The service's word on the run state, settling the call numbered [request],
/// a start or ([start] false) a stop.
Future<void> _says(int runTime, {int? request, bool start = false}) =>
    _push({'runTime': runTime, 'request': request, 'start': start});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Service instance;
  late _RecordingListener listener;
  late List<MethodCall> sent;

  setUp(() {
    instance = Service();
    listener = _RecordingListener();
    instance.addListener(listener);
    sent = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          sent.add(call);
          return true;
        });
  });

  tearDown(() {
    instance.awaitStart(null);
    instance.removeListener(listener);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('a non-zero run time is decoded as the tunnel start time', () async {
    await _says(1700000000000);

    expect(
      listener.runStates.single,
      DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );
  });

  test('zero means stopped, not epoch', () async {
    await _says(0);

    expect(listener.runStates.single, isNull);
  });

  test('a missing payload is read as stopped rather than throwing', () async {
    await _push(null);

    expect(listener.runStates.single, isNull);
  });

  test('every push reaches the listener, including repeats', () async {
    await _says(1700000000000);
    await _says(0);
    await _says(1700000005000);

    expect(listener.runStateCalls, 3);
    expect(listener.runStates.map((e) => e != null), [true, false, true]);
  });

  test(
    'an unrelated inbound method does not fire the run-state listener',
    () async {
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            '$packageName/service',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('crash', 'boom'),
            ),
            (_) {},
          );

      expect(listener.runStateCalls, 0);
    },
  );

  test('the app numbers its own calls apart from the service\'s', () async {
    final first = instance.ownRequest();
    final second = instance.ownRequest();
    expect(first, isNegative);
    expect(second, isNot(first));

    await instance.stop(first);
    await instance.start(second);
    expect(sent.map((c) => c.method), ['stop', 'start']);
    expect(sent.first.arguments, {'request': first, 'rebuild': false});
    expect(sent.last.arguments, second);
  });

  test('a rebuild\'s stop says a start of the app\'s follows', () async {
    await instance.stop(9, rebuild: true);
    expect(sent.single.arguments, {'request': 9, 'rebuild': true});
  });

  group('a reconnect: the stop numbered 1, then the start numbered 2', () {
    setUp(() async {
      await instance.stop(1);
      instance.awaitStart(2);
    });

    test('the stop\'s down that comes after the start was asked for is '
        'late, and the start\'s up is heard', () async {
      await _says(0, request: 1);
      expect(listener.runStateCalls, 0);

      await _says(1700000000000, request: 2, start: true);
      expect(listener.runStates, [
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      ]);
    });

    test('the start failing is heard', () async {
      await _says(0, request: 2, start: true);
      expect(listener.runStates, [null]);
    });

    test('once the start is answered, a down is heard again', () async {
      await _says(1700000000000, request: 2, start: true);
      await _says(0, request: 1);
      expect(listener.runStates.last, isNull);
    });

    test('a down nobody asked for, the core dying, is heard', () async {
      await _says(0);
      expect(listener.runStates, [null]);
    });

    test('a stop asked for after the start ends the wait for it', () async {
      await instance.stop(3);
      await _says(0, request: 1);
      expect(listener.runStates, [null]);
    });

    test('a start dropped before it was sent ends the wait for it', () async {
      instance.awaitStart(null);
      await _says(0, request: 1);
      expect(listener.runStates, [null]);
    });
  });

  group('a rebuild: its stop and its start both numbered 9', () {
    setUp(() async {
      await instance.stop(9);
      instance.awaitStart(9);
    });

    test('the stop\'s down that comes after the start was asked for is '
        'not taken for the start\'s answer', () async {
      await _says(0, request: 9);
      expect(listener.runStateCalls, 0);

      // Still awaited: an earlier stop's late down is not heard either.
      await _says(0, request: 4);
      expect(listener.runStateCalls, 0);

      await _says(1700000000000, request: 9, start: true);
      expect(listener.runStates, [
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      ]);
    });

    test('the start failing is heard', () async {
      await _says(0, request: 9, start: true);
      expect(listener.runStates, [null]);
    });
  });
}
