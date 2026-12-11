import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'controller_harness.dart';

// A profile's file is written only once the check it is handed takes it;
// the model reaches no core of its own.
void main() {
  setUpHome();

  final bytes = Uint8List.fromList(utf8.encode('proxies: []\n'));
  const profile = Profile(
    id: 7,
    label: 'New',
    autoUpdateDuration: Duration.zero,
  );

  test('a refused file is not written, and says why', () async {
    // Whichever test runs first.
    await File(await appPath.getProfilePath('7')).safeDelete();
    await expectLater(
      profile.saveFile(
        bytes,
        lane: SerialQueue(),
        validate: (_) async => 'bad rule',
      ),
      throwsA('bad rule'),
    );
    expect(File(await appPath.getProfilePath('7')).existsSync(), isFalse);
  });

  test('a taken one is written', () async {
    final checked = <String>[];
    await profile.saveFile(
      bytes,
      lane: SerialQueue(),
      validate: (path) async {
        checked.add(path);
        return '';
      },
    );
    expect(checked, hasLength(1));
    expect(
      File(await appPath.getProfilePath('7')).readAsStringSync(),
      'proxies: []\n',
    );
  });
}
