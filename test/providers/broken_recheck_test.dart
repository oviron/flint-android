import 'package:fake_async/fake_async.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
  );

  const broken = NetworkDetectionState(
    isLoading: false,
    ipInfo: IpInfo(ip: '203.0.113.9', countryCode: 'RU'),
    route: CheckRoute.tunnelBroken,
  );

  test('a tunnel that passes nothing is checked again now and then', () {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final detection = container.read(networkDetectionProvider.notifier);
      expect(detection.recheckDue, isFalse);
      detection.value = broken;
      expect(detection.recheckDue, isTrue);
      // The quiet check keeps what is shown until its own answer comes.
      async.elapse(NetworkDetection.brokenRecheckEvery);
      expect(container.read(networkDetectionProvider), broken);
    });
  });

  test('an answer that passes, or a new check, ends the rechecks', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final detection = container.read(networkDetectionProvider.notifier);
    detection.value = broken;
    detection.value = broken.copyWith(route: CheckRoute.viaCore);
    expect(detection.recheckDue, isFalse);
    detection.value = broken;
    detection.recheck();
    expect(detection.recheckDue, isFalse);
  });

  test('no rechecks while the app is in the background', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final detection = container.read(networkDetectionProvider.notifier);
    detection.value = broken;
    expect(detection.recheckDue, isTrue);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(detection.recheckDue, isFalse);
    // Back in front with the tunnel still broken: the rechecks go on.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(detection.recheckDue, isTrue);
  });

  test('the rechecks follow the lifecycle the app is told, binding or '
      'not', () {
    final container = ProviderContainer(
      overrides: [appLifecycleProvider.overrideWith(_Lifecycle.new)],
    );
    addTearDown(container.dispose);
    final detection = container.read(networkDetectionProvider.notifier);
    detection.value = broken;
    expect(detection.recheckDue, isFalse, reason: 'in the background');
    (container.read(appLifecycleProvider.notifier) as _Lifecycle).move(
      AppLifecycleState.resumed,
    );
    expect(detection.recheckDue, isTrue);
  });
}

// A lifecycle the test moves by hand.
class _Lifecycle extends AppLifecycle {
  @override
  AppLifecycleState? build() => AppLifecycleState.paused;

  void move(AppLifecycleState next) => state = next;
}
