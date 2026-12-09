import 'package:flint/core/interface.dart';
import 'package:flint/core/lib.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The core answers changeProxy with a string, not a bool.
  test('an empty success is a switch, a refusal keeps its words', () {
    expect(
      changeProxyOutcome(
        const ActionResult(method: ActionMethod.changeProxy, data: ''),
      ),
      '',
    );
    expect(
      changeProxyOutcome(
        const ActionResult(
          method: ActionMethod.changeProxy,
          data: 'proxy not found',
          code: ResultType.error,
        ),
      ),
      'proxy not found',
    );
    expect(changeProxyOutcome(null), coreNoReply);
  });

  test('a refusal sent with a success code is still a refusal', () {
    expect(
      changeProxyOutcome(
        const ActionResult(
          method: ActionMethod.changeProxy,
          data: 'proxy not found',
        ),
      ),
      'proxy not found',
    );
  });
}
