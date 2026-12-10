import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/applied_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

SetupState _setup(int profileId, {int updated = 0}) => SetupState(
  profileId: profileId,
  profileLastUpdateDate: updated,
  overwriteType: OverwriteType.standard,
  addedRules: const [],
  script: null,
  overrideDns: false,
  dns: defaultDns,
  dnsOverrideKeys: const {},
);

void main() {
  late ProviderContainer container;
  late List<AppliedCore> published;
  AppliedCoreNotifier core() => container.read(appliedCoreProvider.notifier);
  AppliedCore state() => container.read(appliedCoreProvider);

  setUp(() {
    container = ProviderContainer();
    published = [];
    container.listen(appliedCoreProvider, (_, next) => published.add(next));
  });
  tearDown(() => container.dispose());

  final config = {'mixed-port': 7890, 'allow-lan': true};

  void acceptA() => core().accepted(
    config,
    profileId: 3,
    port: 7890,
    lan: true,
    setupState: _setup(3),
  );

  test('nothing is applied at launch', () {
    expect(state().config, isNull);
    expect(state().profileId, isNull);
    expect(state().port, isNull);
    expect(state().lan, isNull);
    expect(state().setupState, isNull);
    expect(state().applying, isFalse);
  });

  test('an accepted apply is published whole, in one step', () {
    acceptA();
    expect(published, hasLength(1));
    expect(state().config, same(config));
    expect(state().profileId, 3);
    expect(state().port, 7890);
    expect(state().lan, isTrue);
    expect(state().setupState?.profileId, 3);
  });

  test('a refused apply leaves the accepted one whole, so the candidate '
      'still needs setting up', () {
    acceptA();
    final candidate = _setup(3, updated: 1);
    // Refused: nothing is published for it.
    expect(candidate.needSetup(state().setupState), isTrue);
    expect(state().config, same(config));
  });

  test('a hot change is published whole once its profile is known', () async {
    acceptA();
    published.clear();
    final appliedProfile = Completer<int?>();
    final update = core().tookUpdate(
      port: 7891,
      lan: false,
      appliedProfileId: () => appliedProfile.future,
      withChanges: (config) => {...config, 'mixed-port': 7891},
    );
    await pumpEventQueue();
    // While the profile is read, readers see the last value, not half of
    // the next one.
    expect(published, isEmpty);
    expect(state().port, 7890);

    appliedProfile.complete(3);
    final written = await update;
    expect(published, hasLength(1));
    expect(state().port, 7891);
    expect(state().lan, isFalse);
    expect(state().config?['mixed-port'], 7891);
    expect(written, same(state().config));
  });

  test('a hot change over a profile applied without the app forgets the '
      'config and keeps the port', () async {
    acceptA();
    published.clear();
    final written = await core().tookUpdate(
      port: 7891,
      lan: false,
      appliedProfileId: () async => 4,
      withChanges: (config) => config,
    );
    expect(written, isNull);
    expect(published, hasLength(1));
    expect(state().config, isNull);
    expect(state().port, 7891);
  });

  test('a hot change before any config moves the port only', () async {
    final written = await core().tookUpdate(
      port: 7891,
      lan: true,
      appliedProfileId: () async => fail('nothing to check'),
      withChanges: (config) => config,
    );
    expect(written, isNull);
    expect(state().port, 7891);
    expect(state().config, isNull);
  });

  test('a config forgotten leaves the port the core listens on', () {
    acceptA();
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
