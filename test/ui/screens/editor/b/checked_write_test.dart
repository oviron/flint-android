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
    validateBuilt: validateBuilt ?? () async => '',
    apply: applyResults == null ? null : () async => applyResults[applies++],
    changedMeanwhile: 'changed',
    applyRefused: 'refused to start',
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
}
