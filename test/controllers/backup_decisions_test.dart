import 'dart:convert';

import 'package:flint/controllers/backup_controller.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// What a backup carries of the settings, and what a restore keeps of this
// install's.
void main() {
  const config = Config(
    themeProps: defaultThemeProps,
    davProps: DAVProps(uri: 'https://dav.example', user: 'me', password: 'pw'),
    appSettingProps: AppSettingProps(crashReports: true, usageStats: true),
  );

  // As the archive holds it.
  Map<String, Object?> written(Map<String, Object?> map) =>
      json.decode(json.encode(map)) as Map<String, Object?>;

  test('without the WebDAV login asked for, the backup leaves it out', () {
    final map = written(
      backupConfigMap(config, version: 5, includeDavCreds: false),
    );
    final dav = map['davProps']! as Map;
    expect(
      (dav['uri'], dav['user'], dav['password']),
      ('https://dav.example', '', ''),
    );
    expect(map['version'], 5);
  });

  test('asked for, it carries the login', () {
    final map = written(
      backupConfigMap(config, version: 5, includeDavCreds: true),
    );
    final dav = map['davProps']! as Map;
    expect((dav['user'], dav['password']), ('me', 'pw'));
  });

  test('the answer about reports stays with this install both ways', () {
    final map = written(
      backupConfigMap(config, version: 5, includeDavCreds: false),
    );
    final app = map['appSettingProps']! as Map;
    expect((app['crashReports'], app['usageStats']), (null, null));

    final restored = restoredConfig(
      written(config.toJson()),
      local: const AppSettingProps(crashReports: false, usageStats: null),
      localDav: null,
    );
    expect(restored.appSettingProps.crashReports, isFalse);
    expect(restored.appSettingProps.usageStats, isNull);
    expect(restored.davProps?.user, 'me');
  });

  test('a backup without the WebDAV login keeps the one in use', () {
    const here = DAVProps(
      uri: 'https://dav.example',
      user: 'me',
      password: 'pw',
    );
    final archive = written(
      backupConfigMap(config, version: 5, includeDavCreds: false),
    );

    final restored = restoredConfig(
      archive,
      local: const AppSettingProps(),
      localDav: here,
    );

    expect(restored.davProps, here);
  });

  test('one with the login brings it, and none here takes the archive\'s '
      'server', () {
    const here = DAVProps(
      uri: 'https://old.example',
      user: 'old',
      password: 'o',
    );
    final withLogin = written(
      backupConfigMap(config, version: 5, includeDavCreds: true),
    );
    expect(
      restoredConfig(
        withLogin,
        local: const AppSettingProps(),
        localDav: here,
      ).davProps,
      config.davProps,
    );

    final without = written(
      backupConfigMap(config, version: 5, includeDavCreds: false),
    );
    expect(
      restoredConfig(
        without,
        local: const AppSettingProps(),
        localDav: null,
      ).davProps?.uri,
      'https://dav.example',
    );
  });
}
