import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/common/future.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/tokens.dart';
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

  group('sideLoadProviderData', () {
    final bytes = Uint8List.fromList(utf8.encode('proxies: []'));

    test('the core gets the text and its refusal comes back', () async {
      final loaded = <String>[];
      final message = await sideLoadProviderData(
        bytes: bytes,
        load: (data) async {
          loaded.add(data);
          return 'bad yaml';
        },
      );
      expect(message, 'bad yaml');
      expect(loaded, ['proxies: []']);
    });

    test('an accepted file is left for the core to write', () async {
      // The core's SideUpdate writes the provider file itself; a second write
      // by the app could race an update and leave the disk behind.
      final message = await sideLoadProviderData(
        bytes: bytes,
        load: (_) async => '',
      );
      expect(message, isEmpty);
    });

    test('a file that is not text never reaches the core', () async {
      var loads = 0;
      final message = await sideLoadProviderData(
        bytes: Uint8List.fromList([0xff, 0xfe, 0xfd]),
        load: (_) async {
          loads++;
          return '';
        },
      );
      expect(message, isNotEmpty);
      expect(loads, 0);
    });
  });

  test('only a node provider with a file loads from a file', () {
    ExternalProvider p(String type, String? path) => ExternalProvider(
      name: 'p',
      type: type,
      count: 1,
      path: path,
      vehicleType: 'HTTP',
      updateAt: DateTime(2026),
    );
    expect(canSideLoad(p('Proxy', '/data/p')), isTrue);
    // The core side-loads node providers only.
    expect(canSideLoad(p('Rule', '/data/p')), isFalse);
    expect(canSideLoad(p('Proxy', null)), isFalse);
    expect(canSideLoad(p('Proxy', '')), isFalse);
  });

  test('the quota bar warns early and turns red when spent', () {
    final t = IskraTokens.dark();
    expect(quotaTone(t, 0.2), t.accent);
    expect(quotaTone(t, 0.6), t.warn);
    expect(quotaTone(t, 1), t.danger);
  });

  group('routeChain', () {
    const global = Group(
      name: 'GLOBAL',
      type: GroupType.Selector,
      now: 'ru',
      hidden: false,
      all: [
        Proxy(name: 'VPN', type: 'Selector'),
        Proxy(name: 'ru', type: 'URLTest'),
      ],
    );
    final all = [...fixtureGroups, global];

    test('everything via proxy follows GLOBAL, not the first group', () {
      expect(routeChain(Mode.global, all, all), ['GLOBAL', 'ru', 'ru-xhttp']);
    });

    test('by rules follows the first group', () {
      expect(routeChain(Mode.rule, fixtureGroups, all), [
        'VPN',
        'auto',
        'qde',
        'qde-xhttp-2053',
      ]);
    });
  });

  group('a file import is pinned to its profile', () {
    final blanc = ExternalProvider(
      name: 'blanc',
      type: 'Proxy',
      count: 1,
      path: '/data/a/blanc',
      vehicleType: 'HTTP',
      updateAt: DateTime(2026),
    );
    // Profile B has a node provider of the same name, in its own file.
    final blancOfB = blanc.copyWith(path: '/data/b/blanc');

    test('the target holds only in the same profile with that provider', () {
      bool target({
        int? pinned = 1,
        int? now = 1,
        List<ExternalProvider>? in_,
      }) => isSideLoadTarget(
        profileId: pinned,
        provider: blanc,
        currentProfileId: now,
        providers: in_ ?? [blanc],
      );
      expect(target(), isTrue);
      expect(target(now: 2, in_: [blancOfB]), isFalse);
      expect(target(now: 2), isFalse);
      expect(target(in_: [blancOfB]), isFalse);
      expect(target(in_: const []), isFalse);
      expect(target(pinned: null), isFalse);
    });

    test('a profile switch while the picker is open loads nothing', () async {
      final queue = SerialQueue();
      var profile = 1;
      var providers = [blanc];
      const pinned = 1;
      // The picker is open; a network rule switches to profile B.
      profile = 2;
      providers = [blancOfB];
      final loads = <String>[];
      final message = await sideLoadPinned(
        bytes: Uint8List.fromList(utf8.encode('proxies: []')),
        stillTarget: () => isSideLoadTarget(
          profileId: pinned,
          provider: blanc,
          currentProfileId: profile,
          providers: providers,
        ),
        serialize: queue.run,
        load: (data) async {
          loads.add(data);
          return '';
        },
        changed: 'profile changed',
      );
      expect(message, 'profile changed');
      expect(loads, isEmpty);
    });

    test('the check waits for a profile apply already running', () async {
      final queue = SerialQueue();
      var profile = 1;
      final apply = Completer<void>();
      // A switch to B is being applied when the file comes back.
      final applying = queue.run(() async {
        await apply.future;
        profile = 2;
      });
      final loads = <String>[];
      final result = sideLoadPinned(
        bytes: Uint8List.fromList(utf8.encode('proxies: []')),
        stillTarget: () => profile == 1,
        serialize: queue.run,
        load: (data) async {
          loads.add(data);
          return '';
        },
        changed: 'profile changed',
      );
      await pumpEventQueue();
      expect(loads, isEmpty, reason: 'nothing runs beside the apply');
      apply.complete();
      await applying;
      expect(await result, 'profile changed');
      expect(loads, isEmpty);
    });

    test('the same profile loads the file', () async {
      final message = await sideLoadPinned(
        bytes: Uint8List.fromList(utf8.encode('proxies: []')),
        stillTarget: () => true,
        serialize: SerialQueue().run,
        load: (_) async => '',
        changed: 'profile changed',
      );
      expect(message, isEmpty);
    });
  });

  group('ProviderLocks', () {
    test('a second operation on a busy provider waits its turn out', () async {
      final locks = ProviderLocks();
      final flags = <bool>[];
      final first = Completer<String>();
      final running = locks.run(
        'blanc',
        () => first.future,
        busy: 'busy',
        onBusy: flags.add,
      );
      expect(locks.isBusy('blanc'), isTrue);
      var ran = false;
      final second = await locks.run(
        'blanc',
        () async {
          ran = true;
          return '';
        },
        busy: 'busy',
        onBusy: flags.add,
      );
      expect(second, 'busy');
      expect(ran, isFalse);
      // The flag is not dropped by the refused second operation.
      expect(flags, [true]);

      first.complete('');
      expect(await running, isEmpty);
      expect(flags, [true, false]);
      expect(locks.isBusy('blanc'), isFalse);
    });

    test('a failing operation reports and releases', () async {
      final locks = ProviderLocks();
      final message = await locks.run(
        'blanc',
        () async => throw StateError('core gone'),
        busy: 'busy',
        onBusy: (_) {},
      );
      expect(message, 'Bad state: core gone');
      expect(locks.isBusy('blanc'), isFalse);
    });
  });
}
