import 'dart:io';

import 'package:flint/common/provider_cache.dart';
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
    file: file,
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
    final legacy = File('$providers/1/old')..createSync(recursive: true);
    await _apply(providers, oldConfig);
    legacy.createSync(recursive: true);

    final refusal = await writeProfileFile(
      file: file,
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
        expect(legacy.existsSync(), isTrue);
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
    expect(legacy.existsSync(), isFalse);
  });

  group('rule targets', () {
    String config(String rules, [String rest = '']) =>
        'proxies: [{name: 7, type: direct}]\n'
        'proxy-groups: [{name: PROXY, type: select, proxies: [DIRECT]}]\n'
        '$rest'
        'rules:\n$rules';

    test('a rule to a group that is not there is found', () {
      expect(danglingTargetsIn(config('  - DOMAIN,a.example,Gone\n')), [
        'proxy [Gone] not found',
      ]);
      expect(
        danglingTargetsIn(
          config('  - MATCH,PROXY\n', 'sub-rules: {s: ["MATCH,Gone"]}\n'),
        ),
        ['proxy [Gone] not found'],
      );
    });

    test('groups, nodes, policies and scenarios are there', () {
      expect(
        danglingTargetsIn(
          config(
            '  - DOMAIN,a.example,PROXY\n'
                '  - DOMAIN,b.example,7\n'
                '  - DOMAIN,c.example,PASS-RULE\n'
                '  - SUB-RULE,(DOMAIN,d.example),s\n'
                '  - MATCH,REJECT-DROP\n',
            'sub-rules: {s: ["MATCH,DIRECT"]}\n',
          ),
        ),
        isEmpty,
      );
    });
  });
}
