import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/enum/enum.dart';
import 'package:flint/network_rules/engine.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

void main() {
  group('encodeNetworkRulesMirror', () {
    test('emits the schema the Kotlin codec expects', () {
      final json = encodeNetworkRulesMirror(
        enabled: true,
        defaultAction: DefaultNetworkAction.turnOff,
        rules: const [
          NetworkRule(
            id: 1,
            name: 'Home',
            conditions: [WifiNamed('Home')],
            action: NetworkAction.turnOff,
            priority: 0,
          ),
        ],
      );
      final decoded = jsonDecode(json) as Map<String, dynamic>;

      expect(decoded['version'], networkRulesMirrorVersion);
      expect(decoded['enabled'], true);
      expect(decoded['defaultAction'], 'turnOff');

      final rules = decoded['rules'] as List;
      expect(rules, hasLength(1));
      final rule = rules.first as Map<String, dynamic>;
      expect(rule['id'], 1);
      expect(rule['name'], 'Home');
      expect(rule['match'], 'all');
      expect(rule['actionVpn'], 'turnOff');
      expect(rule.containsKey('action'), isFalse);
      expect(rule['priority'], 0);
      expect(rule['enabled'], true);

      final conditions = rule['conditions'] as List;
      expect(conditions.first, {'kind': 'wifi_named', 'ssid': 'Home'});
    });

    test('serializes each default action to its exact wire string', () {
      // Literal wire contract shared with Kotlin NetworkRulesCodec; must not
      // drift from the enum's `.name` silently.
      const wire = {
        DefaultNetworkAction.turnOn: 'turnOn',
        DefaultNetworkAction.turnOff: 'turnOff',
        DefaultNetworkAction.leaveAsIs: 'leaveAsIs',
      };
      expect(wire.length, DefaultNetworkAction.values.length);
      for (final entry in wire.entries) {
        final json = encodeNetworkRulesMirror(
          enabled: false,
          defaultAction: entry.key,
          rules: const [],
        );
        expect((jsonDecode(json) as Map)['defaultAction'], entry.value);
      }
    });

    test('names each profile\'s bundle, with the settings of its config, '
        'apart from the rules', () {
      final json = encodeNetworkRulesMirror(
        enabled: true,
        defaultAction: DefaultNetworkAction.leaveAsIs,
        rules: const [
          NetworkRule(
            id: 3,
            conditions: [AnyCellular()],
            action: NetworkAction(vpn: NetworkVpnMode.turnOn, profileId: 7),
            priority: 0,
          ),
        ],
        bundles: const {
          7: NetworkRulesBundle(
            dir: '7-1700',
            revision: 1700,
            name: 'Work',
            selectedMap: {'GLOBAL': 'us'},
            accessControl: {'enable': true, 'mode': 'acceptSelected'},
            hasPrevious: true,
          ),
        },
        activeProfileId: 2,
      );
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['activeProfileId'], 2);
      final rule = (decoded['rules'] as List).first as Map<String, dynamic>;
      expect(rule['actionVpn'], 'turnOn');
      expect(rule.containsKey('action'), isFalse);
      expect(rule['actionProfileId'], 7);
      // The rule names the profile only: its settings live in its bundle.
      expect(rule.keys.where((k) => k.startsWith('action')), [
        'actionVpn',
        'actionProfileId',
      ]);
      // A start of profile 7 without the app tunnels its apps, not the
      // last profile's, and runs its config of the same bake.
      expect(decoded['profiles'], {
        '7': {
          'bundle': '7-1700',
          'revision': 1700,
          'name': 'Work',
          'selectedMap': {'GLOBAL': 'us'},
          'accessControl': {'enable': true, 'mode': 'acceptSelected'},
          'previous': true,
        },
      });
    });

    test('omits profile fields for a plain on/off action', () {
      final json = encodeNetworkRulesMirror(
        enabled: true,
        defaultAction: DefaultNetworkAction.leaveAsIs,
        rules: const [
          NetworkRule(
            conditions: [AnyCellular()],
            action: NetworkAction.turnOff,
            priority: 0,
          ),
        ],
      );
      final rule = ((jsonDecode(json) as Map)['rules'] as List).first as Map;
      expect(rule['actionVpn'], 'turnOff');
      expect(rule.containsKey('actionProfileId'), false);
      expect(rule.containsKey('actionSelectedMap'), false);
      expect((jsonDecode(json) as Map).containsKey('activeProfileId'), false);
    });

    test('serializes ethernet and cellular conditions', () {
      final json = encodeNetworkRulesMirror(
        enabled: true,
        defaultAction: DefaultNetworkAction.leaveAsIs,
        rules: const [
          NetworkRule(
            conditions: [AnyEthernet()],
            action: NetworkAction.turnOn,
            priority: 0,
          ),
          NetworkRule(
            conditions: [AnyCellular()],
            action: NetworkAction.turnOff,
            priority: 1,
          ),
        ],
      );
      final rules = (jsonDecode(json) as Map)['rules'] as List;
      expect((rules[0] as Map)['conditions'], [
        {'kind': 'any_ethernet'},
      ]);
      expect((rules[1] as Map)['conditions'], [
        {'kind': 'any_cellular'},
      ]);
    });

    test('a profile the app could not build says why, with no bundle', () {
      const refused = NetworkRulesBundle.refused(
        name: 'Work',
        reason: 'no proxy group',
      );
      expect(refused.dir, isNull);
      final json = encodeNetworkRulesMirror(
        enabled: true,
        defaultAction: DefaultNetworkAction.leaveAsIs,
        rules: const [],
        bundles: const {7: refused},
      );
      expect((jsonDecode(json) as Map)['profiles'], {
        '7': {'refused': 'no proxy group', 'name': 'Work'},
      });
    });
  });

  group('writeNetworkRulesMirror', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('nr_mirror');
    });
    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test(
      'writes commit atomically (last wins) and leave no orphan temp',
      () async {
        // MirrorWriteQueue serializes writes, so the contract is: each write
        // rename-commits its content and cleans up its temp.
        await writeNetworkRulesMirror(dir.path, '{"n":1}');
        await writeNetworkRulesMirror(dir.path, '{"n":2}');
        final file = File(join(dir.path, networkRulesMirrorFileName));
        expect(jsonDecode(await file.readAsString()), {'n': 2});
        final leftovers = dir.listSync().where((e) => e.path.endsWith('.tmp'));
        expect(leftovers, isEmpty, reason: 'no orphan .tmp files left behind');
      },
    );

    test('creates the home dir when it does not exist yet', () async {
      final nested = join(dir.path, 'sub', 'home');
      await writeNetworkRulesMirror(nested, '{"ok":true}');
      expect(
        await File(join(nested, networkRulesMirrorFileName)).exists(),
        true,
      );
    });
  });

  group('bundles', () {
    late Directory home;
    late String cache;
    setUp(() async {
      home = await Directory.systemTemp.createTemp('nr_bundles');
      cache = join(home.path, 'network-rules-cache');
    });
    tearDown(() => home.delete(recursive: true));

    Future<void> bundleDir(String name) async {
      await Directory(join(cache, name)).create(recursive: true);
      await File(
        join(cache, name, networkRulesBundleConfigName),
      ).writeAsString('mode: rule\n');
    }

    String mirror(Map<int, String> dirs) => encodeNetworkRulesMirror(
      enabled: true,
      defaultAction: DefaultNetworkAction.leaveAsIs,
      rules: const [],
      bundles: {
        for (final MapEntry(:key, :value) in dirs.entries)
          key: NetworkRulesBundle(
            dir: value,
            revision: null,
            name: '$key',
            selectedMap: const {},
            accessControl: const {'enable': false},
          ),
      },
    );

    test('the bundles a mirror names are read back', () async {
      expect(await readNetworkRulesMirrorBundles(home.path), isEmpty);
      await writeNetworkRulesMirror(home.path, mirror({7: '7-1', 8: '8-1'}));
      expect(await readNetworkRulesMirrorBundles(home.path), {'7-1', '8-1'});
      await writeNetworkRulesMirror(home.path, '{"profiles": ');
      expect(await readNetworkRulesMirrorBundles(home.path), isEmpty);
    });

    group('publish', () {
      // The Android side's prune (SharedFiles.pruneNetworkRulesBundles).
      Future<void> pruneHere(Set<String> keep) async {
        final dir = Directory(cache);
        if (!dir.existsSync()) return;
        for (final entity in dir.listSync()) {
          if (entity is Directory && keep.contains(basename(entity.path))) {
            continue;
          }
          entity.deleteSync(recursive: true);
        }
      }

      Future<void> publish(
        Map<int, String> dirs, {
        Future<void> Function(List<String> paths)? sync,
        Future<void> Function(Set<String> keep)? prune,
      }) => publishNetworkRulesMirror(
        homeDir: home.path,
        cacheDir: cache,
        content: mirror(dirs),
        bundles: dirs.values.toSet(),
        sync: sync ?? (_) async {},
        prune: prune ?? pruneHere,
      );

      // Every bundle the mirror on disk names is on disk.
      Future<void> expectWhole() async {
        for (final dir in await readNetworkRulesMirrorBundles(home.path)) {
          expect(
            File(join(cache, dir, networkRulesBundleConfigName)).existsSync(),
            isTrue,
            reason: dir,
          );
        }
      }

      test('bundles go on disk before the mirror names them, and are '
          'pruned only once no older mirror can come back', () async {
        await bundleDir('7-1');
        await publish({7: '7-1'});
        await bundleDir('7-2');
        final events = <String>[];
        bool named(String dir) => File(
          join(home.path, networkRulesMirrorFileName),
        ).readAsStringSync().contains(dir);

        await publish(
          {7: '7-2'},
          sync: (paths) async => events.add(
            paths.contains(join(cache, '7-2'))
                ? 'bundle on disk, named: ${named('7-2')}'
                : 'home on disk, named: ${named('7-2')}',
          ),
          prune: (keep) async {
            events.add('prune');
            await pruneHere(keep);
          },
        );

        expect(events, [
          'bundle on disk, named: false',
          'home on disk, named: true',
          'prune',
        ]);
        await expectWhole();
      });

      test(
        'a power loss at any step leaves a mirror whose bundles are there',
        () async {
          for (var at = 1; at <= 3; at++) {
            await Directory(
              cache,
            ).delete(recursive: true).catchError((_) => Directory(cache));
            await bundleDir('7-1');
            await publish({7: '7-1'});
            await bundleDir('7-2');
            var steps = 0;
            Future<void> step() async {
              if (++steps == at) throw const FileSystemException('power loss');
            }

            await expectLater(
              publish(
                {7: '7-2'},
                sync: (_) => step(),
                prune: (keep) async {
                  await step();
                  await pruneHere(keep);
                },
              ),
              throwsA(isA<FileSystemException>()),
              reason: 'step $at',
            );
            await expectWhole();
            // The next publishes prune what this one left, the replaced
            // mirror's bundles a round later.
            await publish({7: '7-2'});
            await publish({7: '7-2'});
            await expectWhole();
            expect(Directory(join(cache, '7-1')).existsSync(), isFalse);
          }
        },
      );

      test('a bundle a switch reads outlives the prune until its turn '
          'ends', () async {
        await bundleDir('7-1');
        await publish({7: '7-1'});
        await bundleDir('7-2');
        await publish({7: '7-2'});
        await bundleDir('7-3');
        // A switch reads 7-2 in a turn of the coordinator, still going.
        final reader = Completer<void>();
        final waiting = Completer<void>();
        final published = publish(
          {7: '7-3'},
          prune: (keep) async {
            waiting.complete();
            await reader.future;
            await pruneHere(keep);
          },
        );
        // The mirror is published; the prune waits for its turn.
        await waiting.future;
        expect(Directory(join(cache, '7-1')).existsSync(), isTrue);
        expect(await readNetworkRulesMirrorBundles(home.path), {'7-3'});

        reader.complete();
        await published;
        final left = Directory(cache).listSync().map((e) => basename(e.path));
        // The replaced mirror's bundle stays a round; the older one goes.
        expect(left.toSet(), {'7-2', '7-3'});
      });
    });
  });

  group('MirrorWriteQueue', () {
    test('coalesces overlapping requests into one trailing run', () async {
      final queue = MirrorWriteQueue();
      final runs = <bool>[];
      final gate = Completer<void>();
      final firstStarted = Completer<void>();

      Future<void> run({required bool rebake}) async {
        final first = runs.isEmpty;
        runs.add(rebake);
        if (first) {
          firstStarted.complete();
          await gate.future;
        }
      }

      final f1 = queue.schedule(run, rebake: false);
      await firstStarted.future; // run #1 is in flight, blocked on the gate.
      final f2 = queue.schedule(run, rebake: false); // queued
      final f3 = queue.schedule(run, rebake: true); // coalesced; asks to rebake
      gate.complete();
      await Future.wait([f1, f2, f3]);

      // Three schedules collapse to two runs: the first, then one trailing run
      // that reads the freshest state, so nothing older can land after it.
      expect(runs, [false, true]); // trailing run inherits f3's rebake flag
    });

    test('runs each non-overlapping request', () async {
      final queue = MirrorWriteQueue();
      var count = 0;
      Future<void> run({required bool rebake}) async => count++;

      await queue.schedule(run, rebake: false);
      await queue.schedule(run, rebake: true);
      expect(count, 2);
    });
  });
}
