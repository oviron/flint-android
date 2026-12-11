import 'package:fake_async/fake_async.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the last call runs, once the calls stop', () {
    fakeAsync((time) {
      final runs = <int>[];
      final debouncer = Debouncer('test');
      for (var i = 0; i < 3; i++) {
        debouncer(() => runs.add(i));
        time.elapse(const Duration(milliseconds: 100));
      }
      expect(runs, isEmpty);
      time.elapse(const Duration(milliseconds: 600));
      expect(runs, [2]);
    });
  });

  test('what an action throws is logged, not left unhandled', () {
    final lines = <(String, LogLevel)>[];
    commonPrint.attach((text, level) => lines.add((text, level)));
    addTearDown(() => commonPrint.attach(null));
    fakeAsync((time) {
      Debouncer('saving')(() async => throw StateError('disk full'));
      time.elapse(const Duration(seconds: 1));
    });
    expect(lines.single.$1, startsWith('saving failed: Bad state: disk full'));
    expect(lines.single.$2, LogLevel.warning);
  });

  test('a cancelled call does not run', () {
    fakeAsync((time) {
      var ran = false;
      Debouncer('test')
        ..call(() => ran = true)
        ..cancel();
      time.elapse(const Duration(seconds: 1));
      expect(ran, isFalse);
    });
  });
}
