import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_check.dart';
import 'package:flint/ui/screens/diag/diag_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';

class _SlowSource extends FakeDiagSource {
  final probes = <Completer<Result<IpInfo?>>>[];

  @override
  Future<
    ({Result<IpInfo?> result, bool native, Map<String, List<String>> seen})
  >
  probeIp() async {
    final c = Completer<Result<IpInfo?>>();
    probes.add(c);
    return (
      result: await c.future,
      native: true,
      seen: const <String, List<String>>{},
    );
  }
}

void main() {
  ProviderContainer containerFor(DiagSource source) {
    final container = ProviderContainer(
      overrides: [diagSourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);
    container.listen(diagCheckProvider, (_, _) {});
    return container;
  }

  test('a reached exit reports its time, IP and DNS', () async {
    final container = containerFor(FakeDiagSource());
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.running, isFalse);
    expect(state.checked, isTrue);
    expect(state.internetMs, isNotNull);
    expect(state.ip?.ip, '45.142.164.71');
    expect(state.dnsOk, isTrue);
  });

  test('a check in «Без прокси» is marked as direct', () async {
    final container = ProviderContainer(
      overrides: [
        // The probe's connection closed unseen: the mode still tells.
        diagSourceProvider.overrideWithValue(FakeDiagSource(probeChains: null)),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => const ClashConfig(mode: Mode.direct),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(diagCheckProvider, (_, _) {});
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, RouteKind.direct);
  });

  test('«By rules» with MATCH,DIRECT: the probe went out directly', () async {
    final container = containerFor(FakeDiagSource(probeChains: ['DIRECT']));
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, RouteKind.direct);
  });

  test('a fallback answer after the core\'s probe failed claims no route, '
      'even though that probe went through the VPN', () async {
    final container = containerFor(
      FakeDiagSource(probeChains: ['nl-1', 'Proxy'], probeNative: false),
    );
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, isNull);
  });

  test('a probe through a node is via the VPN; unseen is unknown', () async {
    final via = containerFor(
      FakeDiagSource(probeChains: ['nl-1', 'auto', 'Proxy']),
    );
    await via.read(diagCheckProvider.notifier).run();
    expect(via.read(diagCheckProvider).route, RouteKind.vpn);

    final unseen = containerFor(FakeDiagSource(probeChains: null));
    await unseen.read(diagCheckProvider.notifier).run();
    expect(unseen.read(diagCheckProvider).route, isNull);
  });

  test('a blocked default route is not reported as reached', () async {
    final container = containerFor(
      FakeDiagSource(probe: Result.success(IpInfo.rejected()), dnsOk: false),
    );
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.internetMs, isNull);
    expect(state.ip!.isRejected, isTrue);
    expect(state.dnsOk, isFalse);
  });

  test('a probe that fails leaves no IP and no time', () async {
    final container = containerFor(
      FakeDiagSource(probe: Result.error('timeout')),
    );
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.internetMs, isNull);
    expect(state.ip, isNull);
  });

  test('a result that lands after the tunnel went down is dropped', () async {
    final source = _SlowSource();
    final container = containerFor(source);
    final notifier = container.read(diagCheckProvider.notifier);
    final run = notifier.run();
    expect(container.read(diagCheckProvider).running, isTrue);
    notifier.reset();
    source.probes.single.complete(
      Result.success(const IpInfo(ip: '203.0.113.7', countryCode: 'NL')),
    );
    await run;
    expect(container.read(diagCheckProvider).checked, isFalse);
  });
}
