import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _twoGroupProfile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
  - {name: Final, type: select, proxies: [PROXY, DIRECT]}
rules:
  - DOMAIN-SUFFIX,ya.ru,DIRECT
  - MATCH,Final
''';

void main() {
  test('terminal MATCH to a group makes it the exit and round-trips', () {
    final m = RoutingModel.fromYaml(_twoGroupProfile);
    // The group the terminal MATCH points to is the exit (lead decision).
    expect(m.exitGroup, 'Final');

    // A no-op save must not silently reroute the catch-all MATCH,Final to the
    // exit group (MATCH,PROXY).
    final out = m.patchOnto(_twoGroupProfile);
    expect(out, contains('MATCH,Final'));
    expect(out.contains('MATCH,PROXY'), isFalse);
  });

  test('terminal MATCH to the exit group is the modeled default route', () {
    const profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
rules:
  - MATCH,PROXY
''';
    final m = RoutingModel.fromYaml(profile);
    expect(m.defaultRoute, toVpn);
    expect(m.patchOnto(profile), contains('MATCH,PROXY'));
  });

  test('terminal MATCH is written last, below per-app rules (never shadows '
      'them)', () {
    const profile = '''
proxies: []
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
  - {name: Final, type: select, proxies: [PROXY, DIRECT]}
rules:
  - PROCESS-NAME,com.foo.app,PROXY
  - MATCH,Final
''';
    final m = RoutingModel.fromYaml(profile);
    expect(m.defaultRoute, toVpn);

    final out = m.patchOnto(profile);
    // The app keeps the group it was sent to, not the new exit.
    expect(out, contains('PROCESS-NAME,com.foo.app,PROXY'));
    final app = out.indexOf('PROCESS-NAME,com.foo.app');
    final terminal = out.indexOf('MATCH,Final');
    expect(app, greaterThanOrEqualTo(0));
    expect(
      terminal,
      greaterThan(app),
      reason: 'the catch-all terminal must stay below the per-app rule',
    );
  });
}
