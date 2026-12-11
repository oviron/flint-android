import 'package:flint/common/inbound_auth.dart';
import 'package:flint/common/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    // The app keeps its first store: each test starts it empty.
    await (await preferences.sharedPreferencesCompleter.future)?.clear();
  });

  test(
    'injects auth on a bare mixed inbound when systemProxy is off',
    () async {
      final config = <String, dynamic>{'mixed-port': 7890};
      await ensureInboundAuth(config, systemProxy: false);
      final auth = config['authentication'];
      expect(auth, isA<List<dynamic>>());
      final logins = [for (final e in auth as List<dynamic>) '$e'];
      // A password made now has no old login.
      expect(logins, hasLength(1));
      expect(logins.single, startsWith('flint:'));
    },
  );

  test('a password an older build made keeps its old login too', () async {
    // As v0.2.8 left it: the password alone.
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs!.setString(inboundAuthKey, 'made-up-secret');
    final config = <String, dynamic>{'mixed-port': 7890};
    await ensureInboundAuth(config, systemProxy: false);
    final logins = [for (final e in config['authentication']) '$e'];
    // The old login still works, with the same password; it is not shown.
    expect(logins, ['flint:made-up-secret', 'fl-clash:made-up-secret']);
    expect(shownInboundAuth(logins), ['flint:made-up-secret']);
  });

  test('a profile\'s own login is shown whatever its name', () {
    expect(shownInboundAuth(['fl-clash:a', 'bob:b']), ['fl-clash:a', 'bob:b']);
  });

  test('does not inject auth when systemProxy is on', () async {
    final config = <String, dynamic>{'mixed-port': 7890};
    await ensureInboundAuth(config, systemProxy: true);
    expect(config.containsKey('authentication'), isFalse);
  });

  test('the system proxy keeps the login on a port the LAN reaches', () async {
    final config = <String, dynamic>{'mixed-port': 7890, 'allow-lan': true};
    await ensureInboundAuth(config, systemProxy: true);
    expect(config['authentication'], isNotEmpty);

    // Bound to loopback alone, the LAN setting reaches nobody else.
    final bound = <String, dynamic>{
      'mixed-port': 7890,
      'allow-lan': true,
      'bind-address': '127.0.0.1',
    };
    await ensureInboundAuth(bound, systemProxy: true);
    expect(bound.containsKey('authentication'), isFalse);
  });

  test('a hot LAN update waits for the login the port lacks', () {
    bool opens(Map<String, dynamic>? running, {bool proxy = true}) =>
        updateOpensUnauthenticated(
          running: running,
          systemProxy: proxy,
          lan: true,
          bindAddress: '*',
        );
    expect(opens({'mixed-port': 7890}), isTrue);
    expect(opens(null), isTrue);
    expect(
      opens({
        'mixed-port': 7890,
        'authentication': ['flint:x'],
      }),
      isFalse,
    );
    // Without the system proxy every full build has the login.
    expect(opens({'mixed-port': 7890}, proxy: false), isFalse);
    expect(
      updateOpensUnauthenticated(
        running: {'mixed-port': 7890},
        systemProxy: true,
        lan: false,
        bindAddress: '*',
      ),
      isFalse,
    );
  });

  test('leaves a user-supplied authentication untouched', () async {
    final config = <String, dynamic>{
      'mixed-port': 7890,
      'authentication': ['me:secret'],
    };
    await ensureInboundAuth(config, systemProxy: false);
    expect(config['authentication'], ['me:secret']);
  });

  test('no inbound means no auth regardless of systemProxy', () async {
    final config = <String, dynamic>{};
    await ensureInboundAuth(config, systemProxy: false);
    expect(config.containsKey('authentication'), isFalse);
  });
}
