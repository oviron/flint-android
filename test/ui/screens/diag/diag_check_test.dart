import 'dart:async';

import 'package:flint/common/own_probe.dart';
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
      Duration? took,
      List<ChainExit?> coreProbe,
    })
  >
  probeIp() async {
    final c = Completer<Result<IpInfo?>>();
    probes.add(c);
    return (
      result: await c.future,
      route: CheckRoute.viaCore,
      took: null,
      coreProbe: const <ChainExit?>[],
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
        // The app's request was not confirmed: the mode still tells.
        diagSourceProvider.overrideWithValue(
          FakeDiagSource(probeRoute: CheckRoute.unconfirmed),
        ),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => const ClashConfig(mode: Mode.direct),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(diagCheckProvider, (_, _) {});
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).route, RouteKind.direct);
    expect(container.read(diagCheckProvider).directMode, isTrue);
  });

  test('the route is that of the app\'s own request: sent out directly by '
      'a rule is direct, through a node via the VPN, unconfirmed '
      'unknown', () async {
    final direct = containerFor(FakeDiagSource(probeRoute: CheckRoute.direct));
    await direct.read(diagCheckProvider.notifier).run();
    expect(direct.read(diagCheckProvider).route, RouteKind.direct);
    expect(direct.read(diagCheckProvider).internetMs, isNotNull);

    final via = containerFor(FakeDiagSource(probeRoute: CheckRoute.viaCore));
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

  test('a check nothing answered shows no route', () async {
    final container = containerFor(
      FakeDiagSource(probe: Result.success(null), probeRoute: CheckRoute.none),
    );
    await container.read(diagCheckProvider.notifier).run();
    final state = container.read(diagCheckProvider);
    expect(state.internetMs, isNull);
    expect(state.route, isNull);
  });

  test('without the tunnel the core\'s probe goes by its node', () async {
    final via = containerFor(FakeDiagSource(probeRoute: CheckRoute.none));
    await via.read(diagCheckProvider.notifier).run();
    expect(via.read(diagCheckProvider).route, RouteKind.vpn);
    expect(via.read(diagCheckProvider).portOnly, isTrue);

    final direct = containerFor(
      FakeDiagSource(
        probeRoute: CheckRoute.none,
        coreProbe: const [ChainExit.direct],
      ),
    );
    await direct.read(diagCheckProvider.notifier).run();
    expect(direct.read(diagCheckProvider).route, RouteKind.direct);

    final unseen = containerFor(
      FakeDiagSource(probeRoute: CheckRoute.none, coreProbe: const []),
    );
    await unseen.read(diagCheckProvider.notifier).run();
    expect(unseen.read(diagCheckProvider).route, isNull);
  });

  test('a check through the tunnel is not port only', () async {
    final container = containerFor(FakeDiagSource());
    await container.read(diagCheckProvider.notifier).run();
    expect(container.read(diagCheckProvider).portOnly, isFalse);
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
