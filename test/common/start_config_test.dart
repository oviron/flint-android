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
}
