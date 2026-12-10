import 'package:flint/common/constant.dart';
import 'package:flint/common/preferences.dart';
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
}
