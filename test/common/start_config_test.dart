import 'dart:io';

import 'package:flint/common/start_config.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a start without the app loads what the core took since', () {
    const config = <String, dynamic>{
      'mixed-port': 7890,
      'allow-lan': true,
      'mode': 'rule',
      'find-process-mode': 'strict',
      'authentication': ['flint:x'],
      'proxies': [
        {'name': 'a', 'type': 'socks5', 'server': '198.51.100.1', 'port': 1},
      ],
      'tun': {'enable': false, 'stack': 'system'},
    };
    const params = UpdateParams(
      tun: Tun(enable: true),
      mixedPort: 7891,
      allowLan: false,
      findProcessMode: null,
      mode: Mode.global,
      logLevel: LogLevel.warning,
      ipv6: false,
      tcpConcurrent: true,
    );
    final next = withHotChanges(config, params);
    expect(next['mixed-port'], 7891);
    expect(next['allow-lan'], isFalse);
    expect(next['mode'], 'global');
    expect(next['log-level'], 'warning');
    // Left to the profile, as the file has it.
    expect(next['find-process-mode'], 'strict');
    // The rest is the file's: the logins, the servers, the tunnel.
    expect(next['authentication'], ['flint:x']);
    expect(next['proxies'], config['proxies']);
    expect(next['tun'], config['tun']);
    // The file it came from is not changed.
    expect(config['mixed-port'], 7890);
  });

  test('a profile\'s find-process-mode survives a hot change, in the file '
      'a tile start loads', () {
    const config = <String, dynamic>{
      'mixed-port': 7890,
      'find-process-mode': 'always',
    };
    // The settings say off; the profile says always.
    const settings = UpdateParams(
      tun: Tun(),
      mixedPort: 7891,
      allowLan: false,
      findProcessMode: FindProcessMode.off,
      mode: Mode.rule,
      logLevel: LogLevel.info,
      ipv6: false,
      tcpConcurrent: false,
    );
    final sent = sentUpdate(settings, profileSetsFindProcessMode: true);
    expect(sent.findProcessMode, isNull);
    final next = withHotChanges(config, sent);
    expect(next['find-process-mode'], 'always');
    expect(next['mixed-port'], 7891);
    // Without it in the profile, the settings' value goes to both.
    expect(
      withHotChanges(
        config,
        sentUpdate(settings, profileSetsFindProcessMode: false),
      )['find-process-mode'],
      'off',
    );
  });

  group('config.yaml while the core decides', () {
    late Directory home;
    late String path;
    setUp(() {
      home = Directory.systemTemp.createTempSync('start');
      path = '${home.path}/config.yaml';
    });
    tearDown(() => home.deleteSync(recursive: true));

    List<String> files() =>
        home.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

    test('a config the core took stays', () async {
      File(path).writeAsStringSync('old');
      final pending = await PendingStartConfig.write(path, 'new');
      expect(File(path).readAsStringSync(), 'new');
      await pending.keep();
      expect(File(path).readAsStringSync(), 'new');
      expect(files(), ['config.yaml']);
    });

    test('a refused one gives way to the one before', () async {
      File(path).writeAsStringSync('old');
      final pending = await PendingStartConfig.write(path, 'new');
      await pending.takeBack();
      expect(File(path).readAsStringSync(), 'old');
      expect(files(), ['config.yaml']);
    });

    test('with none before, a refused one leaves none', () async {
      final pending = await PendingStartConfig.write(path, 'new');
      await pending.takeBack();
      expect(files(), isEmpty);
    });
  });
}
