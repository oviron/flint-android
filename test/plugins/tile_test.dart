import 'package:flint/common/constant.dart';
import 'package:flint/plugins/tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Listener with TileListener {
  final starts = <bool>[];

  @override
  void onStart({bool restoring = false}) => starts.add(restoring);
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

  test('a start from the service says whether it is a restore', () async {
    final listener = _Listener();
    Tile.instance.addListener(listener);
    addTearDown(() => Tile.instance.removeListener(listener));
    await _push('start', true);
    await _push('start', false);
    // As an older service sends it.
    await _push('start', null);
    expect(listener.starts, [true, false, false]);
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
