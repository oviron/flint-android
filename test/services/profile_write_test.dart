import 'dart:io';

import 'package:flint/services/profile_write.dart';
import 'package:flutter_test/flutter_test.dart';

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
    Future<String?> Function()? built,
    String? refusal,
  }) => writeProfileFile(
    file: file,
    write:
        write ??
        () async {
          file.writeAsStringSync('new');
          return null;
        },
    active: () => active,
    checkBuilt: () {
      calls.add('check:${file.readAsStringSync()}');
      return built?.call() ?? Future.value();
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
    expect(calls, ['written']);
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
    expect(await write(built: () async => 'bad override'), 'bad override');
    expect(file.readAsStringSync(), 'old');
    expect(calls, ['check:new']);
  });

  test('a failing override script refuses the edit', () async {
    expect(await write(built: () => Future.error('script')), 'script');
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
    expect(await write(built: () async => 'bad'), 'bad');
    expect(file.existsSync(), isFalse);
  });

  group('rule targets', () {
    String config(String rules, [String rest = '']) =>
        'proxies: [{name: 7, type: direct}]\n'
        'proxy-groups: [{name: PROXY, type: select, proxies: [DIRECT]}]\n'
        '$rest'
        'rules:\n$rules';

    test('a rule to a group that is not there is found', () {
      expect(
        danglingTargetIn(config('  - DOMAIN,a.example,Gone\n')),
        'proxy [Gone] not found',
      );
      expect(
        danglingTargetIn(
          config('  - MATCH,PROXY\n', 'sub-rules: {s: ["MATCH,Gone"]}\n'),
        ),
        'proxy [Gone] not found',
      );
    });

    test('groups, nodes, policies and scenarios are there', () {
      expect(
        danglingTargetIn(
          config(
            '  - DOMAIN,a.example,PROXY\n'
                '  - DOMAIN,b.example,7\n'
                '  - DOMAIN,c.example,PASS-RULE\n'
                '  - SUB-RULE,(DOMAIN,d.example),s\n'
                '  - MATCH,REJECT-DROP\n',
            'sub-rules: {s: ["MATCH,DIRECT"]}\n',
          ),
        ),
        isNull,
      );
    });
  });
}
