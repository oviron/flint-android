import 'package:flint/profile_routing/checked_write.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String file;
  late List<String> writes;
  late int applies;

  setUp(() {
    file = 'old';
    writes = [];
    applies = 0;
  });

  Future<String?> run({
    Future<String> Function(String text)? validate,
    Map<dynamic, dynamic> built = const {},
    Future<String> Function()? validateBuilt,
    List<bool>? applyResults,
    Future<String> Function()? read,
  }) => checkedProfileWrite(
    previous: 'old',
    next: 'new',
    read: read ?? () async => file,
    validate: validate ?? (_) async => '',
    write: (text) async {
      writes.add(text);
      file = text;
    },
    build: () async => built,
    describe: (problem) => '${problem.runtimeType}',
    validateBuilt: (_) async => validateBuilt?.call() ?? '',
    apply: applyResults == null ? null : () async => applyResults[applies++],
    changedMeanwhile: 'changed',
    applyRefused: 'refused to start',
    keptNewer: 'kept the newer file',
  );

  test('a file the core refuses is not written', () async {
    expect(await run(validate: (_) async => 'bad file'), 'bad file');
    expect(writes, isEmpty);
  });

  test('a file whose built config the core refuses is put back', () async {
    expect(
      await run(validateBuilt: () async => 'proxy group not found: VPN'),
      'proxy group not found: VPN',
    );
    expect(writes, ['new', 'old']);
  });

  test('a build that throws (a script error) is a refusal too', () async {
    expect(
      await run(validateBuilt: () async => throw StateError('script failed')),
      contains('script failed'),
    );
    expect(file, 'old');
  });

  test('a start that fails puts the previous file back and runs it', () async {
    expect(await run(applyResults: [false, true]), 'refused to start');
    expect(writes, ['new', 'old']);
    expect(applies, 2);
  });

  test('a file changed on disk meanwhile is not overwritten', () async {
    expect(await run(read: () async => 'updated by a subscription'), 'changed');
    expect(writes, isEmpty);
  });

  test('a file the core takes and starts is written once', () async {
    expect(await run(applyResults: [true]), isNull);
    expect(writes, ['new']);
    expect(applies, 1);
  });

  test('a setting the core cannot start is put back and run again', () async {
    final log = <String>[];
    final runs = await applyOrRevert(
      apply: () async {
        log.add('apply');
        return false;
      },
      revert: () async => log.add('revert'),
      applyAgain: () async => log.add('apply previous'),
    );
    expect(runs, isFalse);
    expect(log, ['apply', 'revert', 'apply previous']);
  });

  test('a setting that starts is kept', () async {
    var reverted = false;
    final runs = await applyOrRevert(
      apply: () async => true,
      revert: () async => reverted = true,
      applyAgain: () async {},
    );
    expect(runs, isTrue);
    expect(reverted, isFalse);
  });

  test('a rollback keeps a file updated after this save', () async {
    final error = await checkedProfileWrite(
      previous: 'old',
      next: 'new',
      read: () async => file,
      validate: (_) async => '',
      write: (text) async {
        writes.add(text);
        file = text;
      },
      build: () async => {},
      describe: (problem) => '$problem',
      validateBuilt: (_) async => '',
      apply: () async {
        applies++;
        // A subscription update lands while the core starts the save.
        file = 'updated by a subscription';
        return false;
      },
      changedMeanwhile: 'changed',
      applyRefused: 'refused to start',
      keptNewer: 'kept the newer file',
    );
    expect(error, 'kept the newer file');
    expect(file, 'updated by a subscription');
    expect(writes, ['new']);
    expect(applies, 1);
  });

  for (final (name, built, refused) in [
    (
      'a rule with no target',
      {
        'rules': ['MATCH,'],
      },
      'BadRule',
    ),
    (
      'a target nothing is called',
      {
        'rules': ['MATCH,VNP'],
      },
      'MissingName',
    ),
    (
      'a node the core refuses',
      {
        'proxies': [
          {'name': 'n', 'type': 'ss', 'server': 's.example', 'port': 1},
        ],
      },
      'BadNode',
    ),
    (
      'an IP list DNS uses',
      {
        'dns': {
          'fake-ip-filter': ['rule-set:nets'],
        },
        'rule-providers': {
          'nets': {'behavior': 'ipcidr'},
        },
      },
      'BadListKind',
    ),
  ]) {
    test('$name puts the file of a profile not running back', () async {
      expect(await run(built: built), refused);
      expect(writes, ['new', 'old']);
    });

    test('$name is not started on the running profile', () async {
      expect(await run(built: built, applyResults: [true]), refused);
      expect(applies, 0);
      expect(file, 'old');
    });
  }
}
