import 'package:flint/profile_routing/checked_write.dart';
import 'package:flutter_test/flutter_test.dart';

// The write itself (check, write, start, put back) is the editor's one path,
// `writeProfileFile`, tested in test/services/profile_write_test.dart; here
// are what it asks of a built config and the way back for a setting.
void main() {
  Future<String> refusal(
    Map<dynamic, dynamic> built, {
    Future<String> Function()? validate,
  }) => configRefusal(
    build: () async => built,
    describe: (problem) => '${problem.runtimeType}',
    validate: (_) async => validate?.call() ?? '',
  );

  test('a config the core refuses is refused with its words', () async {
    expect(
      await refusal(const {}, validate: () async => 'proxy group not found'),
      'proxy group not found',
    );
  });

  test('a build that throws (a script error) is a refusal too', () async {
    expect(
      await configRefusal(
        build: () async => throw StateError('script failed'),
        describe: (problem) => '$problem',
        validate: (_) async => '',
      ),
      contains('script failed'),
    );
  });

  test('a config the core takes is no refusal', () async {
    expect(await refusal(const {}), isEmpty);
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
    test('$name is found before the core is asked', () async {
      var asked = false;
      expect(
        await refusal(
          built,
          validate: () async {
            asked = true;
            return '';
          },
        ),
        refused,
      );
      expect(asked, isFalse);
    });
  }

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
}
