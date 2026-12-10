import 'package:flint/manager/vpn_manager.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's stop and start, as the reconnect asks for them.
class _Rebuild implements TunnelRebuild {
  final calls = <(String, int?)>[];

  @override
  Future<void> stop({int? request}) async => calls.add(('stop', request));

  @override
  Future<void> start({int? request}) async => calls.add(('start', request));

  @override
  void notice({required bool recreate}) {}
}

// A new tunnel the app sets up after a change the running one cannot take:
// the stop and the start of a rule's switch echo the switch's number.
void main() {
  late ProviderContainer container;
  late _Rebuild rebuild;

  setUp(() {
    container = ProviderContainer();
    rebuild = _Rebuild();
  });

  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: VpnManager(rebuild: rebuild, child: const SizedBox()),
    ),
  );

  Future<void> running(WidgetTester tester) async {
    container.read(runStateProvider.notifier).report(DateTime.now());
    await tester.pump();
  }

  testWidgets('a rule\'s switch that needs other apps rebuilds under its '
      'number', (tester) async {
    await pump(tester);
    await running(tester);

    container.read(vpnReestablishSignalProvider.notifier).bump(request: 9);
    await tester.pump(const Duration(seconds: 3));

    expect(rebuild.calls, [('stop', 9), ('start', 9)]);
  });

  testWidgets('a change of the person\'s after it within the wait makes the '
      'rebuild theirs', (tester) async {
    await pump(tester);
    await running(tester);

    container.read(vpnReestablishSignalProvider.notifier).bump(request: 9);
    await tester.pump(const Duration(seconds: 1));
    container.read(vpnReestablishSignalProvider.notifier).bump();
    await tester.pump(const Duration(seconds: 3));

    expect(rebuild.calls, [('stop', null), ('start', null)]);
  });
}
