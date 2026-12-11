import 'package:flint/providers/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late int ticks;

  setUp(() {
    container = ProviderContainer();
    ticks = 0;
  });

  void watch() => container.listen(runClockProvider, (_, _) => ticks++);

  Future<void> seconds(WidgetTester tester, double count) =>
      tester.binding.delayed(Duration(milliseconds: (count * 1000).round()));

  testWidgets('moves every second in the foreground', (tester) async {
    watch();
    await seconds(tester, 2.5);
    expect(ticks, 2);
    // Its timer must not outlive the test.
    container.dispose();
  });

  testWidgets('first read in the background, it waits for the foreground', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    watch();
    await seconds(tester, 3);
    expect(ticks, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(ticks, 1);
    await seconds(tester, 1.5);
    expect(ticks, 2);
    // Its timer must not outlive the test.
    container.dispose();
  });
}
