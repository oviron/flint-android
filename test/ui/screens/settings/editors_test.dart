import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/dns.dart';
import 'package:flint/ui/screens/settings/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../iskra/iskra_host.dart';
import 'settings_host.dart';
import '../../finders.dart';

Finder _field(int i) => find.byType(TextField).at(i);

void main() {
  group('form dialog', () {
    Future<List<String>?> open(
      WidgetTester tester,
      List<SetField> fields,
      Future<void> Function() fill,
    ) async {
      late Future<List<String>?> result;
      await pumpSettings(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => result = showSetFormDialog(
                context,
                title: 'T',
                fields: fields,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await fill();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      if (find.text('T').evaluate().isNotEmpty) return null;
      return result;
    }

    testWidgets('a password is taken as typed, spaces and all', (tester) async {
      final values = await open(tester, const [
        SetField(label: 'P', obscure: true, trim: false),
      ], () => tester.enterText(_field(0), ' secret '));
      expect(values, [' secret ']);
    });

    testWidgets('a repeat that differs is refused in the dialog', (
      tester,
    ) async {
      final values = await open(
        tester,
        const [
          SetField(label: 'P', obscure: true, trim: false),
          SetField(
            label: 'R',
            obscure: true,
            trim: false,
            sameAs: 0,
            sameAsError: 'differs',
          ),
        ],
        () async {
          await tester.enterText(_field(0), 'a');
          await tester.enterText(_field(1), 'b');
        },
      );
      expect(values, isNull);
      expect(find.text('differs'), findsOneWidget);
    });

    testWidgets('a password can be shown', (tester) async {
      await open(tester, const [SetField(label: 'P', obscure: true)], () async {
        expect(findTooltip('Show'), findsOneWidget);
        await tester.tap(findTooltip('Show'));
        await tester.pump();
        expect(findTooltip('Hide'), findsOneWidget);
        await tester.enterText(_field(0), 'x');
      });
    });
  });

  group('map editor', () {
    testWidgets('renaming onto a taken key is refused, nothing is lost', (
      tester,
    ) async {
      final writes = <Map<String, String>>[];
      await pumpSettings(
        tester,
        SetMapEditorPage(
          title: 'hosts',
          map: const {'a.example': '1.1.1.1', 'b.example': '2.2.2.2'},
          onChanged: writes.add,
          addLabel: 'Add',
          keyLabel: 'Key',
          valueLabel: 'Value',
        ),
      );
      await tester.tap(find.text('a.example'));
      await tester.pumpAndSettle();
      await tester.enterText(_field(0), 'b.example');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('This value is already there'), findsOneWidget);
      expect(writes, isEmpty);
    });

    testWidgets('adding a taken key is refused', (tester) async {
      final writes = <Map<String, String>>[];
      await pumpSettings(
        tester,
        SetMapEditorPage(
          title: 'hosts',
          map: const {'a.example': '1.1.1.1'},
          onChanged: writes.add,
          addLabel: 'Add',
          keyLabel: 'Key',
          valueLabel: 'Value',
        ),
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(_field(0), 'a.example');
      await tester.enterText(_field(1), '9.9.9.9');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('This value is already there'), findsOneWidget);
      expect(writes, isEmpty);
    });
  });

  group('string list', () {
    Future<List<List<String>>> pump(WidgetTester tester) async {
      final writes = <List<String>>[];
      await pumpSettings(
        tester,
        SetListEditorPage(
          title: 'list',
          items: const ['one', 'two', 'three'],
          onChanged: writes.add,
          addLabel: 'Add',
          fieldLabel: 'Value',
        ),
      );
      return writes;
    }

    testWidgets('a value is edited in place', (tester) async {
      final writes = await pump(tester);
      await tester.tap(find.text('one'));
      await tester.pumpAndSettle();
      await tester.enterText(_field(0), 'uno');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(writes.last, ['uno', 'two', 'three']);
    });

    testWidgets('a duplicate is refused', (tester) async {
      final writes = await pump(tester);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(_field(0), 'two');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('This value is already there'), findsOneWidget);
      expect(writes, isEmpty);
    });

    testWidgets('a value is removed', (tester) async {
      final writes = await pump(tester);
      await tester.tap(findTooltip('Remove').at(1));
      await tester.pumpAndSettle();
      expect(writes.last, ['one', 'three']);
    });

    testWidgets('a value is dragged to another place', (tester) async {
      final writes = await pump(tester);
      final handle = find.byType(ReorderableDragStartListener).first;
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, 160));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(writes.last.first, 'two');
      expect(writes.last.toSet(), {'one', 'two', 'three'});
    });
  });

  group('DNS', () {
    testWidgets('reset turns the own DNS off as it promises', (tester) async {
      final container = await pumpSettings(tester, const DnsView());
      container.read(overrideDnsProvider.notifier).value = true;
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(container.read(overrideDnsProvider), isFalse);
      expect(container.read(patchClashConfigProvider).dnsOverrideKeys, isEmpty);
    });

    testWidgets('adding a server is a row of its own to a screen reader', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const DnsView());
      container.read(overrideDnsProvider.notifier).value = true;
      await tester.pumpAndSettle();
      expect(pressables()['Add a server']?.height, 56);
    });

    testWidgets('a server is read by its address and can be moved', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const DnsView());
      container.read(overrideDnsProvider.notifier).value = true;
      await tester.pumpAndSettle();
      final servers = container.read(patchClashConfigProvider).dns.nameserver;
      expect(servers.length, greaterThan(1));
      for (final server in servers) {
        final node = find.semantics
            .byPredicate((n) => n.label.contains(server))
            .evaluate()
            .single;
        expect(node.label, startsWith(server));
        // The handle is for the finger; here the row has the actions.
        expect(node.getSemanticsData().customSemanticsActionIds, isNotEmpty);
      }
    });

    testWidgets('the system DNS can be added to the profile\'s DNS', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const DnsView());
      await tester.tap(find.text('Add the system DNS'));
      await tester.pumpAndSettle();
      expect(container.read(networkSettingProvider).appendSystemDns, isTrue);
      expect(
        find.text(
          'The profile\'s DNS is used, with the system DNS added at the end.',
        ),
        findsOneWidget,
      );
    });
  });
}
