import 'package:flint/common/constant.dart';
import 'package:flint/common/migration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isSupportedBackupConfig', () {
    test('takes a backup of any Flint release', () {
      for (final version in [oldestSupportedVersion, preferencesVersion]) {
        expect(isSupportedBackupConfig({'version': version}), isTrue);
      }
    });

    test('refuses a FlClash backup: no version, 0 or 1', () {
      for (final version in [null, 0, 1, '2']) {
        expect(
          isSupportedBackupConfig({'version': ?version}),
          isFalse,
          reason: 'version $version',
        );
      }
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
