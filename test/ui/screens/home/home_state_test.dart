import 'package:flint/common/l10n_labels.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/common/request.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_state.dart';
import 'package:flint/ui/screens/home/home_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _home = NetworkSnapshot.wifi(ssid: 'HOME');

NetworkRulesNow _now({
  bool enabled = true,
  NetworkDecision decision = NetworkDecision.leaveAsIs,
  NetworkManualOverride? manual,
}) => NetworkRulesNow(
  enabled: enabled,
  snapshot: _home,
  decision: decision,
  manualOverride: manual,
);

Group _group(
  String name,
  GroupType type,
  List<String> members, {
  String? now,
}) => Group(
  name: name,
  type: type,
  now: now,
  all: [for (final m in members) Proxy(name: m, type: 'vless')],
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.load(const Locale('ru'));
  });

  group('tunnel', () {
    test('a running VPN is on, a running port without VPN is port-only', () {
      expect(
        homeTunnel(isStart: true, starting: false, vpnEnabled: true),
        HomeTunnel.on,
      );
      expect(
        homeTunnel(isStart: true, starting: false, vpnEnabled: false),
        HomeTunnel.portOnly,
      );
    });

    test('the service says it waits for consent or restores the tunnel', () {
      expect(
        homeTunnel(
          isStart: true,
          starting: true,
          vpnEnabled: true,
          phase: TunnelPhase.consent,
        ),
        HomeTunnel.waitingConsent,
      );
      expect(
        homeTunnel(
          isStart: false,
          starting: false,
          vpnEnabled: true,
          phase: TunnelPhase.restoring,
        ),
        HomeTunnel.restoring,
      );
    });

    // The app marks the tunnel started before Android answers.
    test('a start in flight connects even when marked started', () {
      expect(
        homeTunnel(isStart: true, starting: true, vpnEnabled: true),
        HomeTunnel.connecting,
      );
    });

    test('a start in flight connects, nothing running is off', () {
      expect(
        homeTunnel(isStart: false, starting: true, vpnEnabled: true),
        HomeTunnel.connecting,
      );
      expect(
        homeTunnel(isStart: false, starting: false, vpnEnabled: true),
        HomeTunnel.off,
      );
    });
  });

  group('check', () {
    test(
      'an answer that passed the core is verified, a REJECT route is the rules',
      () {
        expect(
          homeCheck(
            const NetworkDetectionState(
              isLoading: false,
              ipInfo: IpInfo(ip: '1.2.3.4', countryCode: 'NL'),
              route: CheckRoute.viaCore,
            ),
          ),
          HomeCheck.ok,
        );
        // An answer not confirmed to have passed the core is not «verified».
        for (final (route, check) in [
          (CheckRoute.around, HomeCheck.around),
          // Passed the core, which a rule sent out directly: not via VPN.
          (CheckRoute.direct, HomeCheck.directByRules),
          (CheckRoute.unconfirmed, HomeCheck.unconfirmed),
          (CheckRoute.none, HomeCheck.unconfirmed),
        ]) {
          expect(
            homeCheck(
              NetworkDetectionState(
                isLoading: false,
                ipInfo: const IpInfo(ip: '1.2.3.4', countryCode: 'NL'),
                route: route,
              ),
            ),
            check,
          );
        }
        // In «Без прокси» going out directly is what the mode does.
        expect(
          homeCheck(
            const NetworkDetectionState(
              isLoading: false,
              ipInfo: IpInfo(ip: '1.2.3.4', countryCode: 'NL'),
              route: CheckRoute.direct,
            ),
            directMode: true,
          ),
          HomeCheck.ok,
        );
        expect(
          homeCheck(
            const NetworkDetectionState(
              isLoading: false,
              ipInfo: IpInfo(ip: '1.2.3.4', countryCode: 'NL'),
              route: CheckRoute.tunnelBroken,
            ),
          ),
          HomeCheck.broken,
        );
        // The profile's rules turn the check away: the server's latency,
        // tested then, tells a working VPN from a fallen server.
        final rejected = NetworkDetectionState(
          isLoading: false,
          ipInfo: IpInfo.rejected(),
        );
        for (final (server, check) in const [
          (IskraLatency.ms(142), HomeCheck.byRules),
          (IskraLatency.timeout(), HomeCheck.failed),
          (IskraLatency.measuring(), HomeCheck.checking),
          (IskraLatency.untested(), HomeCheck.checking),
        ]) {
          expect(homeCheck(rejected, server: server), check, reason: '$server');
        }
      },
    );

    test('no answer while loading is still checking', () {
      expect(
        homeCheck(const NetworkDetectionState(isLoading: true, ipInfo: null)),
        HomeCheck.checking,
      );
    });

    // Before: a failed probe left the state loading forever, so Home could
    // never say that the internet does not work through the VPN.
    test('a failed or empty probe ends as a failed check', () {
      expect(homeCheck(checkedIp(Result.error('timeout'))), HomeCheck.failed);
      expect(homeCheck(checkedIp(Result.success(null))), HomeCheck.failed);
      // While a config is applied the probe cannot go through the tunnel:
      // no answer yet, not a direct one taken for the VPN's.
      expect(
        homeCheck(checkedIp(Result.error(checkIpBusy))),
        HomeCheck.checking,
      );
      expect(
        homeCheck(
          checkedIp(
            Result.success(const IpInfo(ip: '1.2.3.4', countryCode: 'NL')),
            route: CheckRoute.viaCore,
          ),
        ),
        HomeCheck.ok,
      );
    });
  });

  group('reason', () {
    test('a rule that stops the VPN explains why it is off', () {
      final reason = homeReason(
        now: _now(decision: NetworkDecision.stop),
        isStart: false,
      );
      expect(reason, isA<HomeRuleOff>());
      expect(reason!.network.ssid, 'HOME');
    });

    test('no line when rules are off or the VPN runs', () {
      expect(
        homeReason(
          now: _now(enabled: false, decision: NetworkDecision.stop),
          isStart: false,
        ),
        isNull,
      );
      expect(
        homeReason(now: _now(decision: NetworkDecision.stop), isStart: true),
        isNull,
      );
    });

    test('a manual override shows in both directions', () {
      for (final (manual, isStart) in [
        (NetworkManualOverride.vpnOn, true),
        (NetworkManualOverride.vpnOff, false),
      ]) {
        final reason = homeReason(
          now: _now(decision: NetworkDecision.stop, manual: manual),
          isStart: isStart,
        );
        expect(reason, isA<HomeManual>());
        expect((reason! as HomeManual).override, manual);
      }
    });
  });

  group('server', () {
    final groups = [
      _group('VPN', GroupType.Selector, ['auto', 'udp'], now: 'auto'),
      _group('auto', GroupType.Fallback, ['qde', 'b'], now: 'qde'),
      _group('qde', GroupType.URLTest, [
        'qde-xhttp-2053',
      ], now: 'qde-xhttp-2053'),
      _group('udp', GroupType.Selector, ['qde-awg']),
      _group('GLOBAL', GroupType.Selector, ['VPN', 'x'], now: 'x'),
    ];
    final visible = groups.where((g) => g.name != 'GLOBAL').toList();

    test('the card names the leaf and the route to it', () {
      final server = homeServer(
        mode: Mode.rule,
        visible: visible,
        all: groups,
      )!;
      expect(server.name, 'qde-xhttp-2053');
      expect(server.route, ['VPN', 'auto', 'qde']);
      expect(server.group.name, 'VPN');
    });

    test('all through the proxy starts at GLOBAL; no proxy has no card', () {
      final global = homeServer(
        mode: Mode.global,
        visible: groups,
        all: groups,
      )!;
      expect(global.group.name, 'GLOBAL');
      expect(global.name, 'x');
      expect(homeServer(mode: Mode.direct, visible: [], all: groups), isNull);
    });

    test('a group with no pick yet shows the group itself', () {
      final server = homeServer(
        mode: Mode.rule,
        visible: [groups[3]],
        all: groups,
      )!;
      expect(server.name, 'udp');
      expect(server.route, isEmpty);
    });
  });

  test('a flag is read from the start of a node name', () {
    expect(leadingFlag('🇳🇱 Amsterdam'), '🇳🇱');
    expect(leadingFlag('qde-xhttp'), isNull);
    expect(leadingFlag('🔥 fast'), isNull);
  });

  test('a clipboard link shows its scheme and name, never its keys', () {
    expect(
      maskLink('vless://uuid-secret@host.example:443?type=xhttp#qde-xhttp'),
      'vless://…#qde-xhttp',
    );
    expect(maskLink('ss://c2VjcmV0@host.example:1'), 'ss://…');
    expect(
      maskLink('https://sub.example.com/token/secret'),
      'https://sub.example.com/…',
    );
    expect(maskLink('proxies:\n  - name: a'), isEmpty);
  });

  group('words', () {
    test('time since an update is in words', () {
      final now = DateTime(2026, 12, 8, 12);
      expect(
        agoText(l10n, now.subtract(const Duration(days: 10)), now: now),
        '10 дней назад',
      );
      expect(
        agoText(l10n, now.subtract(const Duration(hours: 3)), now: now),
        '3 часа назад',
      );
      expect(
        agoText(l10n, now.subtract(const Duration(minutes: 1)), now: now),
        '1 минуту назад',
      );
      expect(agoText(l10n, now, now: now), 'только что');
      expect(agoText(l10n, null, now: now), isNull);
    });

    test('networks and modes are named in plain words', () {
      expect(networkLabel(l10n, _home), 'Wi‑Fi HOME');
      expect(
        networkLabel(l10n, const NetworkSnapshot.cellular()),
        'мобильная сеть',
      );
      expect(modeLabel(l10n, Mode.global), 'Всё через прокси');
      expect(groupTypeLabel(l10n, GroupType.Fallback), 'Резерв');
    });

    test('speed reads down then up, per second', () {
      expect(
        speedText(l10n, const Traffic(up: 3 * 1024, down: 12 * 1024)),
        '↓\u00a012\u00a0КБ/с ↑\u00a03\u00a0КБ/с',
      );
    });
  });
}
