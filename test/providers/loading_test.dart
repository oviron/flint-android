import 'package:fake_async/fake_async.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tag = LoadingTag.proxies;

  // [script] by the fake clock, with what shows loading.
  void run(
    void Function(FakeAsync async, Loading loading, bool Function() shown)
    script,
  ) {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      script(
        async,
        container.read(loadingProvider(tag).notifier),
        () => container.read(loadingProvider(tag)),
      );
    });
  }

  test('a short load still shows for a second', () {
    run((async, loading, shown) {
      loading.start();
      async.elapse(const Duration(milliseconds: 300));
      loading.stop();
      expect(shown(), isTrue);
      async.elapse(const Duration(milliseconds: 699));
      expect(shown(), isTrue);
      async.elapse(const Duration(milliseconds: 1));
      expect(shown(), isFalse);
    });
  });

  test('a load longer than a second ends at once', () {
    run((async, loading, shown) {
      loading.start();
      async.elapse(const Duration(milliseconds: 1200));
      loading.stop();
      expect(shown(), isFalse);
    });
  });

  test('a load started again counts its second from then', () {
    run((async, loading, shown) {
      loading.start();
      async.elapse(const Duration(milliseconds: 300));
      loading.stop();
      async.elapse(const Duration(milliseconds: 200));
      loading.start();
      async.elapse(const Duration(milliseconds: 600));
      expect(shown(), isTrue, reason: 'the first second ran out, not this');
      loading.stop();
      async.elapse(const Duration(milliseconds: 399));
      expect(shown(), isTrue);
      async.elapse(const Duration(milliseconds: 1));
      expect(shown(), isFalse);
    });
  });
}
