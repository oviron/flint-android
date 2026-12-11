import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/servers/providers_page.dart';
import 'package:flint/ui/screens/servers/servers_view.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/servers/servers_search.dart';
import 'package:flint/ui/shell/shell.dart';
import 'package:flint/ui/shell/tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import 'servers_fixtures.dart';
import '../../finders.dart';

MemberRow _member(WidgetTester tester, String name) => tester.widget<MemberRow>(
  find.byWidgetPredicate((w) => w is MemberRow && w.name == name),
);

Finder _memberFinder(String name) =>
    find.byWidgetPredicate((w) => w is MemberRow && w.name == name);

// Every head is built; one below the fold is still read for its state.
AccordionGroup _head(WidgetTester tester, String name) =>
    tester.widget<AccordionGroup>(
      find.byWidgetPredicate(
        (w) => w is AccordionGroup && w.name == name,
        skipOffstage: false,
      ),
    );

Future<void> _openGroup(WidgetTester tester, String summary) async {
  await tester.tap(find.text(summary));
  await tester.pumpAndSettle();
}

void main() {
  late FakeServersActions actions;

  setUp(() => actions = FakeServersActions());

  testWidgets('the top group starts open and every group shows its pick', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);

    expect(find.text('Servers'), findsOneWidget);
    expect(_head(tester, 'VPN').expanded, isTrue);
    expect(_head(tester, 'VPN').typeLabel, 'Manual');
    expect(_head(tester, 'VPN').choice, 'auto');
    expect(_head(tester, 'VPN').now, 'qde-xhttp-2053');
    expect(_head(tester, 'own').summary, '3 nodes');
    expect(_head(tester, 'auto').typeLabel, 'Fallback');
    expect(_head(tester, 'qde').typeLabel, 'Auto');
    expect(_head(tester, 'qde').choice, 'qde-xhttp-2053');
    expect(_head(tester, 'qde').now, isNull, reason: 'collapsed');
    // Only the open group lists its members.
    expect(_memberFinder('udp'), findsOneWidget);
    expect(_memberFinder('qde-xhttp'), findsNothing);
    expect(_member(tester, 'auto').selected, isTrue);
    expect(_member(tester, 'auto').note, '→ qde → qde-xhttp-2053');
    expect(_member(tester, 'udp').radio, isTrue);
    // The route strip follows the picks down to the node.
    final strip = tester.widget<RouteStrip>(find.byType(RouteStrip));
    expect(strip.links.map((l) => l.label), [
      'VPN',
      'auto',
      'qde',
      'qde-xhttp-2053',
    ]);
    expect(find.text('Test latency · VPN'), findsOneWidget);
  });

  for (final (width, scale) in const [
    (360.0, 1.0),
    (363.0, 1.0),
    (411.0, 1.0),
    (360.0, 2.0),
  ]) {
    testWidgets('no chip is cut by the buttons at $width dp, text x$scale', (
      tester,
    ) async {
      await pumpServers(
        tester,
        const ServersView(),
        actions: actions,
        size: Size(width, 844),
        textScale: scale,
      );
      final buttons = [
        for (final tip in const [
          'Show the selected node',
          'Collapse all groups',
        ])
          tester.getRect(
            find.byWidgetPredicate(
              (w) => w is IskraIconButton && w.tooltip == tip,
            ),
          ),
      ];
      expect(find.byType(IskraChip), findsNWidgets(2));
      for (final chip in find.byType(IskraChip).evaluate()) {
        final rect = tester.getRect(find.byWidget(chip.widget));
        expect(rect.right, lessThanOrEqualTo(width));
        for (final button in buttons) {
          expect(rect.overlaps(button), isFalse, reason: '$rect under $button');
        }
      }
    });
  }

  testWidgets('one group is open at a time and collapse closes it', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);

    await _openGroup(tester, '→ qde-xhttp-2053');
    expect(_head(tester, 'qde').expanded, isTrue);
    expect(_head(tester, 'VPN').expanded, isFalse);
    expect(_memberFinder('qde-xhttp'), findsOneWidget);
    expect(_memberFinder('udp'), findsNothing);
    expect(find.text('Test latency · qde'), findsOneWidget);

    await tester.tap(findTooltip('Collapse all groups'));
    await tester.pumpAndSettle();
    expect(_head(tester, 'qde').expanded, isFalse);
    expect(find.byType(MemberRow), findsNothing);
    expect(find.text('Test latency'), findsOneWidget);
    expect(actions.calls, ['open qde', 'open ']);
  });

  testWidgets('the open group is kept with the profile', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      profile: const Profile(
        id: 1,
        autoUpdateDuration: Duration(hours: 1),
        currentGroupName: 'ru',
      ),
    );
    expect(_head(tester, 'ru').expanded, isTrue);
    expect(_head(tester, 'VPN').expanded, isFalse);
  });

  testWidgets('a tap chooses in a manual group', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(find.text('udp').first);
    await tester.pump();
    expect(actions.calls, ['select VPN udp']);
  });

  testWidgets('an auto group pins with the button and has no tap to choose', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await _openGroup(tester, '→ qde-xhttp-2053');

    expect(_member(tester, 'qde-xhttp').onTap, isNull);
    expect(_member(tester, 'qde-xhttp').radio, isFalse);
    expect(_member(tester, 'qde-xhttp-2053').selected, isTrue);
    await tester.tap(
      find.descendant(
        of: _memberFinder('qde-xhttp'),
        matching: findTooltip('Pin qde-xhttp'),
      ),
    );
    await tester.pump();
    expect(actions.calls.last, 'select qde qde-xhttp');
  });

  testWidgets('a pin the group has not taken up names both nodes', (
    tester,
  ) async {
    // mihomo skips a pinned node until it passes a health check, so the pin
    // and the node carrying the traffic can differ.
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      selectedMap: const {'auto': 'ru'},
    );
    expect(_head(tester, 'auto').summary, 'pinned ru · going via qde');

    await _openGroup(tester, 'pinned ru · going via qde');
    expect(find.text('Pinned ru'), findsOneWidget);
    expect(find.text('now via qde → qde-xhttp-2053'), findsOneWidget);
    expect(_member(tester, 'ru').pinned, isTrue);
    expect(_member(tester, 'qde').badge, isNotNull);
    expect(_member(tester, 'qde').selected, isFalse);

    await tester.tap(find.text('Back to auto'));
    await tester.pump();
    expect(actions.calls.last, 'select auto ru');
  });

  testWidgets('a pin the group took up is named alone', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      selectedMap: const {'qde': 'qde-xhttp-2053'},
    );
    expect(_head(tester, 'qde').summary, 'pinned qde-xhttp-2053');
    await _openGroup(tester, 'pinned qde-xhttp-2053');
    expect(find.text('Pinned qde-xhttp-2053'), findsOneWidget);
    expect(find.textContaining('now via'), findsNothing);
  });

  testWidgets('latency has four states and a tap tests one node', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      delays: const {
        qdeUrl: {'qde-xhttp-2053': 142, 'qde-xhttp': -1, 'qde-up': 0},
      },
    );
    // The spinner of a running test never settles.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -120));
    await tester.pump();
    await tester.tap(find.text('→ qde-xhttp-2053'));
    await tester.pump(const Duration(seconds: 1));

    expect(
      _member(tester, 'qde-xhttp-2053').latency,
      const IskraLatency.ms(142),
    );
    expect(_member(tester, 'qde-xhttp').latency, const IskraLatency.timeout());
    expect(_member(tester, 'qde-up').latency, const IskraLatency.measuring());
    expect(_member(tester, 'qde-xhttp-2053').onLatencyTap, isNotNull);

    _member(tester, 'qde-xhttp').onLatencyTap!();
    expect(actions.calls.last, 'testNode qde-xhttp $qdeUrl');
  });

  testWidgets('an untested node shows a dash', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    expect(_member(tester, 'udp').latency, const IskraLatency.untested());
    expect(_head(tester, 'udp').latency, isNull);
  });

  testWidgets('a group shows its nested node as measured', (tester) async {
    // The core stores a nested group's node under the url of the group that
    // picked it; reading the outer group's url would show nothing.
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      delays: const {
        qdeUrl: {'qde-xhttp-2053': 120},
      },
    );
    expect(_head(tester, 'VPN').latency, const IskraLatency.ms(120));
    expect(_member(tester, 'auto').latency, const IskraLatency.ms(120));

    _head(tester, 'VPN').onLatencyTap!();
    await tester.pump();
    expect(actions.calls.last, 'testGroups VPN');
  });

  testWidgets('the button tests the open group, its menu all groups', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);

    await tester.tap(find.text('Test latency · VPN'));
    await tester.pumpAndSettle();
    expect(actions.calls.last, 'testGroups VPN');

    await tester.tap(
      find.descendant(
        of: find.byType(IskraFab),
        matching: find.byWidgetPredicate(
          (w) => w is IskraIcon && w.icon == IskraIcons.chevronDown,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All groups'));
    await tester.pumpAndSettle();
    expect(actions.calls.last, 'testGroups VPN,own,auto,qde,ru,udp');
  });

  testWidgets('the mode chip changes the routing mode', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(find.text('By rules'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Everything via proxy'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['mode global']);
  });

  testWidgets('the sort menu changes the order', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(findTooltip('Sort: as in profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latency'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['sort delay']);
  });

  testWidgets('the group jump and the route strip open a group', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('udp').last);
    await tester.pumpAndSettle();
    expect(_head(tester, 'udp').expanded, isTrue);

    // The node at the end opens the group that picked it.
    await tester.tap(
      find.descendant(
        of: find.byType(RouteStrip),
        matching: find.text('qde-xhttp-2053'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_head(tester, 'qde').expanded, isTrue);
    expect(actions.calls, ['open udp', 'open qde']);
  });

  testWidgets('a nested group opens from its chevron', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(findTooltip('Open group auto'));
    await tester.pumpAndSettle();
    expect(_head(tester, 'auto').expanded, isTrue);
  });

  testWidgets('a screen reader gets the search and its controls one by one', (
    tester,
  ) async {
    await pumpServers(tester, asTab(const ServersView()), actions: actions);
    expect(pressables()['Search'], const Size(48, 48));
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'xhttp');
    await tester.pumpAndSettle();
    expect(pressables()['Close search'], const Size(48, 48));
    // The field's border is drawn over it, so Clear is 48 tall as well.
    expect(pressables()['Clear'], const Size(48, 48));
  });

  testWidgets('only nodes are counted as nodes', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: const [
        ...fixtureGroups,
        Group(
          hidden: false,
          name: 'mixed',
          type: GroupType.Fallback,
          all: [
            Proxy(name: 'DIRECT', type: 'Direct'),
            Proxy(name: 'auto', type: 'Fallback'),
            Proxy(name: 'own-a', type: 'Vless'),
            Proxy(name: 'REJECT', type: 'Reject'),
          ],
        ),
      ],
    );
    expect(_head(tester, 'mixed').summary, '1 node');
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    // A node of two groups is one node.
    await tester.enterText(find.byType(EditableText), 'own-a');
    await tester.pumpAndSettle();
    expect(find.text('1 node in 2 groups'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'DIRECT');
    await tester.pumpAndSettle();
    expect(find.textContaining(' node'), findsNothing);
    expect(_memberFinder('DIRECT'), findsOneWidget);
  });

  testWidgets('search finds nodes in every group and pins from there', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'XHTTP');
    await tester.pumpAndSettle();

    expect(find.text('3 nodes in 2 groups'), findsOneWidget);
    expect(find.text('now qde-xhttp-2053'), findsOneWidget);
    expect(find.text('now ru-xhttp'), findsOneWidget);
    expect(_member(tester, 'ru-xhttp').highlight, 'XHTTP');
    expect(find.byType(IskraFab), findsNothing);

    await tester.tap(
      find.descendant(
        of: _memberFinder('ru-xhttp'),
        matching: findTooltip('Pin ru-xhttp'),
      ),
    );
    await tester.pump();
    expect(actions.calls.last, 'select ru ru-xhttp');

    await tester.enterText(find.byType(EditableText), 'nope');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);

    await tester.tap(findTooltip('Close search'));
    await tester.pumpAndSettle();
    expect(find.text('Servers'), findsOneWidget);
  });

  testWidgets('without proxies the mode is shown, not an empty list', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      mode: Mode.direct,
    );
    expect(find.text('No proxy'), findsWidgets);
    // Said by the mode alone, so it claims nothing about the tunnel.
    expect(find.textContaining('without servers'), findsOneWidget);
    expect(find.byType(AccordionGroup), findsNothing);
    expect(find.text('Groups'), findsNothing);
  });

  testWidgets('no groups says where they come from', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: const [],
    );
    expect(find.text('No servers yet'), findsOneWidget);
    expect(find.byType(RouteStrip), findsNothing);
  });

  testWidgets('a profile without servers is not told to add a profile', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: const [],
      profile: const Profile(id: 1, autoUpdateDuration: Duration(hours: 1)),
    );
    expect(find.text('No servers in this profile'), findsOneWidget);
    expect(find.text('No servers yet'), findsNothing);
  });

  testWidgets('says nothing of a profile until the core answers', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: const [],
      profile: const Profile(id: 1, autoUpdateDuration: Duration(hours: 1)),
      groupsRead: false,
    );
    expect(find.text('No servers in this profile'), findsNothing);
    expect(find.text('No servers yet'), findsNothing);
  });

  testWidgets('hidden groups with servers are not «no servers»', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: [for (final g in fixtureGroups) g.copyWith(hidden: true)],
      profile: const Profile(id: 1, autoUpdateDuration: Duration(hours: 1)),
    );
    expect(find.text('No visible groups'), findsOneWidget);
    expect(find.text('No servers in this profile'), findsNothing);
  });

  testWidgets('the header opens the providers', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    await tester.tap(findTooltip('Providers'));
    await tester.pumpAndSettle();
    expect(find.byType(ProvidersPage), findsOneWidget);
  });

  // The tabs' pages around Servers are placeholders.
  Future<List<String>> pumpShell(WidgetTester tester) async {
    final leaves = <String>[];
    await pumpServers(
      tester,
      AppShell(
        tabs: [
          for (final tab in shellTabs)
            ShellTab(
              page: tab.page,
              icon: tab.icon,
              title: tab.title,
              keep: tab.keep,
              builder: tab.page == PageLabel.proxies
                  ? (_) => const ServersView(
                      key: GlobalObjectKey(PageLabel.proxies),
                    )
                  : (_) => Text('page:${tab.page.name}'),
            ),
        ],
        onLeave: () async => leaves.add('left'),
      ),
      actions: actions,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(IskraNavBar),
        matching: find.text('Servers'),
      ),
    );
    await tester.pumpAndSettle();
    return leaves;
  }

  testWidgets('the first back closes the search, the second leaves', (
    tester,
  ) async {
    final leaves = await pumpShell(tester);
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    expect(leaves, isEmpty);
    // Pressed again before the next frame: it leaves all the same.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ServersSearchBar), findsNothing);
    expect(leaves, ['left']);
  });

  testWidgets('back leaves at once after the search closes by its button', (
    tester,
  ) async {
    final leaves = await pumpShell(tester);
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.tap(findTooltip('Close search'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(leaves, ['left']);
  });

  testWidgets('TalkBack can press the controls', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpServers(tester, const ServersView(), actions: actions);

    bool tappable(Finder finder) => tester
        .getSemantics(finder)
        .getSemanticsData()
        .hasAction(SemanticsAction.tap);
    expect(tappable(find.bySemanticsLabel('Search')), isTrue);
    expect(tappable(find.bySemanticsLabel('Test all groups')), isTrue);
    expect(
      tappable(find.bySemanticsLabel('Latency not measured').first),
      isTrue,
    );

    final mode = find.bySemanticsLabel('Routing mode: By rules');
    expect(tappable(mode), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Routing mode: By rules'));
    await tester.pumpAndSettle();
    expect(find.text('Everything via proxy'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('→ qde-xhttp-2053'));
    await tester.pumpAndSettle();
    // Each pin names its node, as the screen reader says it.
    expect(findTooltip('Pin qde-xhttp'), findsOneWidget);
    expect(findTooltip('Pin qde-up'), findsOneWidget);
    expect(
      tappable(find.bySemanticsLabel(RegExp('Pin qde-xhttp')).first),
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets('everything via proxy routes from GLOBAL', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      mode: Mode.global,
      groups: [
        ...fixtureGroups,
        const Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          now: 'ru',
          hidden: false,
          all: [Proxy(name: 'ru', type: 'URLTest')],
        ),
      ],
    );
    final strip = tester.widget<RouteStrip>(find.byType(RouteStrip));
    expect(strip.links.map((l) => l.label), ['GLOBAL', 'ru', 'ru-xhttp']);
  });

  // Rows grow with the text, so a far node cannot be found by a fixed row
  // height.
  List<Group> farNode({required bool onRoute}) => [
    Group(
      name: 'VPN',
      type: GroupType.Selector,
      now: onRoute ? 'big' : 'DIRECT',
      hidden: false,
      all: const [
        Proxy(name: 'big', type: 'URLTest'),
        Proxy(name: 'DIRECT', type: 'Direct'),
      ],
    ),
    Group(
      name: 'big',
      type: GroupType.URLTest,
      now: 'n180',
      hidden: false,
      all: [for (var i = 0; i < 200; i++) Proxy(name: 'n$i', type: 'Vless')],
    ),
  ];

  void expectOnScreen(WidgetTester tester, String node) {
    final row = tester.getRect(_memberFinder(node));
    expect(row.top, greaterThanOrEqualTo(0));
    expect(row.bottom, lessThanOrEqualTo(844));
  }

  testWidgets('the node in the strip opens its group at that node', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: farNode(onRoute: true),
      textScale: 2,
    );
    await tester.tap(
      find.descendant(of: find.byType(RouteStrip), matching: find.text('n180')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AccordionGroup>(
            find.byWidgetPredicate(
              (w) => w is AccordionGroup && w.name == 'big',
              skipOffstage: false,
            ),
          )
          .expanded,
      isTrue,
    );
    expectOnScreen(tester, 'n180');
  });

  testWidgets('a far node is reached when the rows above differ in height', (
    tester,
  ) async {
    // Every third row has no type, so no second line: the rows built first
    // give a height estimate that the rows above the node do not keep to.
    final groups = farNode(onRoute: true);
    groups[1] = groups[1].copyWith(
      all: [
        for (var i = 0; i < 200; i++)
          Proxy(name: 'n$i', type: i % 3 == 0 ? '' : 'Vless'),
      ],
    );
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: groups,
      textScale: 2,
    );
    await tester.tap(
      find.descendant(of: find.byType(RouteStrip), matching: find.text('n180')),
    );
    await tester.pumpAndSettle();
    expectOnScreen(tester, 'n180');
    // Exactly where the jump puts a node, not near it.
    final row = tester.renderObject<RenderBox>(_memberFinder('n180'));
    final viewport = RenderAbstractViewport.of(row);
    final position = Scrollable.of(
      tester.element(_memberFinder('n180')),
    ).position;
    expect(
      viewport.getOffsetToReveal(row, 0.3).offset,
      moreOrLessEquals(position.pixels, epsilon: 0.5),
    );
  });

  testWidgets('a jump whose node is gone shows its group instead', (
    tester,
  ) async {
    final groups = [
      ...farNode(onRoute: true),
      for (var i = 0; i < 30; i++)
        Group(
          name: 'g$i',
          type: GroupType.Selector,
          hidden: false,
          all: const [Proxy(name: 'DIRECT', type: 'Direct')],
        ),
    ];
    // «big» goes last, far below the screen.
    groups.add(groups.removeAt(1));
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: groups,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ServersView)),
    );
    await tester.tap(
      find.descendant(of: find.byType(RouteStrip), matching: find.text('n180')),
    );
    // The node leaves the group before the jump's frame.
    container.read(groupsProvider.notifier).value = [
      for (final group in groups)
        group.name == 'big'
            ? group.copyWith(
                all: [
                  for (final proxy in group.all)
                    if (proxy.name != 'n180') proxy,
                ],
              )
            : group,
    ];
    await tester.pumpAndSettle();
    final head = tester.getRect(
      find.byWidgetPredicate((w) => w is AccordionGroup && w.name == 'big'),
    );
    expect(head.top, greaterThanOrEqualTo(0));
    expect(head.bottom, lessThanOrEqualTo(844));
  });

  testWidgets('any open group shows its selected node on request', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: farNode(onRoute: false),
      textScale: 2,
      profile: const Profile(
        id: 1,
        autoUpdateDuration: Duration(hours: 1),
        currentGroupName: 'big',
      ),
    );
    expect(_memberFinder('n180'), findsNothing);
    await tester.tap(findTooltip('Show the selected node'));
    await tester.pumpAndSettle();
    expectOnScreen(tester, 'n180');
  });

  testWidgets('nothing to show when the open group picked nothing', (
    tester,
  ) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      profile: const Profile(
        id: 1,
        autoUpdateDuration: Duration(hours: 1),
        currentGroupName: 'own',
      ),
    );
    final button = tester.widget<IskraIconButton>(
      find.byWidgetPredicate(
        (w) => w is IskraIconButton && w.tooltip == 'Show the selected node',
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a group at the end of the strip opens itself', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: [
        fixtureGroups.first.copyWith(now: 'own'),
        ...fixtureGroups.skip(1),
      ],
    );
    await tester.tap(
      find.descendant(of: find.byType(RouteStrip), matching: find.text('own')),
    );
    await tester.pumpAndSettle();
    expect(_head(tester, 'own').expanded, isTrue);
  });

  testWidgets('search builds only the rows on screen', (tester) async {
    await pumpServers(
      tester,
      const ServersView(),
      actions: actions,
      groups: [
        Group(
          name: 'huge',
          type: GroupType.URLTest,
          hidden: false,
          all: [
            for (var i = 0; i < 2000; i++)
              Proxy(name: 'node-$i', type: 'Vless'),
          ],
        ),
      ],
    );
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'node');
    await tester.pumpAndSettle();
    expect(find.text('2000 nodes in 1 group'), findsOneWidget);
    expect(find.byType(MemberRow).evaluate().length, lessThan(100));
  });

  testWidgets('the open group says how to test one node', (tester) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    expect(find.text('Tap a latency to test that node alone.'), findsOneWidget);
  });

  testWidgets('route links take a 48 px touch, the clear the full field', (
    tester,
  ) async {
    await pumpServers(tester, const ServersView(), actions: actions);
    final link = find.ancestor(
      of: find.descendant(
        of: find.byType(RouteStrip),
        matching: find.text('auto'),
      ),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(link.first).height, greaterThanOrEqualTo(48));
    await tester.tap(findTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'x');
    await tester.pumpAndSettle();
    final ink = find.descendant(
      of: find.byType(ServersSearchBar),
      matching: find.byWidgetPredicate(
        (w) => w is InkResponse && w is! InkWell,
      ),
    );
    // 48 wide; as tall as the inside of the 48 px field's border.
    expect(tester.getSize(ink.first).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(ink.first).height, greaterThanOrEqualTo(44));
  });
}
