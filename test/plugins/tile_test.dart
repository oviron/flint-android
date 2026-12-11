import 'package:flint/common/constant.dart';
import 'package:flint/plugins/tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Listener with TileListener {
  final starts = <(bool, int?)>[];
  final decisions = <int?>[];
  final stops = <int?>[];

  @override
  void onStart({bool restoring = false, int? request, int? decision}) {
    starts.add((restoring, request));
    decisions.add(decision);
  }

  @override
  void onStop({int? request}) => stops.add(request);
}

Future<void> _push(String method, Object? arguments) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          '$packageName/tile',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a start from the service says whether it is a restore, and its '
      'number', () async {
    final listener = _Listener();
    Tile.instance.addListener(listener);
    addTearDown(() => Tile.instance.removeListener(listener));
    await _push('start', {'restoring': true, 'request': 3});
    await _push('start', {'restoring': false, 'request': 4});
    expect(listener.starts, [(true, 3), (false, 4)]);
  });

  // A network rule's start without a profile switch: its decision's number,
  // for the guard that drops it once a later decision does not want it.
  test('a network rule\'s start carries its decision\'s number', () async {
    final listener = _Listener();
    Tile.instance.addListener(listener);
    addTearDown(() => Tile.instance.removeListener(listener));
    await _push('start', {'restoring': false, 'request': 3, 'decision': 9});
    await _push('start', {'restoring': false, 'request': 4, 'decision': null});
    expect(listener.decisions, [9, null]);
  });

  test('a stop from the service carries its number', () async {
    final listener = _Listener();
    Tile.instance.addListener(listener);
    addTearDown(() => Tile.instance.removeListener(listener));
    await _push('stop', 5);
    expect(listener.stops, [5]);
  });

  test('a restore starts without «Запуск VPN…»', () {
    for (final isStart in [false, true]) {
      for (final coreReady in [false, true]) {
        expect(
          showsStartTip(
            isStart: isStart,
            coreReady: coreReady,
            restoring: true,
          ),
          isFalse,
        );
        expect(
          showsStartTip(
            isStart: isStart,
            coreReady: coreReady,
            restoring: false,
          ),
          !isStart || !coreReady,
        );
      }
    }
  });
}
