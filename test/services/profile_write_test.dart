import 'dart:io';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late File file;
  late List<String> calls;

  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
    dir = Directory.systemTemp.createTempSync('profile_write');
    file = File('${dir.path}/1.yaml')..writeAsStringSync('old');
    calls = [];
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<String?> write({
    bool active = true,
    String invalid = '',
    Future<String?> Function()? built,
    bool accepted = true,
  }) => writeProfileFile(
    file: file,
    next: 'new',
    active: active,
    validate: (_) async => invalid,
    checkBuilt: () {
      calls.add('check:${file.readAsStringSync()}');
      return built?.call() ?? Future.value();
    },
    apply: () async {
      calls.add('apply:${file.readAsStringSync()}');
      return accepted;
    },
    restore: () async => calls.add('restore:${file.readAsStringSync()}'),
    onWritten: () => calls.add('written'),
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

  test('a text the core refuses is not written', () async {
    expect(await write(invalid: 'bad rule'), 'bad rule');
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

  test('a config the running core refuses is taken back', () async {
    expect(await write(accepted: false), isNotEmpty);
    expect(file.readAsStringSync(), 'old');
    expect(calls, [
      'check:new',
      'written',
      'apply:new',
      'written',
      'restore:old',
    ]);
  });

  test('a refused first file leaves none behind', () async {
    file.deleteSync();
    expect(await write(built: () async => 'bad'), 'bad');
    expect(file.existsSync(), isFalse);
  });
}
