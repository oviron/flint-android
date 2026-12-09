import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/common/l10n_labels.dart';
import 'package:flint/common/future.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/tokens.dart';
import 'package:flint/ui/screens/servers/servers_logic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      'VLESS',
    );
    // Named as in the editor, whose file says `vless` or `ss`.
    for (final (core, file, label) in const [
      ('Vless', 'vless', 'VLESS'),
      ('Vmess', 'vmess', 'VMess'),
      ('Shadowsocks', 'ss', 'Shadowsocks'),
      ('Socks5', 'socks5', 'SOCKS5'),
      ('Tuic', 'tuic', 'TUIC'),
      ('AnyTLS', 'anytls', 'AnyTLS'),
    ]) {
      expect(nodeTypeLabel(core), label);
      expect(nodeTypeLabel(file), label);
    }
    expect(nodeTypeLabel('Direct'), 'Direct');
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

  test('a provider with a file loads from a file', () {
    ExternalProvider p(String type, String? path) => ExternalProvider(
      name: 'p',
      type: type,
      count: 1,
      path: path,
      vehicleType: 'HTTP',
      updateAt: DateTime(2026),
    );
    expect(canSideLoad(p('Proxy', '/data/p')), isTrue);
    // A rule list in a format the core reads from a file is offered; one
    // whose entry is unknown is not.
    const text = (behavior: 'domain', format: 'text', fallback: 0);
    const yaml = (behavior: 'classical', format: 'yaml', fallback: 0);
    const mrs = (behavior: 'domain', format: 'mrs', fallback: 0);
    const json = (behavior: 'domain', format: 'json', fallback: 0);
    expect(canSideLoad(p('Rule', '/data/p'), spec: text), isTrue);
    expect(canSideLoad(p('Rule', '/data/p'), spec: yaml), isTrue);
    // An mrs list only where its load can be confirmed: a file provider
    // without an inline fallback.
    expect(canSideLoad(p('Rule', '/data/p'), spec: mrs), isFalse);
    expect(
      canSideLoad(
        p('Rule', '/data/p').copyWith(vehicleType: 'File'),
        spec: mrs,
      ),
      isTrue,
    );
    expect(
      canSideLoad(
        p('Rule', '/data/p').copyWith(vehicleType: 'File'),
        spec: (behavior: 'domain', format: 'mrs', fallback: 2),
      ),
      isFalse,
    );
    expect(canSideLoad(p('Rule', '/data/p'), spec: json), isFalse);
    expect(canSideLoad(p('Rule', '/data/p')), isFalse);
    expect(canSideLoad(p('Rule', null), spec: text), isFalse);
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

  group('a file import is pinned to the card\'s profile', () {
    final bytes = Uint8List.fromList(utf8.encode('proxies: []'));

    test('a card of profile A after B was applied loads nothing', () async {
      // B is applied, but the list on screen (and this card) is still A's;
      // the provider has the same type, name and shared cache path in both.
      const applied = 2;
      var loads = 0;
      final message = await importPinned(
        pinned: 1,
        pick: () async => bytes,
        serialize: SerialQueue().run,
        stillTarget: (pinned) async => applied == pinned,
        load: (_, _) async {
          loads++;
          return '';
        },
        changed: 'profile changed',
      );
      expect(message, 'profile changed');
      expect(loads, 0);
    });

    test('a card of the profile the core runs loads into it', () async {
      final loads = <(String, int)>[];
      final message = await importPinned(
        pinned: 1,
        pick: () async => bytes,
        serialize: SerialQueue().run,
        stillTarget: (pinned) async => pinned == 1,
        load: (data, pinned) async {
          loads.add((utf8.decode(data), pinned));
          return '';
        },
        changed: 'profile changed',
      );
      expect(message, isEmpty);
      expect(loads, [('proxies: []', 1)]);
    });

    test('an apply that lands while the picker is open stops it', () async {
      var applied = 1;
      var loads = 0;
      final message = await importPinned(
        pinned: 1,
        pick: () async {
          applied = 2;
          return bytes;
        },
        serialize: SerialQueue().run,
        stillTarget: (pinned) async => applied == pinned,
        load: (_, _) async {
          loads++;
          return '';
        },
        changed: 'profile changed',
      );
      expect(message, 'profile changed');
      expect(loads, 0);
    });

    test('the check waits for an apply already running', () async {
      final queue = SerialQueue();
      var applied = 1;
      final apply = Completer<void>();
      final applying = queue.run(() async {
        await apply.future;
        applied = 2;
      });
      var loads = 0;
      final result = importPinned(
        pinned: 1,
        pick: () async => bytes,
        serialize: queue.run,
        stillTarget: (pinned) async => applied == pinned,
        load: (_, _) async {
          loads++;
          return '';
        },
        changed: 'profile changed',
      );
      await pumpEventQueue();
      expect(loads, 0, reason: 'nothing runs beside the apply');
      apply.complete();
      await applying;
      expect(await result, 'profile changed');
      expect(loads, 0);
    });

    test(
      'a cancelled pick or a list of unknown profile loads nothing',
      () async {
        Future<String?> run({int? pinned, Uint8List? picked}) => importPinned(
          pinned: pinned,
          pick: () async => picked,
          serialize: SerialQueue().run,
          stillTarget: (_) async => true,
          load: (_, _) async => fail('no load'),
          changed: 'profile changed',
        );
        expect(await run(pinned: 1), isNull);
        expect(await run(picked: bytes), 'profile changed');
      },
    );
  });

  group('rule sets', () {
    test('the spec comes from the rule-providers entry', () {
      final config = {
        'rule-providers': {
          'ru': {'behavior': 'domain', 'format': 'text'},
          'ads': {
            'behavior': 'classical',
            'payload': ['DOMAIN,fallback.test'],
          },
        },
      };
      expect(ruleSetSpec(config, 'ru'), (
        behavior: 'domain',
        format: 'text',
        fallback: 0,
      ));
      expect(ruleSetSpec(config, 'ads'), (
        behavior: 'classical',
        format: 'yaml',
        fallback: 1,
      ));
      expect(ruleSetSpec(config, 'none'), isNull);
      expect(ruleSetSpec(null, 'ru'), isNull);
    });

    test('a text list skips blank, # and // lines as the core does', () {
      expect(
        ruleSetEntries(
          '# list\n// premium comment\n\n example.test \n+.b.test\n',
          'text',
        ),
        ['example.test', '+.b.test'],
      );
    });

    test('a YAML list takes payload and rules', () {
      expect(ruleSetEntries("payload:\n  - '+.a.test'\n  - b.test\n", 'yaml'), [
        '+.a.test',
        'b.test',
      ]);
      expect(ruleSetEntries('rules:\n  - DOMAIN-SUFFIX,a.test\n', 'yaml'), [
        'DOMAIN-SUFFIX,a.test',
      ]);
      expect(ruleSetEntries('payload:\n', 'yaml'), isEmpty);
    });

    test('a head with a comment is a head, as the core reads it', () {
      expect(ruleSetEntries('payload: # domains\n  - new.example\n', 'yaml'), [
        'new.example',
      ]);
      expect(
        ruleSetEntries('# list\nrules: # typed\n  - DOMAIN,a.test\n', 'yaml'),
        ['DOMAIN,a.test'],
      );
    });

    test('a one-line YAML list is no list, as the core reads it', () {
      // mihomo reads YAML rule files line by line after a head line.
      expect(ruleSetEntries('payload: [new.example]\n', 'yaml'), isNull);
      expect(ruleSetEntries('payload: []\n', 'yaml'), isNull);
    });

    test('an mrs list is told by its zstd frame', () {
      expect(
        looksLikeMrs(Uint8List.fromList([0x28, 0xB5, 0x2F, 0xFD, 0x00])),
        isTrue,
      );
      expect(
        looksLikeMrs(Uint8List.fromList(utf8.encode('payload:'))),
        isFalse,
      );
    });

    test('not a list or a binary format is no rule list', () {
      expect(ruleSetEntries('proxies: []\n', 'yaml'), isNull);
      expect(ruleSetEntries(': : :\n', 'yaml'), isNull);
      expect(ruleSetEntries('x', 'mrs'), isNull);
    });
  });

  group('importRuleFile', () {
    const spec = (behavior: 'classical', format: 'text', fallback: 0);
    // One good rule and one the core drops (no such prefix length).
    final mixed = Uint8List.fromList(
      utf8.encode('DOMAIN-SUFFIX,example.test\nIP-CIDR,10.0.0.0/99\n'),
    );
    final old = Uint8List.fromList(utf8.encode('DOMAIN,old.test\n'));
    final before = DateTime(2026, 1, 1);
    final loaded = DateTime(2026, 1, 2);

    Future<(String, List<String>)> run({
      Uint8List? bytes,
      RuleSetSpec? withSpec = spec,
      Uint8List? current,
      RuleSetState? after,
      bool afterNull = false,
      bool fileVehicle = true,
    }) async {
      final steps = <String>[];
      var reads = 0;
      final message = await importRuleFile(
        bytes: bytes ?? mixed,
        spec: withSpec,
        fileVehicle: fileVehicle,
        readCurrent: () async => current,
        write: (b) async => steps.add(
          'write ${withSpec?.format == 'mrs' ? '${b.length} bytes' : utf8.decode(b).trim()}',
        ),
        removeFile: () async => steps.add('remove'),
        reapply: () async => steps.add('reapply'),
        held: () async {
          if (reads++ == 0) return (count: 1, updatedAt: before);
          if (afterNull) return null;
          return after ?? (count: 2, updatedAt: loaded);
        },
        notList: 'not a list',
        empty: 'empty',
        partial: (held, total) => 'took $held of $total',
        unconfirmed: 'unconfirmed',
        unverifiable: 'unverifiable',
        refused: 'refused',
      );
      return (message, steps);
    }

    test('the file stays when the core reloaded every rule in it', () async {
      final (message, steps) = await run(current: old);
      expect(message, isEmpty);
      expect(steps, [
        'write DOMAIN-SUFFIX,example.test\nIP-CIDR,10.0.0.0/99',
        'reapply',
      ]);
    });

    test('a rule the core dropped puts the previous file back', () async {
      final (message, steps) = await run(
        current: old,
        after: (count: 1, updatedAt: loaded),
      );
      expect(message, 'took 1 of 2');
      expect(steps, [
        'write DOMAIN-SUFFIX,example.test\nIP-CIDR,10.0.0.0/99',
        'reapply',
        'write DOMAIN,old.test',
        'reapply',
      ]);
    });

    test('a provider the core did not load again is not confirmed', () async {
      final (message, steps) = await run(
        current: old,
        after: (count: 2, updatedAt: before),
      );
      expect(message, 'unconfirmed');
      expect(steps.last, 'reapply');
      expect(steps[2], 'write DOMAIN,old.test');
    });

    test('a count equal to the inline fallback is not confirmed', () async {
      // The core keeps a provider's inline payload when its file does not
      // parse; a new file of the same length cannot be told from it.
      final (message, steps) = await run(
        withSpec: (behavior: 'domain', format: 'text', fallback: 1),
        bytes: Uint8List.fromList(utf8.encode('new.example\n')),
        current: old,
        after: (count: 1, updatedAt: loaded),
      );
      expect(message, 'unconfirmed');
      expect(steps[2], 'write DOMAIN,old.test');
    });

    test('a first file the core did not take is removed again', () async {
      final (message, steps) = await run(afterNull: true);
      expect(message, 'refused');
      expect(steps.sublist(2), ['remove', 'reapply']);
    });

    test('what is no rule list never touches the disk', () async {
      final (notList, untouched) = await run(withSpec: null);
      expect(notList, 'not a list');
      expect(untouched, isEmpty);
      expect(
        (await run(bytes: Uint8List.fromList([0xff, 0xfe]))).$1,
        'not a list',
      );
      final (oneLine, kept) = await run(
        withSpec: (behavior: 'domain', format: 'yaml', fallback: 1),
        bytes: Uint8List.fromList(utf8.encode('payload: [new.example]\n')),
      );
      expect(oneLine, 'not a list');
      expect(kept, isEmpty);
      final (message, steps) = await run(
        bytes: Uint8List.fromList(utf8.encode('# only a comment\n')),
      );
      expect(message, 'empty');
      expect(steps, isEmpty);
    });

    group('mrs', () {
      const mrs = (behavior: 'domain', format: 'mrs', fallback: 0);
      final valid = Uint8List.fromList([0x28, 0xB5, 0x2F, 0xFD, 1, 2, 3]);
      final previous = Uint8List.fromList([0x28, 0xB5, 0x2F, 0xFD, 9]);

      test('a list the core reloaded with rules stays', () async {
        final (message, steps) = await run(
          withSpec: mrs,
          bytes: valid,
          current: previous,
          after: (count: 120, updatedAt: loaded),
        );
        expect(message, isEmpty);
        expect(steps, ['write 7 bytes', 'reapply']);
      });

      test('a damaged list the core holds no rules of goes back', () async {
        final (message, steps) = await run(
          withSpec: mrs,
          bytes: valid,
          current: previous,
          after: (count: 0, updatedAt: loaded),
        );
        expect(message, 'unconfirmed');
        expect(steps, ['write 7 bytes', 'reapply', 'write 5 bytes', 'reapply']);
      });

      test('a provider with a fallback cannot confirm an mrs load', () async {
        // Two fallback rules, of which the core takes one: a damaged list
        // would leave that one rule, and the count proves nothing.
        final (message, steps) = await run(
          withSpec: (behavior: 'ipcidr', format: 'mrs', fallback: 2),
          bytes: valid,
          current: previous,
          after: (count: 1, updatedAt: loaded),
        );
        expect(message, 'unverifiable');
        expect(steps, isEmpty, reason: 'the working file stays');
      });

      test('an HTTP provider cannot confirm an mrs load', () async {
        // It downloads its list when the file does not parse.
        final (message, steps) = await run(
          withSpec: mrs,
          bytes: valid,
          current: previous,
          fileVehicle: false,
        );
        expect(message, 'unverifiable');
        expect(steps, isEmpty);
      });

      test('a file that is no mrs never touches the disk', () async {
        final (message, steps) = await run(
          withSpec: mrs,
          bytes: Uint8List.fromList(utf8.encode('payload:\n  - a\n')),
        );
        expect(message, 'not a list');
        expect(steps, isEmpty);
      });
    });
  });

  test('a node and a rule provider of one name stay two cards', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final proxy = ExternalProvider(
      name: 'shared',
      type: 'Proxy',
      count: 1,
      vehicleType: 'HTTP',
      updateAt: DateTime(2026),
    );
    final rules = proxy.copyWith(type: 'Rule');
    container.read(providersProvider.notifier).value = [proxy, rules];
    container
        .read(providersProvider.notifier)
        .setProvider(rules.copyWith(count: 9));
    expect(container.read(providersProvider), [
      proxy,
      rules.copyWith(count: 9),
    ]);
  });

  group('ProviderLocks', () {
    test(
      'providers of one name and two types do not block each other',
      () async {
        final locks = ProviderLocks();
        final hold = Completer<String>();
        final proxyKey = ExternalProvider(
          name: 'shared',
          type: 'Proxy',
          count: 1,
          vehicleType: 'HTTP',
          updateAt: DateTime(2026),
        ).updatingKey;
        final ruleKey = ExternalProvider(
          name: 'shared',
          type: 'Rule',
          count: 1,
          vehicleType: 'HTTP',
          updateAt: DateTime(2026),
        ).updatingKey;
        final first = locks.run(
          proxyKey,
          () => hold.future,
          busy: 'busy',
          onBusy: (_) {},
        );
        expect(
          await locks.run(
            ruleKey,
            () async => 'ran',
            busy: 'busy',
            onBusy: (_) {},
          ),
          'ran',
        );
        hold.complete('');
        await first;
      },
    );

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

  group('confirmedProviderAction', () {
    final before = DateTime(2026, 1, 1);
    final loaded = DateTime(2026, 1, 2);

    Future<String> run({
      String answer = '',
      DateTime? after,
      bool afterNull = false,
    }) {
      var reads = 0;
      return confirmedProviderAction(
        loadedAt: () async {
          if (reads++ == 0) return before;
          return afterNull ? null : after ?? loaded;
        },
        act: () async => answer,
        noAnswer: 'no answer',
      );
    }

    test('an update or load the core made is confirmed by its time', () async {
      expect(await run(), isEmpty);
    });

    test('an empty answer with nothing loaded is no success', () async {
      // The core service went away: the call came back empty and the
      // provider kept its old load time, or is gone.
      expect(await run(after: before), 'no answer');
      expect(await run(afterNull: true), 'no answer');
    });

    test('a refusal is passed on', () async {
      expect(await run(answer: 'bad yaml'), 'bad yaml');
    });

    test('a node file goes to the core as text', () async {
      final loaded = <String>[];
      var reads = 0;
      final message = await confirmedProviderAction(
        loadedAt: () async => reads++ == 0 ? before : DateTime(2026, 2),
        act: () => sideLoadProviderData(
          bytes: Uint8List.fromList(utf8.encode('proxies: []')),
          load: (data) async {
            loaded.add(data);
            return '';
          },
        ),
        noAnswer: 'no answer',
      );
      expect(message, isEmpty);
      expect(loaded, ['proxies: []']);
    });
  });

  group('updateAll', () {
    ExternalProvider p(String name) => ExternalProvider(
      name: name,
      type: 'Proxy',
      count: 1,
      vehicleType: 'HTTP',
      updateAt: DateTime(2026),
    );

    test('a provider already updating is waited for and counts', () async {
      final locks = ProviderLocks();
      final single = Completer<String>();
      // Its own «Обновить» is running when «Обновить все» starts.
      final running = locks.run(
        p('a').updatingKey,
        () => single.future,
        busy: 'busy',
        onBusy: (_) {},
      );
      final started = <String>[];
      var finished = false;
      final all =
          updateAll([p('a'), p('b')], locks, (provider) async {
            started.add(provider.name);
            return '';
          }).then((messages) {
            finished = true;
            return messages;
          });
      await pumpEventQueue();
      expect(started, ['b'], reason: 'a is not started twice');
      expect(finished, isFalse, reason: 'it waits for a');
      single.complete('timeout');
      await running;
      final messages = await all;
      expect({for (final m in messages) m.label: m.message}, {'a': 'timeout'});
    });

    test('an inline list and a local file are left out, not failed', () async {
      final inline = p('ads').copyWith(type: 'Rule', vehicleType: 'Inline');
      final local = p('own').copyWith(vehicleType: 'File');
      final started = <String>[];
      final messages = await updateAll(
        [inline, p('sub'), local],
        ProviderLocks(),
        (provider) async {
          started.add(provider.name);
          return '';
        },
      );
      expect(started, ['sub']);
      expect(messages, isEmpty);
      expect(canUpdate(inline), isFalse);
      expect(canUpdate(local), isFalse);
    });

    test('all done only when every provider is', () async {
      final messages = await updateAll(
        [p('a'), p('b')],
        ProviderLocks(),
        (_) async => '',
      );
      expect(messages, isEmpty);
    });
  });
}
