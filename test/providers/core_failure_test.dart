import 'package:flint/l10n/l10n.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a core process that went away is said in the person\'s words',
    () async {
      await AppLocalizations.load(const Locale('ru'));
      expect(
        coreFailureText('Service disconnected'),
        'Процесс ядра остановился',
      );
      expect(coreFailureText('bad config'), 'bad config');
    },
  );

  group('a core that died under a running tunnel', () {
    late ProviderContainer container;
    late List<String?> told;

    void phase(TunnelPhase p) =>
        container.read(tunnelPhaseProvider.notifier).set(p);
    CoreFailure failure() => container.read(coreFailureProvider.notifier);
    String? shown() => container.read(coreFailureProvider);

    // The steps run on the test's own clock.
    void run(String name, Future<void> Function(WidgetTester) body) =>
        testWidgets(name, (tester) async {
          container = ProviderContainer();
          addTearDown(container.dispose);
          told = [];
          container.listen(coreFailureProvider, (_, next) => told.add(next));
          await body(tester);
        });

    run('is not told of when the service brings it back', (tester) async {
      failure().report('gone', restorable: true);
      phase(TunnelPhase.restoring);
      await tester.pump(const Duration(seconds: 20));
      expect(shown(), isNull);
      // A first try to connect that fails is part of it.
      failure().report('not yet');
      expect(shown(), isNull);
      failure().clear();
      phase(TunnelPhase.none);
      await tester.pump(const Duration(minutes: 1));
      expect(told.nonNulls, isEmpty);
    });

    run('whichever of the two ends is heard of first', (tester) async {
      failure().report('gone', restorable: true);
      phase(TunnelPhase.restoring);
      phase(TunnelPhase.none);
      await tester.pump(const Duration(seconds: 1));
      failure().clear();
      await tester.pump(const Duration(minutes: 1));
      expect(told.nonNulls, isEmpty);
    });

    run('is told of once when the restore gives up', (tester) async {
      failure().report('gone', restorable: true);
      phase(TunnelPhase.restoring);
      await tester.pump(const Duration(seconds: 30));
      phase(TunnelPhase.none);
      await tester.pump(CoreFailure.settleTime);
      expect(shown(), 'gone');
      expect(told.nonNulls, ['gone']);
    });

    run('is told of when no restore begins', (tester) async {
      failure().report('gone', restorable: true);
      expect(shown(), isNull);
      await tester.pump(CoreFailure.settleTime);
      expect(told.nonNulls, ['gone']);
    });

    run('leaves the card again when a restore begins late', (tester) async {
      failure().report('gone', restorable: true);
      await tester.pump(CoreFailure.settleTime);
      phase(TunnelPhase.restoring);
      expect(shown(), isNull);
      phase(TunnelPhase.none);
      await tester.pump(CoreFailure.settleTime);
      expect(shown(), 'gone');
    });

    run('is held while a restore asks for consent', (tester) async {
      failure().report('gone', restorable: true);
      phase(TunnelPhase.restoring);
      phase(TunnelPhase.consent);
      await tester.pump(const Duration(minutes: 1));
      expect(shown(), isNull);
      phase(TunnelPhase.none);
      await tester.pump(CoreFailure.settleTime);
      expect(shown(), 'gone');
    });

    run('a core that fails with no tunnel is told of at once, every time', (
      tester,
    ) async {
      failure().report('bad');
      failure().report('bad');
      expect(told, ['bad', 'bad']);
    });
  });

  test('«Перезапустить» brings back the tunnel that was on', () {
    expect(restartStartsTunnel(asked: null, lostToCrash: true), isTrue);
    // A refused consent or a stop left nothing to bring back.
    expect(restartStartsTunnel(asked: null, lostToCrash: false), isFalse);
    // A version swap says itself whether the tunnel ran.
    expect(restartStartsTunnel(asked: false, lostToCrash: true), isFalse);
    expect(restartStartsTunnel(asked: true, lostToCrash: false), isTrue);
  });
}
