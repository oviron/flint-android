import 'package:flint/common/constant.dart';
import 'package:flint/common/migration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('migrateFindProcessMode', () {
    Map<String, Object?> config(String? mode) => {
      'patchClashConfig': {'mixed-port': 7890, 'find-process-mode': ?mode},
    };

    test('moves the old always default to strict', () {
      final map = config('always');
      migrateFindProcessMode(map);
      expect((map['patchClashConfig'] as Map)['find-process-mode'], 'strict');
    });

    test('keeps an explicit off', () {
      final map = config('off');
      migrateFindProcessMode(map);
      expect((map['patchClashConfig'] as Map)['find-process-mode'], 'off');
    });

    test('tolerates a config without the key or the section', () {
      final map = config(null);
      migrateFindProcessMode(map);
      expect(map['patchClashConfig'], {'mixed-port': 7890});

      final empty = <String, Object?>{};
      migrateFindProcessMode(empty);
      expect(empty, isEmpty);
    });
  });

  group('migrateBackupConfig', () {
    Map<String, Object?> backup(Object? version) => {
      'version': ?version,
      'patchClashConfig': {'find-process-mode': 'always'},
    };

    String? mode(Map<String, Object?> map) =>
        (map['patchClashConfig'] as Map)['find-process-mode'] as String?;

    test('moves always to strict in a backup written before version 2', () {
      for (final version in [null, 0, 1]) {
        final map = backup(version);
        migrateBackupConfig(map);
        expect(mode(map), 'strict', reason: 'version $version');
      }
    });

    test('keeps always chosen in a backup from version 2 on', () {
      final map = backup(2);
      migrateBackupConfig(map);
      expect(mode(map), 'always');
    });
  });

  group('migrateLegacyAccent', () {
    Map<String, Object?> config(int? accent, [List<int>? colors]) => {
      'themeProps': {'primaryColor': accent, 'primaryColors': ?colors},
    };

    Map<Object?, Object?> theme(Map<String, Object?> map) =>
        map['themeProps']! as Map<Object?, Object?>;

    test('moves the old default accent and swatch to coral', () {
      final map = config(legacyDefaultPrimaryColor, [
        0xFF795548,
        legacyDefaultPrimaryColor,
      ]);
      migrateLegacyAccent(map);
      expect(theme(map)['primaryColor'], defaultPrimaryColor);
      expect(theme(map)['primaryColors'], [0xFF795548, defaultPrimaryColor]);
    });

    test('keeps a picked accent and the wallpaper colour', () {
      final picked = config(0xFF03A9F4);
      migrateLegacyAccent(picked);
      expect(theme(picked)['primaryColor'], 0xFF03A9F4);

      final wallpaper = config(null);
      migrateLegacyAccent(wallpaper);
      expect(theme(wallpaper)['primaryColor'], isNull);
    });

    test('does not repeat coral in the swatches', () {
      final map = config(legacyDefaultPrimaryColor, [
        defaultPrimaryColor,
        legacyDefaultPrimaryColor,
      ]);
      migrateLegacyAccent(map);
      expect(theme(map)['primaryColors'], [defaultPrimaryColor]);
    });

    test('a backup written before version 3 gets it, a newer one does not', () {
      final old = {'version': 2, ...config(legacyDefaultPrimaryColor)};
      migrateBackupConfig(old);
      expect(theme(old)['primaryColor'], defaultPrimaryColor);

      final fresh = {'version': 3, ...config(legacyDefaultPrimaryColor)};
      migrateBackupConfig(fresh);
      expect(theme(fresh)['primaryColor'], legacyDefaultPrimaryColor);
    });
  });
}
