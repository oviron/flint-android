import 'package:flint/services/script_evaluator.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:flutter_test/flutter_test.dart';

// A runtime that answers every script with [answer] and keeps what it ran.
class _Runtime implements JavascriptRuntime {
  _Runtime(this.answer);

  final JsEvalResult Function(String code) answer;
  final ran = <String>[];
  var disposed = false;

  @override
  Future<JsEvalResult> evaluateAsync(String code, {String? sourceUrl}) async {
    ran.add(code);
    return answer(code);
  }

  @override
  void dispose() => disposed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  ScriptEvaluator evaluatorWith(_Runtime runtime) =>
      ScriptEvaluator(runtime: () => runtime);

  test('the config handed in is left as it was', () async {
    final runtime = _Runtime((_) => JsEvalResult('', {'mode': 'rule'}));
    final config = <String, dynamic>{'mode': 'global'};
    final built = await evaluatorWith(
      runtime,
    ).evaluate('function main(c) { return c; }', config);
    expect(built, {'mode': 'rule'});
    expect(config, {'mode': 'global'}, reason: 'not the caller\'s to change');
    // The script still sees the providers key a profile without one lacks.
    expect(runtime.ran.single, contains('"proxy-providers":{}'));
    expect(runtime.disposed, isTrue);
  });

  test('a script that throws is a ScriptError with its words', () async {
    final runtime = _Runtime(
      (_) =>
          JsEvalResult('ReferenceError: x is not defined', null, isError: true),
    );
    await expectLater(
      evaluatorWith(runtime).evaluate('main', {}),
      throwsA(
        isA<ScriptError>().having(
          (e) => e.toString(),
          'message',
          'ReferenceError: x is not defined',
        ),
      ),
    );
    expect(runtime.disposed, isTrue);
  });

  test('a main that returns no config is an error, not the config as it '
      'was', () async {
    for (final raw in [null, 'text', 7]) {
      final runtime = _Runtime((_) => JsEvalResult('$raw', raw));
      await expectLater(
        evaluatorWith(runtime).evaluate('function main(c) {}', {'a': 1}),
        throwsA(isA<ScriptError>()),
        reason: '$raw',
      );
    }
  });
}
