import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/common/future.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_rule_presets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/screens/editor/routing/harness.dart';

const _rule = MatchRule(
  action: RuleAction.DOMAIN,
  value: 'a.example',
  dest: toBlock,
);

RoutingModel _first(RoutingModel m) =>
    m.copyWith(globalRules: [_rule, ...m.globalRules]);

void main() {
  late FakeEditorIo io;
  late ProviderContainer container;

  setUp(() {
    io = FakeEditorIo(sampleModel);
    container = ProviderContainer(
      overrides: [
        profileEditorIoProvider.overrideWithValue(io),
        profileQueueProvider.overrideWithValue(SerialQueue()),
      ],
    );
    addTearDown(container.dispose);
  });

  ProfileRouting routing() =>
      container.read(profileRoutingProvider(profileId).notifier);

  Future<RoutingModel> shown() =>
      container.read(profileRoutingProvider(profileId).future);

  test('an open file picker holds no other write or apply', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    io.picking = Completer<void>();
    io.replacement = (replaced: true, error: null);
    final replacing = routing().replaceFile(urlProfile());
    await pumpEventQueue();
    // A network-rule switch, say, gets the lane while the picker is open.
    var ran = false;
    await container.read(profileQueueProvider).run(() async => ran = true);
    expect(ran, isTrue);
    io.picking!.complete();
    expect((await replacing).replaced, isTrue);
  });

  test('a change applies to the file as it is now', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    // Someone else edited the profile since the screen read it.
    io.model = io.model.withAppRoute('org.other', toBlock);
    expect(await routing().apply((m) => _first(m)), isNull);
    expect(io.model.appRoute('org.other'), toBlock);
    expect(io.model.globalRules.first, _rule);
    expect((await shown()).globalRules.first, _rule);
  });

  test('a refused change is not kept', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    io.refuseNext = 'bad';
    expect(await routing().apply((m) => _first(m)), 'bad');
    expect(io.model.globalRules, sampleModel.globalRules);
    expect(
      container.read(profileRoutingProvider(profileId)).value!.globalRules,
      sampleModel.globalRules,
    );
  });

  test('changes run one after another', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    final a = routing().apply((m) => _first(m));
    final b = routing().apply((m) => m.withoutRule(null, m.ruleRef(null, 0)));
    expect(await a, isNull);
    expect(await b, isNull);
    expect(io.model.globalRules, sampleModel.globalRules);
    expect(io.writes, hasLength(2));
  });

  test('a null change writes nothing', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    expect(await routing().apply((_) => null), isNull);
    expect(io.writes, isEmpty);
  });

  test('the screen shows the rules as the file orders them', () async {
    io.yaml = 'rules: []\n';
    io.model = RoutingModel.fromYaml(io.yaml = sampleModel.patchOnto(io.yaml!));
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    final before = (await shown()).globalRules;
    await routing().apply((m) => m.withPreset(RulePreset.lanDirect).model);
    final after = container
        .read(profileRoutingProvider(profileId))
        .value!
        .globalRules;
    expect(after, hasLength(before.length + 1));
    expect(after, io.model.globalRules);
    expect(after.take(2), contains(RulePreset.lanDirect.rules.single));
  });

  group('undoing an edit', () {
    const file = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]} # the exit
rules:
  - DOMAIN,b.example,REJECT # mine
  - MATCH,VPN
