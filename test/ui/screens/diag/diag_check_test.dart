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
    ({
      Result<IpInfo?> result,
      CheckRoute route,
      Map<String, List<String>> seen,
      Duration? took,
    })
  >
  probeIp() async {
    final c = Completer<Result<IpInfo?>>();
    probes.add(c);
    return (
      result: await c.future,
      route: CheckRoute.viaCore,
      seen: const <String, List<String>>{},
      took: null,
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

  test('the core\'s probe refused (HTTP 429) while the app\'s own request '
      'went through the core: via the VPN, as Home says', () async {
    final container = containerFor(
      FakeDiagSource(probeChains: ['nl-1', 'Proxy']),
    );
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, RouteKind.vpn);

    final unseen = containerFor(FakeDiagSource(probeChains: null));
    await unseen.read(diagCheckProvider.notifier).run();
    final state = unseen.read(diagCheckProvider);
    expect(state.route, RouteKind.vpn);
    expect(state.internetMs, isNotNull);
  });

  test('a probe through a node is via the VPN; an answer whose route the '
      'core did not confirm is unknown', () async {
    final via = containerFor(
      FakeDiagSource(probeChains: ['nl-1', 'auto', 'Proxy']),
    );
    await via.read(diagCheckProvider.notifier).run();
    expect(via.read(diagCheckProvider).route, RouteKind.vpn);

    final unconfirmed = containerFor(
      FakeDiagSource(probeRoute: CheckRoute.unconfirmed),
    );
    await unconfirmed.read(diagCheckProvider.notifier).run();
    expect(unconfirmed.read(diagCheckProvider).route, isNull);
  });

  test(
    'the time shown is the app\'s own answer, not the whole check',
    () async {
      final container = containerFor(
        FakeDiagSource(probeTook: const Duration(milliseconds: 240)),
      );
      await container.read(diagCheckProvider.notifier).run();
      expect(container.read(diagCheckProvider).internetMs, 240);
    },
  );

  test('an answer around the tunnel went out directly', () async {
    final container = containerFor(
      FakeDiagSource(probeRoute: CheckRoute.around),
    );
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, RouteKind.direct);
  });

  test('a tunnel that passes nothing is not reported as reached', () async {
    final container = containerFor(
      FakeDiagSource(probeRoute: CheckRoute.tunnelBroken),
    );
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.internetMs, isNull);
    expect(state.route, isNull);
  });

  test('a check nothing answered shows no route, not the core probe\'s '
      'chain', () async {
    final container = containerFor(
      FakeDiagSource(probe: Result.success(null), probeRoute: CheckRoute.none),
    );
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.internetMs, isNull);
    expect(state.route, isNull);
  });

  test(
    'without the tunnel the core probe\'s answer goes by its chain',
    () async {
      final container = containerFor(
        FakeDiagSource(probeRoute: CheckRoute.none),
      );
      await container.read(diagCheckProvider.notifier).run();
      expect(container.read(diagCheckProvider).route, RouteKind.vpn);
    },
  );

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
