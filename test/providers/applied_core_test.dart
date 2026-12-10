import 'package:flint/providers/applied_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  AppliedCoreNotifier core() => container.read(appliedCoreProvider.notifier);
  AppliedCore state() => container.read(appliedCoreProvider);

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  final config = {'mixed-port': 7890, 'allow-lan': true};

  test('nothing is applied at launch', () {
    expect(state().config, isNull);
    expect(state().profileId, isNull);
    expect(state().port, isNull);
    expect(state().lan, isNull);
    expect(state().applying, isFalse);
  });

  test('a config the core took sets what it listens on with it', () {
    core().took(config, profileId: 3, port: 7890, lan: true);
    expect(state().config, same(config));
    expect(state().profileId, 3);
    expect(state().port, 7890);
    expect(state().lan, isTrue);
  });

  test('an update moves the port and keeps the config', () {
    core().took(config, profileId: 3, port: 7890, lan: true);
    core().listened(port: 7891, lan: false);
    expect(state().port, 7891);
    expect(state().lan, isFalse);
    expect(state().config, same(config));
    expect(state().profileId, 3);
  });

  test('hot changes replace the config of the same profile', () {
    core().took(config, profileId: 3, port: 7890, lan: true);
    final next = {...config, 'mode': 'global'};
    core().changed(next);
    expect(state().config, same(next));
    expect(state().profileId, 3);
  });

  test('a config forgotten leaves the port the core listens on', () {
    core().took(config, profileId: 3, port: 7890, lan: true);
    core().forget();
    expect(state().config, isNull);
    expect(state().port, 7890);
    expect(state().lan, isTrue);
  });

  test('applying holds while the apply runs, also when it fails', () async {
    final seen = <bool>[];
    await core().whileApplying(() async => seen.add(state().applying));
    expect(seen, [true]);
    expect(state().applying, isFalse);

    await expectLater(
      core().whileApplying<void>(() async => throw StateError('refused')),
      throwsStateError,
    );
    expect(state().applying, isFalse);
  });
}
