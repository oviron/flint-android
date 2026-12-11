import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<(String, LogLevel)> logged;

  setUp(() {
    logged = [];
    commonPrint.attach((text, level) => logged.add((text, level)));
  });
  tearDown(() => commonPrint.attach(null));

  test('an unreadable stored TUN falls back to the default, and says so', () {
    final config = ClashConfig.fromJson({
      'mixed-port': 7891,
      'tun': {'mtu': 'large'},
    });
    expect(config.tun, defaultTun);
    expect(config.mixedPort, 7891);
    expect(logged.single.$1, contains('tun'));
    expect(logged.single.$2, LogLevel.warning);
  });

  test('an unreadable stored DNS falls back to the default, and says so', () {
    final config = ClashConfig.fromJson({
      'dns': {'enable': 'maybe'},
    });
    expect(config.dns, defaultDns);
    expect(logged.single.$1, contains('dns'));
  });

  test('an unreadable geo source falls back to the default, and says so', () {
    final config = ClashConfig.fromJson({
      'geox-url': {'mmdb': 42},
    });
    expect(config.geoXUrl, defaultGeoXUrl);
    expect(logged.single.$1, contains('geox-url'));
  });

  test('an unreadable stored theme falls back to the default, and says so', () {
    final theme = ThemeProps.safeFromJson({'themeMode': 'sepia'});
    expect(theme, defaultThemeProps);
    expect(logged.single.$1, contains('theme'));
  });

  test('a readable value is read, and nothing is said', () {
    final config = ClashConfig.fromJson({
      'tun': {'mtu': 9000},
    });
    expect(config.tun.mtu, 9000);
    expect(logged, isEmpty);
  });
}
