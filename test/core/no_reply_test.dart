import 'dart:async';

import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// A core that never answers a call.
class _SilentCore extends CoreHandlerInterface {
  @override
  final Completer<dynamic> completer = Completer()..complete();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('no reply to a check or a change of the config is no success', () async {
    final core = _SilentCore();
    expect(await core.validateConfig('/tmp/config.yaml'), coreNoReply);
    expect(
      await core.updateConfig(
        UpdateParams(
          tun: defaultClashConfig.tun,
          mixedPort: 7890,
          allowLan: false,
          findProcessMode: null,
          mode: Mode.rule,
          logLevel: LogLevel.info,
          ipv6: false,
          tcpConcurrent: false,
        ),
      ),
      coreNoReply,
    );
  });
}
