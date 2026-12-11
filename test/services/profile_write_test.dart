import 'dart:convert';
import 'dart:io';

import 'package:flint/common/provider_cache.dart';
import 'package:flint/ingest/xray.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _b = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';

// What setting the core up with a config does to the cache.
Future<void> _apply(String providers, Map<String, dynamic> config) async {
  final release = await reserveProviderCache(providers, 1, config);
  await claimProviderCache(providers, 1, config, const [1]);
  release();
}

void main() {
  late Directory dir;
  late File file;
  late List<String> calls;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('profile_write');
    file = File('${dir.path}/1.yaml')..writeAsStringSync('old');
    calls = [];
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<String?> write({
    bool active = true,
    Future<String?> Function()? write,
    Future<List<String>> Function()? built,
    String? refusal,
  }) => writeProfileFile(
    files: [file],
    cache: null,
    write:
        write ??
        () async {
          file.writeAsStringSync('new');
          return null;
        },
    active: () => active,
    checkBuilt: () {
      calls.add('check:${file.readAsStringSync()}');
      return built?.call() ?? Future.value(const []);
    },
    apply: () async {
      calls.add('apply:${file.readAsStringSync()}');
      return refusal;
    },
    restore: () async => calls.add('restore:${file.readAsStringSync()}'),
    onWritten: () => calls.add('written'),
    onPutBack: () => calls.add('put back'),
  );

  test('the profile in use is written and applied', () async {
    expect(await write(), isNull);
    expect(file.readAsStringSync(), 'new');
    expect(calls, ['check:new', 'written', 'apply:new']);
  });

  test('a profile not in use is only written', () async {
    expect(await write(active: false), isNull);
    expect(file.readAsStringSync(), 'new');
    expect(calls, ['check:new', 'written']);
  });

  test('a text the core refuses is not kept', () async {
    expect(await write(write: () async => 'bad rule'), 'bad rule');
    expect(file.readAsStringSync(), 'old');
    expect(calls, isEmpty);
  });

  test('a download that fails leaves the file and the link', () async {
    // The link is stored by onWritten, so it is not reached either.
    expect(await write(write: () => Future.error('HTTP 403')), 'HTTP 403');
    expect(file.readAsStringSync(), 'old');
    expect(calls, isEmpty);
  });

  test('a refused built config leaves what runs alone', () async {
    for (final active in [true, false]) {
      calls.clear();
      expect(
        await write(
          active: active,
          built: () async => [
            if (file.readAsStringSync() == 'new') 'bad override',
          ],
        ),
        'bad override',
      );
      expect(file.readAsStringSync(), 'old');
      expect(calls, ['check:new', 'check:old']);
    }
  });

  test('a failing override script refuses the edit', () async {
    expect(
      await write(
        built: () async =>
            file.readAsStringSync() == 'new' ? throw 'script' : const [],
      ),
      'script',
    );
    expect(file.readAsStringSync(), 'old');
  });

  test(
    'what the running core refuses is taken back, with its reason',
    () async {
      expect(await write(refusal: 'no proxy'), 'no proxy');
      expect(file.readAsStringSync(), 'old');
      expect(calls, [
        'check:new',
        'written',
        'apply:new',
        'put back',
        'restore:old',
      ]);
    },
  );

  group('a text written as the profile', () {
    const before =
        'rules:\n'
        '  - PROCESS-NAME,org.example.a,PROXY\n'
        '  - PROCESS-NAME,org.example.b,PROXY\n';
    const after = 'rules:\n  - PROCESS-NAME,org.example.a,PROXY\n';
    late File released;
    late List<String> changed;

    setUp(() {
      file.writeAsStringSync(before);
      released = File('${dir.path}/released.json');
      changed = [];
    });

    // The app's checked write of a profile, over a core that says
    // [verdict] of the text and [refusal] once it runs it.
    Future<String?> save({
      String verdict = '',
      bool active = false,
      String? refusal,
    }) => saveProfileText(
      file: file,
      releasedApps: released,
      next: after,
      validate: (text) async => verdict,
      save: ({required write, required onWritten, required onPutBack}) =>
          writeProfileFile(
            files: [file],
            cache: null,
            write: write,
            active: () => active,
            checkBuilt: () async => const [],
            apply: () async => refusal,
            restore: () async {},
            onWritten: onWritten,
            onPutBack: onPutBack,
          ),
      onChanged: () => changed.add(file.readAsStringSync()),
    );

    test('the core refuses leaves the file and notes nothing', () async {
      expect(await save(verdict: 'bad rule'), 'bad rule');
      expect(file.readAsStringSync(), before);
      expect(released.existsSync(), isFalse);
      expect(changed, isEmpty);
    });

    test('a profile not in use is written; the apps it lets out are '
        'noted', () async {
      expect(await save(), isNull);
      expect(file.readAsStringSync(), after);
      expect(await decodeReleasedApps(released), {
        'PROCESS-NAME\torg.example.b',
      });
      expect(changed, [after]);
    });

    test('the profile in use is written once the core runs it', () async {
      expect(await save(active: true), isNull);
      expect(file.readAsStringSync(), after);
      expect(await decodeReleasedApps(released), {
        'PROCESS-NAME\torg.example.b',
      });
    });

    test('what the running core refuses is put back, noting nothing', () async {
      expect(await save(active: true, refusal: 'no proxy'), 'no proxy');
      expect(file.readAsStringSync(), before);
      expect(released.existsSync(), isFalse);
      expect(changed, [after, before]);
    });

    test('a file that starts with a byte order mark keeps it', () async {
      // Read as text the mark is gone; written back, the file has it again,
      // so an undo gives the file back byte for byte.
      const bom = [0xEF, 0xBB, 0xBF];
      file.writeAsBytesSync([...bom, ...utf8.encode(before)]);
      expect(await save(), isNull);
      expect(file.readAsBytesSync(), [...bom, ...utf8.encode(after)]);
    });
  });

  test('every file of the profile comes back', () async {
    final other = File('${dir.path}/originals.yaml')
      ..writeAsStringSync('old other');
    final third = File('${dir.path}/none.yaml');
    final refusal = await writeProfileFile(
      files: [file, other, third],
      cache: null,
      write: () async {
        for (final f in [file, other, third]) {
          f.writeAsStringSync('new');
        }
        return null;
      },
      active: () => true,
      checkBuilt: () async => const [],
      apply: () async => 'no',
      restore: () async {},
      onWritten: () {},
      onPutBack: () {},
    );
    expect(refusal, 'no');
    expect(file.readAsStringSync(), 'old');
    expect(other.readAsStringSync(), 'old other');
    expect(third.existsSync(), isFalse);
  });

  test('a refused first file leaves none behind', () async {
    file.deleteSync();
    expect(await write(built: () async => ['bad']), 'bad');
    expect(file.existsSync(), isFalse);
  });

  test('a profile that was broken before can be mended bit by bit', () async {
    Future<List<String>> built() async => file.readAsStringSync() == 'new'
        ? const ['second']
        : const ['first', 'second'];
    expect(await write(active: false, built: built), isNull);
    expect(file.readAsStringSync(), 'new');
  });

  test('a refused file comes back with the servers it ran with', () async {
    const oldConfig = <String, dynamic>{
      'proxy-providers': {
        'sub': {'type': 'file', 'path': 'x/providers/proxies/$_a'},
        'same': {'type': 'file', 'path': 'x/providers/proxies/$_b'},
      },
    };
    // The same subscription as `same`, now with other servers.
    const newConfig = <String, dynamic>{
      'proxy-providers': {
        'same': {'type': 'file', 'path': 'x/providers/proxies/$_b'},
      },
    };
    final providers = '${dir.path}/x/providers';
    File cached(String name) => File('$providers/proxies/$name');
    cached(_a)
      ..createSync(recursive: true)
      ..writeAsStringSync('nodes a');
    cached('$_a.remarks.json').writeAsStringSync('remarks a');
    cached(_b).writeAsStringSync('nodes b');
    await _apply(providers, oldConfig);

    final refusal = await writeProfileFile(
      files: [file],
      cache: await holdProviderCache(providers, 1),
      write: () async {
        file.writeAsStringSync('new');
        return null;
      },
      active: () => true,
      checkBuilt: () async => const [],
      apply: () async {
        cached(_b).writeAsStringSync('other nodes');
        await _apply(providers, newConfig);
        return 'no proxy';
      },
      // The source is out of reach: only the cache has the servers.
      restore: () async {
        expect(cached(_a).readAsStringSync(), 'nodes a');
        expect(cached('$_a.remarks.json').readAsStringSync(), 'remarks a');
        expect(cached(_b).readAsStringSync(), 'nodes b');
        await _apply(providers, oldConfig);
      },
      onWritten: () {},
      onPutBack: () {},
    );
    expect(refusal, 'no proxy');
    expect(cached(_a).readAsStringSync(), 'nodes a');

    // A kept change lets them go with the next sweep.
    await _apply(providers, newConfig);
    expect(cached(_a).existsSync(), isFalse);
  });

  group('what the rules refer to', () {
    Map<String, dynamic> config(
      List<String> rules, [
      Map<String, List<String>> scenarios = const {},
    ]) => {
      'proxies': [
        {'name': 7, 'type': 'direct'},
      ],
      'proxy-groups': [
        {
          'name': 'PROXY',
          'type': 'url-test',
          'use': ['sub'],
        },
      ],
      'rule-providers': {
        'list': {'type': 'http', 'behavior': 'domain'},
      },
      'sub-rules': scenarios,
      'rules': rules,
    };

    Future<List<String>> missing(
      Map<String, dynamic> config, {
      List<RemarkGroup>? remarks,
    }) async {
      await addRemarkGroups(
        config,
        splits: () async => remarks != null,
        convert: (c) async => injectRemarkGroups(c, 'sub', remarks!),
      );
      return missingInConfig(config, encode: (c) async => jsonEncode(c));
    }

    test(
      'a group, a list or a scenario rule that leads nowhere is named',
      () async {
        expect(await missing(config(['DOMAIN,a.example,Gone'])), [
          'proxy [Gone] not found',
        ]);
        expect(
          await missing(
            config(
              ['MATCH,PROXY'],
              {
                's': ['MATCH,Gone'],
              },
            ),
          ),
          ['proxy [Gone] not found'],
        );
        expect(
          await missing(
            config([
              'RULE-SET,missing,PROXY',
              'AND,((RULE-SET,lost),(NETWORK,UDP)),PROXY',
              'MATCH,PROXY',
            ]),
          ),
          ['rule set [missing] not found', 'rule set [lost] not found'],
        );
      },
    );

    test('groups, nodes, policies, lists and scenarios are there', () async {
      expect(
        await missing(
          config(
            [
              'DOMAIN,a.example,PROXY',
              'DOMAIN,b.example,7',
              'DOMAIN,c.example,PASS-RULE',
              'RULE-SET,list,DIRECT',
              'SUB-RULE,(DOMAIN,d.example),s',
              'MATCH,REJECT-DROP',
            ],
            {
              's': ['MATCH,DIRECT'],
            },
          ),
        ),
        isEmpty,
      );
    });

    test('groups a subscription is split into count, others do not', () async {
      const remarks = [(label: 'Paris', slug: 'sub-r00', count: 2)];
      final rules = [
        'DOMAIN,a.example,Paris',
        'DOMAIN,b.example,Work',
        'MATCH,PROXY',
      ];
      expect(await missing(config(rules), remarks: remarks), [
        'proxy [Work] not found',
      ]);
      expect(
        await missing(
          config(['DOMAIN,a.example,Paris', 'MATCH,PROXY']),
          remarks: remarks,
        ),
        isEmpty,
      );
      // A converted subscription that is not split makes no groups.
      expect(await missing(config(rules)), [
        'proxy [Paris] not found',
        'proxy [Work] not found',
      ]);
    });

    test('only a subscription by remark is split', () {
      ProviderSpec spec(Object? xray) =>
          ProviderSpec({'type': 'http', 'xray': xray});
      expect(splitsByRemark(spec({'groups': 'by-remark'})), isTrue);
      expect(splitsByRemark(spec({'groups': 'flat'})), isFalse);
      expect(splitsByRemark(spec(null)), isFalse);
    });

    test('a profile not in use is refused for a group it lost', () async {
      final refusal = await writeProfileFile(
        files: [file],
        cache: null,
        write: () async {
          file.writeAsStringSync('new');
          return null;
        },
        active: () => false,
        checkBuilt: () => missing(
          config([
            if (file.readAsStringSync() == 'new') 'DOMAIN,a.example,Work',
            'MATCH,PROXY',
          ]),
          remarks: const [(label: 'Paris', slug: 'sub-r00', count: 2)],
        ),
        apply: () => fail('not in use'),
        restore: () => fail('not in use'),
        onWritten: () => fail('not kept'),
        onPutBack: () {},
      );
      expect(refusal, 'proxy [Work] not found');
      expect(file.readAsStringSync(), 'old');
    });
  });

  test('looking at a refused edit leaves the cached servers alone', () async {
    final nodes = File('${dir.path}/nodes')..writeAsStringSync('Paris nodes');
    final groups = File('${dir.path}/nodes.remarks.json')
      ..writeAsStringSync('Paris');
    late String used;
    final refusal = await writeProfileFile(
      files: [file],
      cache: null,
      write: () async {
        file.writeAsStringSync('new');
        return null;
      },
      active: () => true,
      checkBuilt: () async {
        final config = <String, dynamic>{
          'proxy-providers': {
            'sub': <String, dynamic>{'type': 'http', 'path': nodes.path},
          },
          'rules': [
            if (file.readAsStringSync() == 'new') 'RULE-SET,missing,DIRECT',
          ],
        };
        await addRemarkGroups(
          config,
          splits: () async => true,
          // The subscription has lost Paris since.
          convert: (c) async {
            final providers = c['proxy-providers'] as Map<String, dynamic>;
            used = (providers['sub'] as Map<String, dynamic>)['path'] as String;
            // What is cached is there to fall back on.
            expect(File(used).readAsStringSync(), 'Paris nodes');
            expect(File('$used.remarks.json').readAsStringSync(), 'Paris');
            File(used).writeAsStringSync('Oslo nodes');
            File('$used.remarks.json').writeAsStringSync('Oslo');
          },
        );
        return missingInConfig(config, encode: (c) async => jsonEncode(c));
      },
      apply: () => fail('refused before'),
      restore: () => fail('refused before'),
      onWritten: () => fail('refused before'),
      onPutBack: () {},
    );
    expect(refusal, 'rule set [missing] not found');
    expect(nodes.readAsStringSync(), 'Paris nodes');
    expect(groups.readAsStringSync(), 'Paris');
    expect(File(used).parent.existsSync(), isFalse);
  });

  test('a conversion that fails cleans up after itself too', () async {
    final provider = <String, dynamic>{'path': '${dir.path}/nodes'};
    late String used;
    await expectLater(
      withScratchProviders<void>(
        {
          'proxy-providers': {'sub': provider},
        },
        () async {
          used = provider['path'] as String;
          throw 'offline';
        },
      ),
      throwsA('offline'),
    );
    expect(File(used).parent.existsSync(), isFalse);
    expect(provider['path'], '${dir.path}/nodes');
  });

  group('what the core says', () {
    Future<String?> run({Object? error, int? applied = 1, int? current = 1}) =>
        runOnCore(
          1,
          setup: () async {
            if (error != null) throw error;
          },
          currentId: () => current,
          appliedId: () async => applied,
          geoRefusal: 'geo',
        );

    test('a profile it runs is accepted', () async {
      expect(await run(), isNull);
    });

    test(
      'its refusal is the answer, though it never ran the profile',
      () async {
        expect(
          await run(error: 'rule set [missing] not found', applied: null),
          'rule set [missing] not found',
        );
        expect(await run(applied: null), 'geo');
      },
    );

    test('a profile picked meanwhile is not the edit to blame', () async {
      expect(await run(applied: 2, current: 2), isNull);
    });
  });

  group('the whole set of problems', () {
    // A file and the problems of the config it builds, as the editor checks
    // them: every one, not the first.
    Map<String, List<String>> problems = {};
    Future<String?> save(String next) => writeProfileFile(
      files: [file],
      cache: null,
      write: () async {
        file.writeAsStringSync(next);
        return null;
      },
      active: () => false,
      checkBuilt: () async => problems[file.readAsStringSync()] ?? const [],
      apply: () => fail('not running'),
      restore: () => fail('not running'),
      onWritten: () {},
      onPutBack: () {},
    );

    test('a new problem beside an old one is refused', () async {
      file.writeAsStringSync('broken filter');
      problems = {
        'broken filter': ['filter'],
        'broken filter, rule to Gone': ['filter', 'Gone'],
      };
      expect(await save('broken filter, rule to Gone'), 'Gone');
      expect(file.readAsStringSync(), 'broken filter');
    });

    test('one of two problems is mended on its own', () async {
      file.writeAsStringSync('two bad nodes');
      problems = {
        'two bad nodes': ['node a', 'node b'],
        'one bad node': ['node b'],
      };
      expect(await save('one bad node'), isNull);
      expect(file.readAsStringSync(), 'one bad node');
    });
  });

  group('groups of a subscription split by remarks', () {
    Map<String, dynamic> config(List<String> rules) => {
      'proxy-groups': [
        {
          'name': 'VPN',
          'type': 'select',
          'proxies': ['DIRECT'],
        },
      ],
      'rules': rules,
    };

    test('are not converted when nothing is missing', () async {
      var converted = 0;
      await addRemarkGroups(
        config(['MATCH,VPN']),
        splits: () async => true,
        convert: (_) async => converted++,
      );
      expect(converted, 0);
    });

    test('count for a rule that names one', () async {
      final c = config(['DOMAIN,a.example,Paris', 'MATCH,VPN']);
      await addRemarkGroups(
        c,
        splits: () async => true,
        convert: (c) async => (c['proxy-groups'] as List).add({
          'name': 'Paris',
          'type': 'select',
          'proxies': ['DIRECT'],
        }),
      );
      expect(missingReferences(c), isEmpty);
    });
  });

  test(
    'a save that mends one of two circles through a group is kept',
    () async {
      Map<String, dynamic> config(Map<String, List<String>> g) => {
        'proxy-groups': [
          for (final MapEntry(:key, :value) in g.entries)
            {'name': key, 'type': 'select', 'proxies': value},
        ],
      };
      final files = {
        'two circles': config({
          'A': ['B'],
          'B': ['A', 'C'],
          'C': ['A'],
        }),
        'one circle': config({
          'A': ['B'],
          'B': ['C'],
          'C': ['A'],
        }),
      };
      file.writeAsStringSync('two circles');
      final refusal = await writeProfileFile(
        files: [file],
        cache: null,
        write: () async {
          file.writeAsStringSync('one circle');
          return null;
        },
        active: () => false,
        checkBuilt: () async => [
          for (final c in allCycles(files[file.readAsStringSync()]!))
            c.join(' → '),
        ],
        apply: () => fail('not running'),
        restore: () => fail('not running'),
        onWritten: () {},
        onPutBack: () {},
      );
      expect(refusal, isNull);
      expect(file.readAsStringSync(), 'one circle');
    },
  );
}
