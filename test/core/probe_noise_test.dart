import 'package:flint/core/event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the delay probes of url-test groups are noise', () {
    expect(
      isProbeNoise(
        '[UrlTest] Get "https://www.gstatic.com/generate_204": '
        'context deadline exceeded',
      ),
      isTrue,
    );
    expect(
      isProbeNoise('node-1: failed to get the second response from server'),
      isTrue,
    );
  });

  test('other errors of the core are not', () {
    expect(
      isProbeNoise('dial tcp 203.0.113.1:443: connect: connection refused'),
      isFalse,
    );
    expect(isProbeNoise('initial rule provider ads error: x'), isFalse);
    expect(isProbeNoise(''), isFalse);
  });
}
