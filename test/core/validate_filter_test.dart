import 'dart:async';

import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

// A core that answers validateFilter with [reply], or not at all with null.
class _FilterCore extends CoreHandlerInterface {
  final String? reply;
  final calls = <(ActionMethod, Object?)>[];

  _FilterCore(this.reply);

  @override
  final Completer<dynamic> completer = Completer()..complete();

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    calls.add((method, data));
    return reply as T?;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a filter goes to the core as it is', () async {
    final core = _FilterCore('');
    expect(await core.validateFilter('HK`(?i)us'), '');
    expect(core.calls, [(ActionMethod.validateFilter, 'HK`(?i)us')]);
  });

  test('the core\'s reason comes back as the refusal', () async {
    expect(
      await _FilterCore('error parsing regexp').validateFilter('(HK'),
      'error parsing regexp',
    );
  });

  test('no reply is no verdict', () async {
    expect(await _FilterCore(null).validateFilter('HK'), coreNoReply);
  });
}
