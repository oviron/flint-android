import 'dart:async';

import 'package:flint/common/constant.dart';
import 'package:flint/common/preferences.dart';
import 'package:flint/common/print.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences store;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    store = (await preferences.sharedPreferencesCompleter.future)!;
  });

  setUp(() async => store.clear());

  test('an update cache that does not read is none, and logged', () async {
    final logged = <String>[];
    commonPrint.attach((text, level) {
      if (level == LogLevel.warning) logged.add(text);
    });
    addTearDown(() => commonPrint.attach(null));
    await store.setString('appUpdateCache', '[1, 2]');
    expect(await preferences.getAppUpdateCache(), isNull);
    expect(logged.single, startsWith('update cache unreadable'));
  });

  test('no config is absent: a fresh install gets the defaults', () async {
    expect(await preferences.getConfigMap(), isNull);
  });

  test('a config that decodes is returned as is', () async {
    await store.setString(configKey, '{"currentProfileId":3}');
    expect(await preferences.getConfigMap(), {'currentProfileId': 3});
    expect(store.getString(damagedConfigKey), isNull);
  });

  for (final raw in ['{"currentProfileId":', '[1, 2]', '"text"']) {
    test('a config that does not decode is damaged and kept: $raw', () async {
      await store.setString(configKey, raw);
      await expectLater(
        preferences.getConfigMap(),
        throwsA(isA<DamagedLocalData>()),
      );
      expect(store.getString(configKey), raw);
      expect(store.getString(damagedConfigKey), raw);
    });
  }

  group('a restore holding the settings', () {
    const before = Config(currentProfileId: 1, themeProps: defaultThemeProps);
    const restored = Config(currentProfileId: 2, themeProps: defaultThemeProps);

    Future<int?> storedProfile() async =>
        (await preferences.getConfig())?.currentProfileId;

    test(
      'starts after the save in flight and keeps out the saves after',
      () async {
        final inFlight = preferences.saveConfig(before);
        final events = <String>[];
        final freed = Completer<void>();
        final hold = preferences.holdConfig(() async {
          events.add('held: ${await storedProfile()}');
          // A save set off before the restore, read with the old settings.
          expect(await preferences.saveConfig(before), isFalse);
          unawaited(
            preferences.whenConfigFree().then((_) {
              events.add('free');
              freed.complete();
            }),
          );
          expect(await preferences.saveHeldConfig(restored), isTrue);
          events.add('restored');
        });
        expect(await inFlight, isTrue);
        await hold;
        await freed.future;

        expect(events, ['held: 1', 'restored', 'free']);
        expect(await storedProfile(), 2);
        // Free again: a save keeps what it is given.
        expect(await preferences.saveConfig(restored), isTrue);
      },
    );
  });
}
