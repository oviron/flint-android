import 'dart:convert';
import 'dart:io';

import 'package:flint/telemetry/scrub.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The same cases TelemetryScrubberTest (Kotlin) runs: both sides clean alike.
  final cases =
      (jsonDecode(
                File(
                  'test/fixtures/telemetry_scrub_cases.json',
                ).readAsStringSync(),
              )
              as List)
          .cast<Map<String, Object?>>();

  for (final (i, c) in cases.indexed) {
    final input = c['input']! as String;
    test('case $i: $input', () {
      expect(scrubText(input), c['expected']);
    });
  }

  test('scrubbing twice changes nothing', () {
    for (final c in cases) {
      final once = scrubText(c['input']! as String);
      expect(scrubText(once), once);
    }
  });

  test('a failed start is sent as a code, never as its text', () {
    expect(startErrorKind('VPN permission was not granted'), 'permission');
    expect(startErrorKind('Always-on VPN of another app'), 'other_vpn');
    expect(startErrorKind('establish() returned null'), 'tun');
    expect(startErrorKind('dial tcp 203.0.113.7:443: i/o timeout'), 'timeout');
    expect(startErrorKind('something else on my.host.example'), 'other');
  });
}
