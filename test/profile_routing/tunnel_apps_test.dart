import 'package:flint/profile_routing/tunnel_apps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the included apps that are not excluded go into the tunnel', () {
    expect(tunnelAcceptList(['a.app', 'b.app', 'c.app'], ['b.app', 'x.app']), [
      'a.app',
      'c.app',
    ]);
  });

  test('every included app excluded leaves Flint alone, not all of them', () {
    expect(tunnelAcceptList(['a.app'], ['a.app']), isEmpty);
  });

  test('the list cannot be changed by whoever holds it', () {
    final list = tunnelAcceptList(['a.app'], const []);
    expect(() => list.add('b.app'), throwsUnsupportedError);
  });
}
