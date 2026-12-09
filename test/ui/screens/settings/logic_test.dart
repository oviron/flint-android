import 'dart:convert';

import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/net_rule_draft.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/tunnel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeMapValue', () {
    test('splits on commas, trims and drops empty parts', () {
      expect(normalizeMapValue('77.88.8.8, 8.8.8.8'), '77.88.8.8,8.8.8.8');
      expect(normalizeMapValue(' , 1.1.1.1 ,,'), '1.1.1.1');
      expect(normalizeMapValue(''), '');
    });
  });

  group('validatePort', () {
    test('accepts a free port in range', () {
      expect(validatePort('7890', allowZero: false, others: [0, 0]), isNull);
    });

    test('0 is «off» only where allowed', () {
      expect(validatePort('0', allowZero: true), isNull);
      expect(validatePort('0', allowZero: false), PortError.range);
    });

    test('refuses empty, non-numbers, the reserved range and taken ports', () {
      expect(validatePort(' ', allowZero: true), PortError.empty);
      expect(validatePort('80a', allowZero: true), PortError.notNumber);
      expect(validatePort('80', allowZero: true), PortError.range);
      expect(validatePort('50000', allowZero: true), PortError.range);
      expect(
        validatePort('7891', allowZero: true, others: [7891]),
        PortError.conflict,
      );
    });
  });

  group('User-Agent', () {
    test('the stored value maps to its segment', () {
      expect(userAgentChoiceOf(''), UserAgentChoice.standard);
      expect(userAgentChoiceOf(vergeUserAgent), UserAgentChoice.verge);
      expect(userAgentChoiceOf(cfwUserAgent), UserAgentChoice.cfw);
      expect(userAgentChoiceOf('MyClient/1.0'), UserAgentChoice.custom);
    });

    test('settings saved before the option existed keep the app UA', () {
      expect(AppSettingProps.fromJson(const {}).userAgent, isEmpty);
    });

    test('a header value must be printable ASCII on one line', () {
      expect(isValidUserAgent('MyClient/1.0'), isTrue);
      expect(isValidUserAgent('a\r\nX-Evil: 1'), isFalse);
      expect(isValidUserAgent('клиент'), isFalse);
    });
  });

  test('MTU outside 1280–9000 is refused', () {
    expect(isValidMtu(1280), isTrue);
    expect(isValidMtu(9000), isTrue);
    expect(isValidMtu(576), isFalse);
    expect(isValidMtu(9001), isFalse);
    expect(isValidMtu(null), isFalse);
  });

  test('DNS servers are tagged by transport', () {
    expect(dnsServerKindOf('https://9.9.9.9/dns-query'), DnsServerKind.doh);
    expect(dnsServerKindOf('tls://1.1.1.1'), DnsServerKind.dot);
    expect(dnsServerKindOf('quic://dns.example'), DnsServerKind.doq);
    expect(dnsServerKindOf('system://'), DnsServerKind.system);
    expect(dnsServerKindOf('8.8.8.8'), DnsServerKind.plain);
  });

  group('sniffer ports', () {
    test('parses ports and ranges', () {
      expect(parseSniffPorts('80, 8080-8880'), ['80', '8080-8880']);
      expect(parseSniffPorts('443 8443'), ['443', '8443']);
      expect(parseSniffPorts('8080–8880'), ['8080-8880']);
    });

    test('refuses anything that is not a port', () {
      expect(parseSniffPorts(''), isNull);
      expect(parseSniffPorts('http'), isNull);
      expect(parseSniffPorts('0'), isNull);
      expect(parseSniffPorts('70000'), isNull);
      expect(parseSniffPorts('9000-80'), isNull);
    });

    test('a range reads with a dash', () {
      expect(sniffPortsLabel(['80', '8080-8880']), '80, 8080–8880');
    });

    test('a protocol switched off keeps its ports for later', () {
      final custom = const SnifferSettings().copyWith.config(
        sniff: {
          ...defaultSniff,
          'TLS': const SnifferConfig(ports: ['9443']),
        },
      );
      final off = toggleSniffProtocol(custom, 'TLS', false);
      expect(sniffProtocolOn(off, 'TLS'), isFalse);
      expect(off.toCoreJson()['sniff'], isNot(contains('TLS')));
      final on = toggleSniffProtocol(off, 'TLS', true);
      expect(sniffProtocolOn(on, 'TLS'), isTrue);
      expect(on.config.sniff['TLS']!.ports, ['9443']);
      expect(on.toCoreJson()['sniff'], contains('TLS'));
    });

    test('a protocol never set comes on with its defaults', () {
      final settings = const SnifferSettings().copyWith.config(sniff: {});
      final on = toggleSniffProtocol(settings, 'QUIC', true);
      expect(on.config.sniff['QUIC'], defaultSniff['QUIC']);
    });

    test('switched-off protocols survive a save', () {
      final off = toggleSniffProtocol(const SnifferSettings(), 'QUIC', false);
      final saved = SnifferSettings.fromJson(
        jsonDecode(jsonEncode(off.toJson())) as Map<String, dynamic>,
      );
      expect(saved.offProtocols, {'QUIC'});
    });
  });

  group('snifferSourceOf', () {
    test('a profile without a sniffer runs Flint\'s', () {
      expect(
        snifferSourceOf(
          enabled: true,
          policy: SnifferPolicy.keepProfile,
          profile: ProfileSniffer.none,
        ),
        SnifferSource.flint,
      );
    });

    test('a profile with its own keeps it by default', () {
      expect(
        snifferSourceOf(
          enabled: true,
          policy: SnifferPolicy.keepProfile,
          profile: ProfileSniffer.on,
        ),
        SnifferSource.profile,
      );
    });

    test('«Заменить» puts Flint\'s over the profile\'s', () {
      expect(
        snifferSourceOf(
          enabled: true,
          policy: SnifferPolicy.replace,
          profile: ProfileSniffer.on,
        ),
        SnifferSource.flintOverProfile,
      );
    });

    test('switched off, only the profile\'s can run', () {
      expect(
        snifferSourceOf(
          enabled: false,
          policy: SnifferPolicy.replace,
          profile: ProfileSniffer.on,
        ),
        SnifferSource.profile,
      );
      expect(
        snifferSourceOf(
          enabled: false,
          policy: SnifferPolicy.keepProfile,
          profile: ProfileSniffer.none,
        ),
        SnifferSource.none,
      );
    });
  });

  group('a profile\'s own sniffer', () {
    test('is read from its YAML block', () {
      expect(profileSnifferOf('mode: rule\n'), ProfileSniffer.none);
      expect(profileSnifferOf('sniffer:\n  enable: true\n'), ProfileSniffer.on);
      expect(
        profileSnifferOf('sniffer:\n  enable: false\n'),
        ProfileSniffer.off,
      );
      expect(profileSnifferOf('sniffer:\n  sniff: {}\n'), ProfileSniffer.off);
    });

    test('switched off there, it is not said to run', () {
      expect(
        snifferSourceOf(
          enabled: true,
          policy: SnifferPolicy.keepProfile,
          profile: ProfileSniffer.off,
        ),
        SnifferSource.profileOff,
      );
    });
  });

  group('geoSourceOf', () {
    test('the shared repository of the default addresses', () {
      expect(
        geoSourceOf(defaultGeoXUrl.toJson().values.cast<String>()),
        'fastly.jsdelivr.net/gh/MetaCubeX/meta-rules-dat',
      );
    });

    test('null when the databases come from different places', () {
      expect(
        geoSourceOf(['https://a.example/x/geoip.dat', 'https://b.example/x/y']),
        isNull,
      );
    });
  });

  group('TapStreak', () {
    final start = DateTime(2026);
    DateTime at(int ms) => start.add(Duration(milliseconds: ms));

    test('seven quick taps complete it, six do not', () {
      final streak = TapStreak();
      for (var i = 0; i < 6; i++) {
        expect(streak.tap(at(i * 300)), isFalse);
      }
      expect(streak.tap(at(1800)), isTrue);
    });

    test('a pause starts over', () {
      final streak = TapStreak();
      for (var i = 0; i < 6; i++) {
        streak.tap(at(i * 300));
      }
      expect(streak.tap(at(5000)), isFalse);
    });
  });

  test('a script name must be set and free', () {
    bool exists(String name) => name == 'taken';
    expect(
      scriptNameProblem('', current: null, exists: exists),
      ScriptNameProblem.empty,
    );
    expect(
      scriptNameProblem('taken', current: null, exists: exists),
      ScriptNameProblem.taken,
    );
    expect(
      scriptNameProblem('taken', current: 'taken', exists: exists),
      isNull,
    );
    expect(scriptNameProblem('new', current: null, exists: exists), isNull);
  });

  test('IPv6 shows the majority of its three layers', () {
    const vpn = VpnProps(ipv6: true);
    expect(ipv6Enabled(vpn, const ClashConfig(ipv6: true)), isTrue);
    expect(ipv6Enabled(vpn, const ClashConfig()), isFalse);
  });

  test('«Анимация вкладок» saved by an older build is ignored', () {
    final props = AppSettingProps.fromJson(const {'isAnimateToPage': false});
    expect(props.toJson().containsKey('isAnimateToPage'), isFalse);
  });

  group('NetRuleDraft', () {
    final profiles = [
      const Profile(id: 7, label: 'Work', autoUpdateDuration: Duration.zero),
    ];

    test('a new draft waits for a condition', () {
      expect(const NetRuleDraft().problem, NetRuleProblem.noConditions);
    });

    test('a named Wi-Fi needs its name', () {
      const draft = NetRuleDraft(conditions: [WifiNamed('')]);
      expect(draft.problem, NetRuleProblem.emptySsid);
    });

    test('a rule that changes nothing is refused', () {
      const draft = NetRuleDraft(
        conditions: [AnyCellular()],
        vpn: NetworkVpnMode.leave,
      );
      expect(draft.problem, NetRuleProblem.noop);
      expect(draft.copyWith(profileId: () => 7).problem, isNull);
    });

    test('adding a condition twice keeps one', () {
      final draft = const NetRuleDraft()
          .add(const AnyWifi())
          .add(const AnyWifi());
      expect(draft.conditions, [const AnyWifi()]);
    });

    test('saving keeps id, priority and switch, and drops a gone profile', () {
      const initial = NetworkRule(
        id: 3,
        action: NetworkAction.turnOn,
        priority: 5,
        enabled: false,
      );
      final rule = const NetRuleDraft(
        name: '  Home ',
        conditions: [WifiNamed('HOME')],
        vpn: NetworkVpnMode.turnOff,
        profileId: 99,
      ).toRule(initial: initial, profiles: profiles);
      expect(rule.id, 3);
      expect(rule.priority, 5);
      expect(rule.enabled, isFalse);
      expect(rule.name, 'Home');
      expect(rule.action, const NetworkAction(vpn: NetworkVpnMode.turnOff));
    });

    test('a stored rule that points at a gone profile opens as no-op', () {
      const rule = NetworkRule(
        conditions: [AnyCellular()],
        action: NetworkAction(vpn: NetworkVpnMode.leave, profileId: 99),
        priority: 0,
      );
      final draft = NetRuleDraft.of(rule, profiles: profiles);
      expect(draft.profileId, isNull);
      expect(draft.problem, NetRuleProblem.noop);
      expect(
        NetRuleDraft.of(
          rule.copyWith(
            action: const NetworkAction(
              vpn: NetworkVpnMode.leave,
              profileId: 7,
            ),
          ),
          profiles: profiles,
        ).problem,
        isNull,
      );
    });

    test('«this network» names the current one', () {
      expect(
        conditionForNetwork(const NetworkSnapshot.wifi(ssid: '"HOME"')),
        const WifiNamed('HOME'),
      );
      expect(conditionForNetwork(const NetworkSnapshot.wifi()), isNull);
      expect(
        conditionForNetwork(const NetworkSnapshot.cellular()),
        const AnyCellular(),
      );
      expect(conditionForNetwork(const NetworkSnapshot.none()), isNull);
    });
  });

  group('summaries', () {
    late AppLocalizations l;

    setUpAll(() async {
      l = await AppLocalizations.load(const Locale('ru'));
    });

    test('apps: everything, or the mode and how many were picked', () {
      expect(appsSummary(l, const AccessControlProps()), 'Все приложения');
      expect(
        appsSummary(
          l,
          const AccessControlProps(
            enable: true,
            mode: AccessControlMode.acceptSelected,
            acceptList: ['a', 'b'],
          ),
        ),
        'Выбранные · 2 изменено',
      );
    });

    test('network rules: off, what they want now, or manual', () {
      const off = NetworkRulesNow(
        enabled: false,
        snapshot: NetworkSnapshot.none(),
        decision: NetworkDecision.leaveAsIs,
      );
      expect(netRulesSummary(l, off), 'Выкл');
      const stop = NetworkRulesNow(
        enabled: true,
        snapshot: NetworkSnapshot.wifi(ssid: 'HOME'),
        decision: NetworkDecision.stop,
      );
      expect(netRulesSummary(l, stop), 'Вкл · сейчас: VPN выключен');
      const manual = NetworkRulesNow(
        enabled: true,
        snapshot: NetworkSnapshot.wifi(ssid: 'HOME'),
        decision: NetworkDecision.stop,
        manualOverride: NetworkManualOverride.vpnOn,
      );
      expect(netRulesSummary(l, manual), 'Вкл · вручную до смены сети');
    });
  });

  test('profiles with no group are named for a rule «Через VPN»', () async {
    final files = {
      1: 'proxy-groups:\n  - {name: VPN, type: select, proxies: [DIRECT]}\n',
      2: 'proxies: []\nrules: [MATCH,DIRECT]\n',
    };
    expect(
      await profilesWithoutGroups([
        (name: 'Home', id: 1),
        (name: 'Empty', id: 2),
        (name: 'Gone', id: 3),
      ], (id) async => files[id]),
      ['Empty'],
    );
  });
}