''';

    RoutingModel? withoutFirst(RoutingModel m) => m.copyWith(
      globalRules: [
        for (final r in m.globalRules)
          if (r != _rule) r,
      ],
    );

    setUp(() {
      io.model = RoutingModel.fromYaml(io.yaml = file);
      container.listen(profileRoutingProvider(profileId), (_, _) {});
    });

    test('right after it gives the file back byte for byte', () async {
      await shown();
      final (:error, :written) = await routing().edit(_first);
      expect(error, isNull);
      expect(io.yaml, contains('DOMAIN,a.example,REJECT'));
      expect(await routing().undo(withoutFirst, written), isNull);
      expect(io.yaml, file);
      expect((await shown()).globalRules, io.model.globalRules);
    });

    test('after another edit keeps that edit', () async {
      await shown();
      final (:error, :written) = await routing().edit(_first);
      expect(error, isNull);
      await routing().apply((m) => m.withAppRoute('org.new', toBlock));
      expect(await routing().undo(withoutFirst, written), isNull);
      expect(io.model.appRoute('org.new'), toBlock);
      expect(io.model.globalRules, isNot(contains(_rule)));
      expect(io.yaml, contains('# mine'));
    });

    test('the core refuses keeps the edit', () async {
      await shown();
      final (:error, :written) = await routing().edit(_first);
      expect(error, isNull);
      final after = io.yaml;
      io.refuseNext = 'bad';
      expect(await routing().undo(withoutFirst, written), 'bad');
      expect(io.yaml, after);
    });
  });

  group('undoing a mode switch', () {
    const file = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]} # the exit
tun:
  stack: system
  # the apps
  include-package:
    - org.example.chat # mine
rules:
  - PROCESS-NAME,org.example.chat,VPN
  - MATCH,VPN
''';

    setUp(() {
      io.model = RoutingModel.fromYaml(io.yaml = file);
      container.listen(profileRoutingProvider(profileId), (_, _) {});
    });

    test('right after it gives the file back byte for byte', () async {
      await shown();
      final (:done, :error) = await routing().switchTunnelMode(TunnelMode.all);
      expect(error, isNull);
      expect(io.yaml, isNot(file));
      expect(await routing().undoTunnelMode(done!), isNull);
      expect(io.yaml, file);
      expect(io.stash, isNull);
    });

    test('after another edit keeps that edit', () async {
      await shown();
      final (:done, :error) = await routing().switchTunnelMode(TunnelMode.all);
      expect(error, isNull);
      await routing().apply((m) => _first(m));
      expect(await routing().undoTunnelMode(done!), isNull);
      expect(io.model.tunnelMode, TunnelMode.whitelist);
      expect(io.model.globalRules.first, _rule);
      expect(io.yaml, contains('# the exit'));
    });

    test('is not made once the mode was switched again', () async {
      await shown();
      final first = await routing().switchTunnelMode(TunnelMode.all);
      await routing().switchTunnelMode(TunnelMode.blacklist);
      final now = io.yaml;
      expect(await routing().undoTunnelMode(first.done!), isNull);
      expect(io.yaml, now);
    });
  });

  for (final modeFirst in [true, false]) {
    test('a mode switch ${modeFirst ? 'before' : 'after'} an app route '
        'loses neither', () async {
      container.listen(profileRoutingProvider(profileId), (_, _) {});
      await shown();
      final gate = Completer<void>();
      io.writeGate = gate.future;
      Future<String?> mode() async =>
          (await routing().switchTunnelMode(TunnelMode.all)).error;
      Future<String?> app() =>
          routing().apply((m) => m.withAppRoute('org.new', toBlock));
      final both = modeFirst ? [mode(), app()] : [app(), mode()];
      gate.complete();
      expect(await Future.wait(both), [null, null]);
      expect(io.model.tunnelMode, TunnelMode.all);
      expect(io.model.appRoute('org.new'), toBlock);
    });
  }

  test('an edit that is still waiting stays on the screen', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    final first = Completer<void>();
    io.writeGate = first.future;
    final a = routing().apply((m) => m.withAppRoute('org.a', toBlock));
    final b = routing().apply((m) => m.withAppRoute('org.b', toBlock));
    RoutingModel now() =>
        container.read(profileRoutingProvider(profileId)).value!;
    expect(now().appRoute('org.b'), toBlock);
    await pumpEventQueue();
    final second = Completer<void>();
    io.writeGate = second.future;
    first.complete();
    await a;
    expect(io.model.appAssignment('org.b'), isNull);
    expect(now().appRoute('org.b'), toBlock);
    second.complete();
    await b;
    expect(now().apps, io.model.apps);
  });

  test('an undo after the screen is closed still reaches the file', () async {
    final sub = container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    final closed = routing();
    sub.close();
    await container.pump();
    expect(
      await closed.apply((m) => m.withAppRoute('org.late', toBlock)),
      isNull,
    );
    expect(io.model.appRoute('org.late'), toBlock);
  });
}
