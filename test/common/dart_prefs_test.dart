import 'dart:convert';
import 'dart:io';

import 'package:flint/common/preferences.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The Android side reads what these calls store (DartPrefs.kt). Both sides
// check against test/fixtures/dart_prefs.json: a key renamed here alone
// fails this test, one renamed there alone fails DartPrefsTest.kt.
void main() {
  late SharedPreferences store;
  final stored =
      (json.decode(File('test/fixtures/dart_prefs.json').readAsStringSync())
              as Map<String, Object?>)['stored']!
          as Map<String, Object?>;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    store = (await preferences.sharedPreferencesCompleter.future)!;
  });

  setUp(() async => store.clear());

  test(
    'the keys the Android side reads are the ones Preferences writes',
    () async {
      await preferences.saveConfig(
        const Config(currentProfileId: 3, themeProps: defaultThemeProps),
      );
      await preferences.setVersion(4);
      await preferences.saveShareState(
        const SharedState(
          stopTip: 'Stop',
          startTip: 'Start',
          currentProfileName: 'Home',
          stopText: 'STOP',
        ),
      );
      await preferences.setHwid('hwid-1');
      await preferences.setInboundAuth('flint:secret');
      await preferences.saveGroupsSnapshot(7, const []);

      expect(store.getKeys(), stored.keys.toSet());
      expect(store.getInt('version'), stored['version']);
      expect(store.getString('happHwid'), stored['happHwid']);
      expect(store.getString('inboundAuth'), stored['inboundAuth']);
      expect(store.getString('groupsSnapshot.7'), stored['groupsSnapshot.7']);
      final config = json.decode(store.getString('config')!) as Map;
      expect(config['currentProfileId'], 3);
      final sharedState = json.decode(store.getString('sharedState')!) as Map;
      final expected =
          json.decode(stored['sharedState']! as String) as Map<String, Object?>;
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(sharedState[key], value, reason: key);
      }
    },
  );

  // What the other build hands over comes back under the same keys.
  test('the transferred values are taken back', () async {
    await preferences.importTransferred({
      for (final key in ['happHwid', 'inboundAuth', 'groupsSnapshot.7'])
        key: stored[key],
    });
    expect(store.getKeys(), {'happHwid', 'inboundAuth', 'groupsSnapshot.7'});
  });
}
