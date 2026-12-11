import 'package:flint/models/health_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the framework snapshot, missing or odd counters as zero', () {
    final stats = HealthStats.tryParse(
      '{"cpuUserMs": 120, "cpuSystemMs": 30.9, "wifiRxBytes": 1000, '
      '"mobileRxBytes": 24, "wifiTxBytes": "x"}',
    )!;
    expect(stats.cpuTotalMs, 150);
    expect(stats.rxBytes, 1024);
    expect(stats.txBytes, 0);
    expect(stats.wakeLockMs, 0);
  });

  test('nothing to read is no snapshot', () {
    for (final raw in [null, '', 'not json', '[1, 2]', '{"cpuUserMs": ']) {
      expect(HealthStats.tryParse(raw), isNull, reason: raw);
    }
  });

  test('a window is the growth since the baseline', () {
    const before = HealthStats(cpuUserMs: 100, wifiRxBytes: 5000);
    const now = HealthStats(cpuUserMs: 160, wifiRxBytes: 7000);
    final window = now.since(before);
    expect(window.cpuUserMs, 60);
    expect(window.wifiRxBytes, 2000);
  });

  test('counters reset since the baseline count from zero', () {
    const before = HealthStats(cpuUserMs: 900, mobileTxBytes: 4000);
    const now = HealthStats(cpuUserMs: 40, mobileTxBytes: 4100);
    final window = now.since(before);
    expect(window.cpuUserMs, 40);
    expect(window.mobileTxBytes, 100);
  });
}
