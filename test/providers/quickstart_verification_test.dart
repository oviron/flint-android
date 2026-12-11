import 'package:flint/providers/own_route.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/quickstart_verification.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decideVerifyStatus', () {
    test('a real IP through the tunnel is verified', () {
      final probe = Result<IpInfo?>.success(
        const IpInfo(ip: '203.0.113.7', countryCode: 'US'),
      );
      expect(decideVerifyStatus(probe), QuickStartVerifyStatus.verified);
    });

    test('a null probe (no page loaded) is a failure', () {
      final probe = Result<IpInfo?>.success(null);
      expect(decideVerifyStatus(probe), QuickStartVerifyStatus.failed);
    });

    test('a REJECT default route is a failure, not a false green', () {
      final probe = Result<IpInfo?>.success(IpInfo.rejected());
      expect(decideVerifyStatus(probe), QuickStartVerifyStatus.failed);
    });

    test('with the tunnel up, only an answer that came by it', () {
      final probe = Result<IpInfo?>.success(
        const IpInfo(ip: '203.0.113.7', countryCode: 'US'),
      );
      expect(
        decideVerifyStatus(probe, route: CheckRoute.viaCore, tunnel: true),
        QuickStartVerifyStatus.verified,
      );
      // A rule sent the check's site out directly, or the route is not
      // confirmed: the answer came by the tunnel, which works.
      for (final route in [CheckRoute.direct, CheckRoute.unconfirmed]) {
        expect(
          decideVerifyStatus(probe, route: route, tunnel: true),
          QuickStartVerifyStatus.verified,
          reason: route.name,
        );
      }
      expect(
        decideVerifyStatus(probe, route: CheckRoute.tunnelBroken, tunnel: true),
        QuickStartVerifyStatus.tunnelBroken,
      );
      expect(
        decideVerifyStatus(probe, route: CheckRoute.around, tunnel: true),
        QuickStartVerifyStatus.around,
      );
      expect(
        decideVerifyStatus(probe, route: CheckRoute.none, tunnel: true),
        QuickStartVerifyStatus.failed,
      );
      // «Только порт»: the core's own answer is the check.
      expect(decideVerifyStatus(probe), QuickStartVerifyStatus.verified);
    });

    test('a probe error is a failure', () {
      final probe = Result<IpInfo?>.error('boom');
      expect(decideVerifyStatus(probe), QuickStartVerifyStatus.failed);
    });

    test('a check given up on is neither a success nor a failure', () {
      final probe = Result<IpInfo?>.error('cancelled');
      for (final tunnel in [true, false]) {
        expect(
          decideVerifyStatus(probe, tunnel: tunnel),
          QuickStartVerifyStatus.stopped,
        );
      }
    });
  });

  test(
    'a probe overtaken by a newer run returns its own verdict only',
    () async {
      final probes = <Completer<Result<IpInfo?>>>[];
      final container = ProviderContainer(
        overrides: [
          quickStartProbeProvider.overrideWithValue(() {
            final c = Completer<Result<IpInfo?>>();
            probes.add(c);
            return c.future.then(
              (result) => (result: result, route: CheckRoute.none),
            );
          }),
        ],
      );
      addTearDown(container.dispose);
      final check = container.read(quickStartVerificationProvider.notifier);
      final a = check.run();
      check.dismiss();
      final b = check.run();
      probes[0].complete(Result.success(null));
      expect(await a, QuickStartVerifyStatus.failed);
      expect(
        container.read(quickStartVerificationProvider),
        QuickStartVerifyStatus.verifying,
      );
      probes[1].complete(
        Result.success(const IpInfo(ip: '203.0.113.7', countryCode: 'US')),
      );
      expect(await b, QuickStartVerifyStatus.verified);
    },
  );

  test(
    'the tunnel is judged as it was when the check began, not after',
    () async {
      final probe = Completer<Result<IpInfo?>>();
      final container = ProviderContainer(
        overrides: [
          quickStartProbeProvider.overrideWithValue(
            () => probe.future.then(
              (result) => (result: result, route: CheckRoute.none),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final route = container.read(ownRouteProvider.notifier);
      route.reported(DateTime(2026, 12, 9, 8), vpn: true);
      final verdict = container
          .read(quickStartVerificationProvider.notifier)
          .run();
      // The VPN goes off while the check runs: an answer with no route
      // confirmed is still no working tunnel.
      route.reported(null, vpn: true);
      probe.complete(
        Result.success(const IpInfo(ip: '203.0.113.7', countryCode: 'US')),
      );
      expect(await verdict, QuickStartVerifyStatus.failed);
    },
  );

  test('a check given up on leaves the status idle', () async {
    final container = ProviderContainer(
      overrides: [
        quickStartProbeProvider.overrideWithValue(
          () async => (
            result: Result<IpInfo?>.error('cancelled'),
            route: CheckRoute.none,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final verdict = await container
        .read(quickStartVerificationProvider.notifier)
        .run();
    expect(verdict, QuickStartVerifyStatus.stopped);
    expect(
      container.read(quickStartVerificationProvider),
      QuickStartVerifyStatus.idle,
    );
  });
}
