import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/routing/apps_page.dart';
import 'package:flint/ui/screens/editor/routing/common.dart';
import 'package:flint/ui/screens/editor/routing/rule_list.dart';
import 'package:flint/ui/screens/editor/profile/common.dart';
import 'package:flint/ui/screens/editor/profile/profile_edit_repo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../profile/fakes.dart' show FakeProfileEditRepo;
import 'harness.dart';

// Rule 1 is a safety rule, 2 and 3 are apps, 4..63 are the chain, 64 MATCH.
final _file = [
  'proxy-groups:',
  '  - {name: PROXY, type: select, proxies: [DIRECT]}',
  'sub-rules:',
  for (var i = 0; i < 30; i++) '  scenario-$i: ["MATCH,PROXY"]',
  'rules:',
  '  - IP-CIDR,192.168.0.0/16,DIRECT',
  '  - PROCESS-NAME,org.example.chat,PROXY',
  '  - SUB-RULE,(PROCESS-NAME,org.example.claude),scenario-1',
  for (var i = 4; i < 64; i++) '  - DOMAIN-SUFFIX,site$i.example,DIRECT',
  '  - MATCH,PROXY',
  '',
].join('\n');

Future<void> _open(WidgetTester tester, {int? rule, String? scenario}) async {
  final io = FakeEditorIo(RoutingModel.fromYaml(_file), apps: sampleApps)
    ..yaml = _file;
  await pumpEditor(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => IskraRoutes.openRulesEditor(
          context,
          profileId,
          rule: rule,
          scenario: scenario,
        ),
        child: const Text('open'),
      ),
    ),
    io: io,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

// The texts of the rows pointed out now.
List<String> _lit(WidgetTester tester) => [
  for (final e in find.byType(Spotlight).evaluate())
    if ((e.widget as Spotlight).on)
      tester
          .widget<IskraRow>(
            find.descendant(
              of: find.byWidget(e.widget),
              matching: find.byType(IskraRow),
            ),
          )
          .title
          .replaceAll('​', ''),
];

void main() {
  test('a line of the file is found where the editor shows it', () {
    expect(rulePlaceOf(_file, 1), const ChainPlace(0));
    expect(rulePlaceOf(_file, 2), const AppPlace('org.example.chat'));
    expect(rulePlaceOf(_file, 3), const AppPlace('org.example.claude'));
    expect(rulePlaceOf(_file, 4), const ChainPlace(1));
    expect(rulePlaceOf(_file, 63), const ChainPlace(60));
    expect(rulePlaceOf(_file, 64), isA<FallbackPlace>());
    expect(rulePlaceOf(_file, 0), isNull);
    expect(rulePlaceOf(_file, 65), isNull);
  });

  testWidgets('the editor scrolls to a rule and points it out for a while', (
    tester,
  ) async {
    await _open(tester, rule: 58);
    expect(_lit(tester), ['site58.example']);
    final row = find.byWidgetPredicate((w) => w is Spotlight && w.on);
    expect(row.hitTestable(), findsOneWidget);

    await tester.pump(Spotlight.duration);
    await tester.pumpAndSettle();
    expect(_lit(tester), isEmpty);
  });

  testWidgets('the last rule and the first are found too', (tester) async {
    for (final (rule, title) in [
      (63, 'site63.example'),
      (1, '192.168.0.0/16'),
    ]) {
      await _open(tester, rule: rule);
      expect(_lit(tester), [title]);
      final row = find.byWidgetPredicate((w) => w is Spotlight && w.on);
      expect(row.hitTestable(), findsOneWidget);
    }
  });

  testWidgets('a MATCH points out «Всё остальное»', (tester) async {
    await _open(tester, rule: 64);
    bool focused() =>
        tester.widget<FallbackDock>(find.byType(FallbackDock)).focused;
    expect(focused(), isTrue);
    await tester.pump(Spotlight.duration);
    await tester.pumpAndSettle();
    expect(focused(), isFalse);
  });

  testWidgets('an app route opens the apps at that app', (tester) async {
    await _open(tester, rule: 3);
    expect(find.byType(AppsRoutingPage), findsOneWidget);
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('ChatGPT'), findsNothing);
  });

  testWidgets('a scenario is pointed out in its segment', (tester) async {
    await _open(tester, scenario: 'scenario-25');
    expect(_lit(tester), ['scenario-25']);
    expect(find.text('scenario-25').hitTestable(), findsOneWidget);
    await tester.pump(Spotlight.duration);
    await tester.pumpAndSettle();
    expect(_lit(tester), isEmpty);
  });

  testWidgets('«Показать» on a blocked deletion lands on the rule', (
    tester,
  ) async {
    // Rule 58 of the file, far down the list, sends to the group VIDEO.
    final file = _file
        .replaceFirst(
          '  - {name: PROXY',
          '  - {name: VIDEO, type: select, proxies: [DIRECT]}\n  - {name: PROXY',
        )
        .replaceFirst('site58.example,DIRECT', 'site58.example,VIDEO');
    final repo = FakeProfileEditRepo(file);
    final io = FakeEditorIo(RoutingModel.fromYaml(file), apps: sampleApps)
      ..yaml = file;
    await pumpEditor(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => deleteFromProfile(
              context,
              repo,
              profileId,
              name: 'VIDEO',
              group: true,
            ),
            child: const Text('delete'),
          ),
        ),
      ),
      io: io,
      overrides: [profileEditRepoProvider.overrideWithValue(repo)],
    );
    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();
    expect(repo.writes, 0);
    await tester.tap(find.text('Показать'));
    await tester.pumpAndSettle();
    expect(_lit(tester), ['site58.example']);
    final row = find.byWidgetPredicate((w) => w is Spotlight && w.on);
    expect(row.hitTestable(), findsOneWidget);
  });

  testWidgets('a rule that is gone just opens the rules', (tester) async {
    await _open(tester, rule: 99);
    expect(find.text('Правила'), findsWidgets);
    expect(_lit(tester), isEmpty);
  });
}
