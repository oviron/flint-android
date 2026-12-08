import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/screens/servers/servers_logic.dart';
import 'package:flutter_test/flutter_test.dart';

import 'servers_fixtures.dart';

ExternalProvider _provider(String name) => ExternalProvider(
  name: name,
  type: 'Proxy',
  count: 1,
  vehicleType: 'HTTP',
  updateAt: DateTime(2026),
);

void main() {
  group('openGroupOf', () {
    test('the top group opens until the user picks one', () {
      expect(openGroupOf(fixtureGroups, null), 'VPN');
    });

    test('the stored group opens when it is on screen', () {
      expect(openGroupOf(fixtureGroups, 'ru'), 'ru');
    });

    test('a group of another mode falls back to the top group', () {
      expect(openGroupOf(fixtureGroups, 'GLOBAL'), 'VPN');
    });

    test('an empty name keeps every group collapsed', () {
      expect(openGroupOf(fixtureGroups, ''), isNull);
    });

    test('nothing opens without groups', () {
      expect(openGroupOf(const [], null), isNull);
    });
  });

  group('routeOf', () {
    // The visible list has `now` blanked; the route is read from the full one.
    Group blank(String name) => fixtureGroups.getGroup(name)!.copyWith(now: '');

    test('a manual group follows its pick down to the node', () {
      final route = routeOf(
        blank('VPN'),
        all: fixtureGroups,
        selectedMap: const {},
      );
      expect(route.choice, 'auto');
      expect(route.chain, ['auto', 'qde', 'qde-xhttp-2053']);
      expect(route.leaf, 'qde-xhttp-2053');
      expect(route.pinned, isFalse);
    });

    test('a manual pick stored by the app wins over the core', () {
      final route = routeOf(
        blank('VPN'),
        all: fixtureGroups,
        selectedMap: const {'VPN': 'udp'},
      );
      expect(route.choice, 'udp');
      expect(route.pinned, isFalse);
    });

    test('an auto group goes where the core went, the pin aside', () {
      final route = routeOf(
        blank('auto'),
        all: fixtureGroups,
        selectedMap: const {'auto': 'ru'},
      );
      expect(route.choice, 'qde');
      expect(route.pin, 'ru');
      expect(route.pinTakenUp, isFalse);
    });

    test('a group that picked nothing has no route', () {
      final route = routeOf(
        blank('own'),
        all: fixtureGroups,
        selectedMap: const {},
      );
      expect(route.choice, isEmpty);
      expect(route.chain, isEmpty);
      expect(route.leaf, isEmpty);
    });
  });

  test('a member note shows where a group leads, a node its protocol', () {
    expect(
      memberNote(const Proxy(name: 'auto', type: 'Fallback'), fixtureGroups),
      '→ qde → qde-xhttp-2053',
    );
    expect(
      memberNote(const Proxy(name: 'own-a', type: 'Vless'), fixtureGroups),
      'Vless',
    );
    expect(
      memberNote(const Proxy(name: 'own', type: 'Fallback'), fixtureGroups),
      isNull,
    );
  });

  test('search keeps only matching members, ignoring case', () {
    final hits = searchGroups(fixtureGroups, '  XHTTP ');
    expect(hits.map((g) => g.name), ['qde', 'ru']);
    expect(hits.first.all.map((p) => p.name), ['qde-xhttp-2053', 'qde-xhttp']);
    expect(searchGroups(fixtureGroups, ' '), isEmpty);
  });

  test('labels name every group type, mode and order', () async {
    final l10n = await loadEnglish();
    expect(GroupType.values.map((t) => groupTypeLabel(l10n, t)), [
      'Manual',
      'Auto',
      'Fallback',
      'Load balance',
      'Relay',
    ]);
    expect(Mode.values.map((m) => modeLabel(l10n, m)), [
      'By rules',
      'Everything via proxy',
      'No proxy',
    ]);
    expect(ProxiesSortType.values.map((t) => sortLabel(l10n, t)), [
      'As in profile',
      'Latency',
      'Name',
    ]);
  });

  group('updateEveryProvider', () {
    test('collects each refusal and each failure by name', () async {
      final messages = await updateEveryProvider(
        [_provider('a'), _provider('b'), _provider('c')],
        (p) async => switch (p.name) {
          'a' => '',
          'b' => 'timeout',
          _ => throw StateError('core gone'),
        },
      );
      expect(
        {for (final m in messages) m.label: m.message},
        {'b': 'timeout', 'c': 'Bad state: core gone'},
      );
    });
  });

  group('sideLoadProviderFile', () {
    final bytes = Uint8List.fromList(utf8.encode('proxies: []'));

    test('a refused file leaves the stored one alone', () async {
      final written = <String>[];
      final message = await sideLoadProviderFile(
        path: '/p',
        bytes: bytes,
        load: (_) async => 'bad yaml',
        write: (path, _) async => written.add(path),
      );
      expect(message, 'bad yaml');
      expect(written, isEmpty);
    });

    test('an accepted file is written after the core took it', () async {
      final steps = <String>[];
      final message = await sideLoadProviderFile(
        path: '/p',
        bytes: bytes,
        load: (data) async {
          steps.add('load $data');
          return '';
        },
        write: (path, _) async => steps.add('write $path'),
      );
      expect(message, isEmpty);
      expect(steps, ['load proxies: []', 'write /p']);
    });

    test('a file that is not text reaches neither the core nor disk', () async {
      final steps = <String>[];
      final message = await sideLoadProviderFile(
        path: '/p',
        bytes: Uint8List.fromList([0xff, 0xfe, 0xfd]),
        load: (_) async {
          steps.add('load');
          return '';
        },
        write: (_, _) async => steps.add('write'),
      );
      expect(message, isNotEmpty);
      expect(steps, isEmpty);
    });
  });
}
