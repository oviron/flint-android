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
    );
    expect(restored.appSettingProps.crashReports, isFalse);
    expect(restored.appSettingProps.usageStats, isNull);
    expect(restored.davProps?.user, 'me');
  });
}
