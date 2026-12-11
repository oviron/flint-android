import 'package:flint/telemetry/providers.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTelemetry extends Telemetry {
  _FakeTelemetry() : super.forTest();

  final sent = <List<String>>[];
  var discarded = false;

  @override
  Future<List<PendingCrash>> pendingCrashes() async => [
    PendingCrash(
      id: 'c1',
      process: 'main',
      kind: 'dart',
      time: DateTime(2026),
      summary: 'boom',
    ),
  ];

  @override
  Future<int> sendPendingCrashes(List<String> ids) async {
    sent.add(ids);
    return ids.length;
  }

  @override
  Future<void> discardPendingCrashes() async => discarded = true;

  @override
  Future<bool> available() async => true;
}

void main() {
  late _FakeTelemetry fake;
  late ProviderContainer container;

  setUp(() {
    fake = _FakeTelemetry();
    container = ProviderContainer(
      overrides: [telemetryProvider.overrideWithValue(fake)],
    );
  });
  tearDown(() => container.dispose());

  test('the home card reads, sends and drops through the provider', () async {
    final shown = await container.read(pendingCrashesProvider.future);
    expect(shown.map((c) => c.id), ['c1']);

    final notifier = container.read(pendingCrashesProvider.notifier);
    expect(await notifier.send(), 1);
    expect(fake.sent, [
      ['c1'],
    ]);

    await container.read(pendingCrashesProvider.future);
    await notifier.discard();
    expect(fake.discarded, isTrue);
  });

  test('whether this build reports comes from the provider', () async {
    expect(await container.read(telemetryAvailableProvider.future), isTrue);
  });
}
