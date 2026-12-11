import 'package:fake_async/fake_async.dart';
import 'package:flint/common/own_probe.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

OwnProbe _answer() => (
  info: const IpInfo(ip: '198.51.100.7', countryCode: 'NL'),
  localAddress: '172.19.0.1',
  localPort: 53600,
  remotePort: 443,
  close: () {},
);

final _listed = TrackerInfo(
  id: '1',
  start: DateTime(2026, 12, 9),
  metadata: const Metadata(
    network: 'tcp',
    type: 'Tun',
    sourceIP: '172.19.0.1',
    sourcePort: '53600',
    destinationPort: '443',
  ),
  chains: const ['node'],
  rule: 'Match',
  rulePayload: '',
);

// [ownCheck] by the fake clock, the core listing the probe from read
// [listedFrom] on (never when null); when each read was made.
({List<Duration> reads, OwnCheck? check}) _run({int? listedFrom}) {
  final reads = <Duration>[];
  OwnCheck? check;
  fakeAsync((async) {
    ownCheck(
      probe: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return _answer();
      },
      connections: () async {
        reads.add(async.elapsed);
        final n = reads.length;
        return [if (listedFrom != null && n >= listedFrom) _listed];
      },
      log: (_) {},
    ).then((c) => check = c);
    async.elapse(const Duration(seconds: 2));
  });
  return (reads: reads, check: check);
}

void main() {
  test('while the probe runs the list is read every 40 ms', () {
    final (:reads, :check) = _run(listedFrom: 2);
    expect(check?.seen, isTrue);
    expect(reads.take(3), const [
      Duration.zero,
      Duration(milliseconds: 40),
      Duration(milliseconds: 80),
    ]);
  });

  test('after the answer, three reads 100 ms apart before it counts as '
      'not listed', () {
    final (:reads, :check) = _run();
    expect(check?.seen, isFalse);
    final after = reads.sublist(reads.length - 3);
    expect(after[1] - after[0], const Duration(milliseconds: 100));
    expect(after[2] - after[1], const Duration(milliseconds: 100));
  });
}
