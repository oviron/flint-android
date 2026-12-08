import 'package:flint/enum/enum.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/screens/editor/a/harness.dart';

const _rule = MatchRule(
  action: RuleAction.DOMAIN,
  value: 'a.example',
  dest: toBlock,
);

void main() {
  late FakeEditorIo io;
  late ProviderContainer container;

  setUp(() {
    io = FakeEditorIo(sampleModel);
    container = ProviderContainer(
      overrides: [profileEditorIoProvider.overrideWithValue(io)],
    );
    addTearDown(container.dispose);
  });

  ProfileRouting routing() =>
      container.read(profileRoutingProvider(profileId).notifier);

  Future<RoutingModel> shown() =>
      container.read(profileRoutingProvider(profileId).future);

  test('a change applies to the file as it is now', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    // Someone else edited the profile since the screen read it.
    io.model = io.model.withAppRoute('org.other', toBlock);
    expect(await routing().apply((m) => m.withRuleAt(null, 0, _rule)), isNull);
    expect(io.model.appRoute('org.other'), toBlock);
    expect(io.model.globalRules.first, _rule);
    expect((await shown()).globalRules.first, _rule);
  });

  test('a refused change is not kept', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    io.refuseNext = 'bad';
    expect(await routing().apply((m) => m.withRuleAt(null, 0, _rule)), 'bad');
    expect(io.model.globalRules, sampleModel.globalRules);
    expect(
      container.read(profileRoutingProvider(profileId)).value!.globalRules,
      sampleModel.globalRules,
    );
  });

  test('changes run one after another', () async {
    container.listen(profileRoutingProvider(profileId), (_, _) {});
    await shown();
    final a = routing().apply((m) => m.withRuleAt(null, 0, _rule));
    final b = routing().apply((m) => m.withoutRule(null, _rule));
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
}
