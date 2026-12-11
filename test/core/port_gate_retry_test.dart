import 'package:fake_async/fake_async.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Asks at each of [answers] in turn, noting when.
  ({List<Duration> asked, bool? usable}) run(List<bool> answers) {
    final asked = <Duration>[];
    bool? usable;
    fakeAsync((async) {
      var i = 0;
      untilFree(() async {
        asked.add(async.elapsed);
        return answers[i++];
      }).then((v) => usable = v);
      async.elapse(const Duration(seconds: 5));
    });
    return (asked: asked, usable: usable);
  }

  test('a port let go a moment later is seen on a later try', () {
    final (:asked, :usable) = run([false, false, true]);
    expect(usable, isTrue);
    expect(asked, const [
      Duration.zero,
      Duration(milliseconds: 400),
      Duration(milliseconds: 800),
    ]);
  });

  test('a port held throughout is given up after four tries', () {
    final (:asked, :usable) = run([false, false, false, false, true]);
    expect(usable, isFalse);
    expect(asked, hasLength(4));
    expect(asked.last, const Duration(milliseconds: 1200));
  });
}
