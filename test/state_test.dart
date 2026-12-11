import 'package:flint/common/constant.dart';
import 'package:flint/state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuildChannel.ofPackage', () {
    test('tells each Flint package its channel', () {
      expect(
        BuildChannel.ofPackage('io.github.oviron.flint'),
        BuildChannel.stable,
      );
      expect(
        BuildChannel.ofPackage('io.github.oviron.flint.canary'),
        BuildChannel.canary,
      );
      expect(
        BuildChannel.ofPackage('io.github.oviron.flint.dev'),
        BuildChannel.dev,
      );
    });

    test('takes any other package for dev', () {
      expect(BuildChannel.ofPackage('flint.test'), BuildChannel.dev);
    });
  });

  // The running package is set once per process, so one test reads it
  // before and after: two would depend on the order they run in.
  test('AppBuild.channel is stable before the package is known, then '
      'follows it', () {
    expect(AppBuild.channel, BuildChannel.stable);
    expect(AppBuild.isPre, isFalse);

    initRunningPackageName('io.github.oviron.flint.canary');
    expect(AppBuild.channel, BuildChannel.canary);
    expect(AppBuild.isPre, isTrue);
  });
}
