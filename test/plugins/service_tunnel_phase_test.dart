import 'package:flint/common/constant.dart';
import 'package:flint/plugins/service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Listener with ServiceListener {
  final phases = <TunnelPhase>[];

  @override
  void onTunnelPhaseChanged(TunnelPhase phase) => phases.add(phase);
}

Future<void> _push(Object? arguments) {
  return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        '$packageName/service',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('tunnelPhase', arguments),
        ),
        (_) {},
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Service instance;
  late _Listener listener;

  setUp(() {
    instance = Service();
    listener = _Listener();
    instance.addListener(listener);
  });

  tearDown(() => instance.removeListener(listener));

  test('the service names what the tunnel waits for', () async {
    await _push('consent');
    await _push('restoring');
    await _push('none');
    expect(listener.phases, [
      TunnelPhase.consent,
      TunnelPhase.restoring,
      TunnelPhase.none,
    ]);
  });

  test('an unknown or missing phase reads as waiting for nothing', () async {
    await _push('later');
    await _push(null);
    expect(listener.phases, [TunnelPhase.none, TunnelPhase.none]);
  });
}
