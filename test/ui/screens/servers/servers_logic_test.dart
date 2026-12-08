import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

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
    // A rule set is checked and written by the app, then reloaded.
    expect(canSideLoad(p('Rule', '/data/p')), isTrue);
    expect(canSideLoad(p('Rule', null)), isFalse);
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

  group('a file import is pinned to the applied profile', () {
    final bytes = Uint8List.fromList(utf8.encode('proxies: []'));

    test('picking starts while B is selected but A still applied', () async {
      // A network rule selected B; its apply is still waiting. The cards and
      // the core are A's, so the file is for A.
      const selected = 2;
      const applied = 1;
      final loads = <(String, int)>[];
      final message = await importPinned(
        appliedProfileId: () async => applied,
        pick: () async => bytes,
        serialize: SerialQueue().run,
        stillTarget: (pinned) async => applied == pinned,
        load: (data, pinned) async {
          loads.add((utf8.decode(data), pinned));
          return '';
        },
        changed: 'profile changed',
      );
      expect(message, isEmpty);
      expect(loads, [('proxies: []', 1)]);
      expect(selected, isNot(applied));
    });

    test('an apply that lands while the picker is open stops it', () async {
      var applied = 1;
      var loads = 0;
      final message = await importPinned(
        appliedProfileId: () async => applied,
        pick: () async {
          applied = 2; // B got applied meanwhile.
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
        appliedProfileId: () async => 1,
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

    test('a cancelled pick or no applied profile loads nothing', () async {
      Future<String?> run({int? applied, Uint8List? picked}) => importPinned(
        appliedProfileId: () async => applied,
        pick: () async => picked,
        serialize: SerialQueue().run,
        stillTarget: (_) async => true,
        load: (_, _) async => fail('no load'),
        changed: 'profile changed',
      );
      expect(await run(applied: 1), isNull);
      expect(await run(picked: bytes), 'profile changed');
    });
  });

  group('rule sets', () {
    test('the spec comes from the rule-providers entry', () {
      final config = {
        'rule-providers': {
          'ru': {'behavior': 'domain', 'format': 'text'},
          'ads': {'behavior': 'classical'},
        },
      };
      expect(ruleSetSpec(config, 'ru'), (behavior: 'domain', format: 'text'));
      expect(ruleSetSpec(config, 'ads'), (
        behavior: 'classical',
        format: 'yaml',
      ));
      expect(ruleSetSpec(config, 'none'), isNull);
      expect(ruleSetSpec(null, 'ru'), isNull);
    });

    test('a domain list fits as YAML or text', () {
      const domain = (behavior: 'domain', format: 'yaml');
      expect(
        checkRuleSet("payload:\n  - '+.example.test'\n  - b.test\n", domain),
        isNull,
      );
      expect(
        checkRuleSet('# list\nexample.test\n+.b.test\n', (
          behavior: 'domain',
          format: 'text',
        )),
        isNull,
      );
      expect(
        checkRuleSet('payload:\n  - a b.test\n', domain),
        isA<RuleSetBadEntry>().having((p) => p.entry, 'entry', 'a b.test'),
      );
    });

    test('an IP list takes addresses and CIDRs only', () {
      const ip = (behavior: 'ipcidr', format: 'text');
      expect(
        checkRuleSet('10.0.0.0/8\n2001:db8::/32\n192.0.2.1\n', ip),
        isNull,
      );
      expect(
        checkRuleSet('10.0.0.0/8\n10.0.0.0/40\n', ip),
        isA<RuleSetBadEntry>().having((p) => p.line, 'line', 2),
      );
      expect(checkRuleSet('example.test\n', ip), isA<RuleSetBadEntry>());
    });

    test('a classical list takes typed rules', () {
      const classical = (behavior: 'classical', format: 'yaml');
      expect(
        checkRuleSet(
          'payload:\n  - DOMAIN-SUFFIX,example.test\n  - IP-CIDR,10.0.0.0/8,no-resolve\n',
          classical,
        ),
        isNull,
      );
      expect(
        checkRuleSet('payload:\n  - example.test\n', classical),
        isA<RuleSetBadEntry>(),
      );
    });

    test('empty, not a rule set, or binary is refused', () {
      const domain = (behavior: 'domain', format: 'yaml');
      expect(checkRuleSet('payload: []\n', domain), isA<RuleSetEmpty>());
      expect(checkRuleSet('proxies: []\n', domain), isA<RuleSetEmpty>());
      expect(checkRuleSet(': : :\n', domain), isA<RuleSetEmpty>());
      expect(
        checkRuleSet('x', (behavior: 'domain', format: 'mrs')),
        isA<RuleSetUnsupported>(),
      );
    });
  });

  group('importRuleFile', () {
    const spec = (behavior: 'domain', format: 'text');
    final good = Uint8List.fromList(utf8.encode('example.test\n'));
    final old = Uint8List.fromList(utf8.encode('old.test\n'));

    Future<(String, List<String>)> run({
      Uint8List? bytes,
      RuleSetSpec? withSpec = spec,
      Uint8List? current,
      bool accepted = true,
    }) async {
      final steps = <String>[];
      final message = await importRuleFile(
        bytes: bytes ?? good,
        spec: withSpec,
        describe: (problem) => problem.runtimeType.toString(),
        readCurrent: () async => current,
        write: (b) async => steps.add('write ${utf8.decode(b).trim()}'),
        removeFile: () async => steps.add('remove'),
        reapply: () async => steps.add('reapply'),
        accepted: () async => accepted,
        refused: 'refused',
      );
      return (message, steps);
    }

    test('a fitting file is written, then the profile applied', () async {
      final (message, steps) = await run(current: old);
      expect(message, '');
      expect(steps, ['write example.test', 'reapply']);
    });

    test('a file that does not fit never touches the disk', () async {
      final (message, steps) = await run(
        bytes: Uint8List.fromList(utf8.encode('a b\n')),
      );
      expect(message, 'RuleSetBadEntry');
      expect(steps, isEmpty);
      expect((await run(withSpec: null)).$2, isEmpty);
      expect(
        (await run(bytes: Uint8List.fromList([0xff, 0xfe]))).$1,
        'RuleSetEmpty',
      );
    });

    test('a refusal by the core puts the previous file back', () async {
      final (message, steps) = await run(current: old, accepted: false);
      expect(message, 'refused');
      expect(steps, [
        'write example.test',
        'reapply',
        'write old.test',
        'reapply',
      ]);
    });

    test('a refused first file is removed again', () async {
      final (message, steps) = await run(accepted: false);
      expect(message, 'refused');
      expect(steps, ['write example.test', 'reapply', 'remove', 'reapply']);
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
}
