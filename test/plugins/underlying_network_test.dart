import 'dart:async';

import 'package:flint/common/constant.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('$packageName/app');

Future<void> _push(String id) => TestDefaultBinaryMessengerBinding
    .instance
    .defaultBinaryMessenger
    .handlePlatformMessage(
      '$packageName/app',
      const StandardMethodCodec().encodeMethodCall(
        MethodCall(AppMethod.underlyingNetwork, id),
      ),
      (_) {},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('the network told before anyone listened is asked for', () async {
    final answer = Completer<String>();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      expect(call.method, AppMethod.getUnderlyingNetwork);
      return answer.future;
    });
    final heard = <String>[];
    App().listenUnderlyingNetwork(heard.add);
    answer.complete('100');
    await Future<void>.delayed(Duration.zero);
    await _push('101');
    expect(heard, ['100', '101']);
  });

  test('a change told before the answer is newer than it', () async {
    final answer = Completer<String>();
    messenger.setMockMethodCallHandler(_channel, (_) => answer.future);
    final heard = <String>[];
    App().listenUnderlyingNetwork(heard.add);
    await _push('101');
    answer.complete('100');
    await Future<void>.delayed(Duration.zero);
    expect(heard, ['101']);
  });

  test('a listener that stopped hears nothing more', () async {
    messenger.setMockMethodCallHandler(_channel, (_) async => null);
    final heard = <String>[];
    final stop = App().listenUnderlyingNetwork(heard.add);
    await _push('101');
    stop();
    await _push('102');
    expect(heard, ['101']);
  });
}
