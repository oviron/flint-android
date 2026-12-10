import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flint/common/own_probe.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/profile_setup_service.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diag_rows.dart';
import 'package:flutter_test/flutter_test.dart';

import 'diag_fakes.dart';

void main() {
  group('routeKindOf', () {
    test('reads the node the core finally used', () {
      expect(routeKindOf(tracker('a')), RouteKind.direct);
      expect(
        routeKindOf(tracker('a', chains: ['REJECT-DROP', 'Ads'])),
        RouteKind.block,
      );
      expect(
        routeKindOf(tracker('a', chains: ['nl-1', 'auto', 'Proxy'])),
        RouteKind.vpn,
      );
      expect(routeKindOf(tracker('a', chains: [])), isNull);
    });
  });

  test('the address is the host, else the IP, with its port', () {
    expect(connectionAddress(tracker('a')), '178.217.98.148:853');
    expect(
      connectionAddress(tracker('a', host: 'example.com', port: '443')),
      'example.com:443',
    );
    expect(
      connectionAddress(tracker('a', ip: '2001:db8::1', port: '443')),
      '[2001:db8::1]:443',
    );
  });

  test('the chain reads from the first group to the node', () {
    expect(
      chainText(tracker('a', chains: ['nl-1', 'auto', 'Proxy'])),
      'Proxy → auto → nl-1',
    );
  });

  group('addressRuleFor', () {
    test('a host becomes an exact domain rule', () {
      final rule = addressRuleFor(tracker('a', host: 'Example.COM'))!;
      expect(rule.type, RuleAction.DOMAIN);
      expect(rule.value, 'example.com');
    });

    test('an IP becomes a single-address CIDR', () {
      final v4 = addressRuleFor(tracker('a'))!;
      expect(v4.type, RuleAction.IP_CIDR);
      expect(v4.value, '178.217.98.148/32');
      final v6 = addressRuleFor(tracker('a', ip: '2001:db8::1'))!;
      expect(v6.type, RuleAction.IP_CIDR6);
      expect(v6.value, '2001:db8::1/128');
    });

    test('a host that is an IP is treated as the IP', () {
      final rule = addressRuleFor(tracker('a', host: '9.9.9.9', ip: ''))!;
      expect(rule.type, RuleAction.IP_CIDR);
    });

    test('a connection with no address gives no rule', () {
      expect(addressRuleFor(tracker('a', ip: '')), isNull);
    });
  });

  group('address rule edits', () {
    const rule = AddressRule(RuleAction.IP_CIDR, '178.217.98.148');
    // An imported profile: LAN first, an app routed to its own group, a
    // country rule and the fallback.
    const profile = '''
proxy-groups: []
rules:
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - PROCESS-NAME,com.example,Work
  - GEOIP,RU,DIRECT
  - MATCH,Proxy
''';

    List<String> lines(String yaml) => [
      for (final r in ProfileRulesDocument(yaml).rules) r.serialize(),
    ];

    test('the line targets the exit group, DIRECT or REJECT', () {
      expect(
        addressRoutingRule(rule, toVpn, 'Proxy').serialize(),
        'IP-CIDR,178.217.98.148/32,Proxy,no-resolve',
      );
      expect(
        addressRoutingRule(rule, toBlock, 'Proxy').serialize(),
        'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
      );
      expect(
        addressRoutingRule(
          const AddressRule(RuleAction.DOMAIN, 'example.com'),
          toBypass,
          'Proxy',
        ).serialize(),
        'DOMAIN,example.com,DIRECT',
      );
    });

    test('goes into the run above app routes, '
        'and undo gives back the profile as it was', () {
      final doc = ProfileRulesDocument(profile);
      final line = addressRoutingRule(rule, toBlock, 'Proxy');
      final placed = placeAddressRule(doc.rules, line);
      expect(placed.replaced, isNull);
      final added = doc.withRules(placed.rules);
      expect(lines(added), [
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        'IP-CIDR,178.217.98.148/32,REJECT,no-resolve',
        'PROCESS-NAME,com.example,Work',
        'GEOIP,RU,DIRECT',
        'MATCH,Proxy',
      ]);

      final after = ProfileRulesDocument(added);
      final undone = after.withRules(
        unplaceAddressRule(after.rules, line, placed.replaced, placed.index),
      );
      expect(lines(undone), lines(profile));
      // Byte for byte what the same writer makes of the profile's own rules.
      final rewritten = ProfileRulesDocument(doc.withRules(const []));
      expect(undone, rewritten.withRules(doc.rules));
    });

    test('a block replaces a bypass set for the address in an earlier visit, '
        'and undo brings the bypass back', () {
      // A user's DIRECT /32 has the shape of a safety rule; it is still
      // the rule for this address, not one to stay above the block.
      final bypass = addressRoutingRule(rule, toBypass, 'Proxy');
      final rules = placeAddressRule(
        ProfileRulesDocument(profile).rules,
        bypass,
      ).rules;
      final block = addressRoutingRule(rule, toBlock, 'Proxy');
      final placed = placeAddressRule(rules, block);
      expect(placed.replaced, bypass);
      expect(placed.rules, isNot(contains(bypass)));
      expect(placed.rules.indexOf(block), 1);
      expect(
        judgeRule(
          [for (final r in placed.rules) r.serialize()],
          block,
          host: '',
          ip: '178.217.98.148',
          port: '853',
          process: '',
          inbound: 'Tun',
        ),
        (shadow: null, maybe: null, missing: false),
      );
      expect(
        unplaceAddressRule(placed.rules, block, placed.replaced, placed.index),
        rules,
      );
    });

    test('the run keeps other addresses and stops at the first app route', () {
      const other = TypedRule(
        action: RuleAction.DOMAIN,
        value: 'other.example',
        target: 'REJECT',
      );
      final rules = [
        ...ProfileRulesDocument(profile).rules.take(1),
        other,
        ...ProfileRulesDocument(profile).rules.skip(1),
      ];
      final line = addressRoutingRule(rule, toVpn, 'Proxy');
      final placed = placeAddressRule(rules, line).rules;
      expect(placed.indexOf(line), 2);
      expect(placed[3], isA<TypedRule>());
      expect((placed[3] as TypedRule).action, RuleAction.PROCESS_NAME);
      expect(placed.every(isAboveAppRoutes), isFalse);
      expect(placed.take(3).every(isAboveAppRoutes), isTrue);
    });
  });

  test('undo puts back exactly the line it replaced, '
      'whatever copies of it stand lower', () {
    const direct = TypedRule(
      action: RuleAction.DOMAIN,
      value: 'example.com',
      target: 'DIRECT',
    );
    const broader = TypedRule(
      action: RuleAction.DOMAIN_SUFFIX,
      value: 'example.com',
      target: 'REJECT',
    );
    final rules = <RoutingRule>[direct, broader, direct];
    final block = addressRoutingRule(
      const AddressRule(RuleAction.DOMAIN, 'example.com'),
      toBlock,
      'Proxy',
    );
    final placed = placeAddressRule(rules, block);
    expect(placed.rules, [block, broader, direct]);
    expect(
      unplaceAddressRule(placed.rules, block, placed.replaced, placed.index),
      rules,
    );
  });

  group('judgeRule', () {
    const block = TypedRule(
      action: RuleAction.DOMAIN,
      value: 'example.com',
      target: 'REJECT',
    );
    RuleVerdict judge(
      List<String> lines, {
      String ip = '',
      String port = '443',
      String inbound = 'Tun',
    }) => judgeRule(
      [...lines, block.serialize(), 'MATCH,Proxy'],
      block,
      host: 'example.com',
      ip: ip,
      port: port,
      process: 'com.app',
      inbound: inbound,
    );

    test('a rule that surely matches first with another target shadows', () {
      expect(
        judge(['DOMAIN-SUFFIX,example.com,DIRECT']).shadow,
        'DOMAIN-SUFFIX,example.com,DIRECT',
      );
      expect(
        judge(['PROCESS-NAME,com.app,Work']).shadow,
        'PROCESS-NAME,com.app,Work',
      );
      expect(
        judge(['DST-PORT,400-500,DIRECT']).shadow,
        'DST-PORT,400-500,DIRECT',
      );
      expect(
        judge([
          'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
        ], ip: '192.168.1.5').shadow,
        'IP-CIDR,192.168.0.0/16,DIRECT,no-resolve',
      );
    });

    test('the same target, a miss or the core\'s own traffic do not', () {
      expect(
        judge([
          'DOMAIN-SUFFIX,example.com,REJECT',
          'DOMAIN,other.example,DIRECT',
          'IN-TYPE,INNER,DIRECT',
          'GEOIP,private,DIRECT',
        ], ip: '93.184.216.34'),
        (shadow: null, maybe: null, missing: false),
      );
    });

    test('IN-TYPE is judged by the connection\'s inbound', () {
      const tun = 'IN-TYPE,TUN,DIRECT';
      expect(judge([tun]).shadow, tun);
      expect(judge([tun], inbound: 'HTTP'), (
        shadow: null,
        maybe: null,
        missing: false,
      ));
      expect(judge([tun], inbound: '').maybe, tun);
      // The builder's own INNER line never takes an app's connection.
      expect(judge(['IN-TYPE,INNER,DIRECT'], inbound: ''), (
        shadow: null,
        maybe: null,
        missing: false,
      ));
    });

    test('SOCKS means both SOCKS inbounds, as the core reads it', () {
      const socks = 'IN-TYPE,SOCKS,DIRECT';
      expect(judge([socks], inbound: 'Socks5').shadow, socks);
      expect(judge([socks], inbound: 'Socks4').shadow, socks);
      expect(judge([socks], inbound: 'HTTP').shadow, isNull);
      expect(
        judge(['IN-TYPE,http/Socks5,DIRECT'], inbound: 'Socks5').shadow,
        'IN-TYPE,http/Socks5,DIRECT',
      );
    });

    test('source rules are read against the connection\'s source', () {
      const lan = 'IP-CIDR,192.168.1.0/24,DIRECT,src';
      RuleVerdict from(String sourceIP, List<String> lines) => judgeRule(
        [...lines, block.serialize(), 'MATCH,Proxy'],
        block,
        host: 'example.com',
        ip: '',
        port: '443',
        process: '',
        inbound: 'HTTP',
        sourceIP: sourceIP,
        sourcePort: '50000',
      );
      expect(from('192.168.1.10', [lan]).shadow, lan);
      expect(from('10.0.0.2', [lan]), (
        shadow: null,
        maybe: null,
        missing: false,
      ));
      expect(from('', [lan]).maybe, lan);
      expect(
        from('192.168.1.10', ['SRC-IP-CIDR,192.168.0.0/16,DIRECT']).shadow,
        'SRC-IP-CIDR,192.168.0.0/16,DIRECT',
      );
      expect(
        from('10.0.0.2', ['SRC-PORT,50000,DIRECT']).shadow,
        'SRC-PORT,50000,DIRECT',
      );
      expect(
        from('10.0.0.2', ['IN-PORT,7890,DIRECT']).maybe,
        'IN-PORT,7890,DIRECT',
      );
    });

    test('a rule that never reached the config is missing', () {
      expect(
        judgeRule(
          ['MATCH,Proxy'],
          block,
          host: 'example.com',
          ip: '',
          port: '443',
          process: '',
          inbound: 'Tun',
        ).missing,
        isTrue,
      );
    });

    test('what cannot be judged here is reported as maybe', () {
      final verdict = judge(['GEOIP,NL,DIRECT', 'RULE-SET,ads,DIRECT']);
      expect(verdict.shadow, isNull);
      expect(verdict.maybe, 'GEOIP,NL,DIRECT');
    });
  });

  group('the check reads the config the core is built from', () {
    SetupState state(OverwriteType type, {Script? script}) => SetupState(
      profileId: 1,
      profileLastUpdateDate: 1,
      overwriteType: type,
      addedRules: const [Rule(id: 1, value: 'DOMAIN,example.com,DIRECT')],
      script: script,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: const {},
    );
    const block = TypedRule(
      action: RuleAction.DOMAIN,
      value: 'example.com',
      target: 'REJECT',
    );

    Future<List<String>> build(
      SetupState setupState, {
      List<String> Function(List<String> rules)? script,
    }) async {
      final service = ProfileSetupService(
        loadRawProfile: (_) async => {
          'rules': [block.serialize(), 'MATCH,Proxy'],
        },
        evaluateScript: (_, raw) async => {
          ...raw,
          'rules': script!((raw['rules'] as List).cast<String>()),
        },
        loadScriptContent: (_) async => 'main',
      );
      final config = await service.buildConfig(
        ProfileSetupRequest(
          setupState: setupState,
          patchConfig: defaultClashConfig,
          routeMode: RouteMode.config,
          overrideDns: false,
          appendSystemDns: false,
          profilesPath: '/profiles',
          defaultUserAgent: 'ua',
          geoUpdateInterval: GeoUpdateInterval.off,
        ),
      );
      return [for (final r in config['rules'] as List) '$r'];
    }

    RuleVerdict judge(List<String> rules) => judgeRule(
      rules,
      block,
      host: 'example.com',
      ip: '',
      port: '443',
      process: '',
      inbound: 'Tun',
    );

    test('«Через VPN» stored as @VPN follows a renamed exit group', () async {
      // The subscription renamed «Proxy A» to «Proxy B» since the rule.
      final service = ProfileSetupService(
        loadRawProfile: (_) async => {
          'proxy-groups': [
            {
              'name': 'Proxy B',
              'type': 'select',
              'proxies': ['n'],
            },
          ],
          'rules': ['MATCH,Proxy B'],
        },
        evaluateScript: (_, raw) async => raw,
        loadScriptContent: (_) async => null,
      );
      final config = await service.buildConfig(
        ProfileSetupRequest(
          setupState: state(OverwriteType.standard).copyWith(
            addedRules: const [Rule(id: 1, value: 'DOMAIN,example.com,@VPN')],
          ),
          patchConfig: defaultClashConfig,
          routeMode: RouteMode.config,
          overrideDns: false,
          appendSystemDns: false,
          profilesPath: '/profiles',
          defaultUserAgent: 'ua',
          geoUpdateInterval: GeoUpdateInterval.off,
        ),
      );
      final rules = [for (final r in config['rules'] as List) '$r'];
      final exit = exitGroupOfConfig(config);
      expect(exit, 'Proxy B');
      const vpn = TypedRule(
        action: RuleAction.DOMAIN,
        value: 'example.com',
        target: 'Proxy B',
      );
      expect(rules, contains(vpn.serialize()));
      expect(
        judgeRule(
          rules,
          vpn,
          host: 'example.com',
          ip: '',
          port: '443',
          process: '',
          inbound: 'Tun',
        ),
        (shadow: null, maybe: null, missing: false),
      );
    });

    test('the standard Override comes first and hides the rule', () async {
      final rules = await build(state(OverwriteType.standard));
      expect(judge(rules).shadow, 'DOMAIN,example.com,DIRECT');
    });

    test('with a script, the stored Override is left out '
        'and what the script puts first counts', () async {
      final script = Script(id: 1, label: 's', lastUpdateTime: DateTime(2026));
      final untouched = await build(
        state(OverwriteType.script, script: script),
        script: (rules) => rules,
      );
      expect(judge(untouched), (shadow: null, maybe: null, missing: false));

      final reordered = await build(
        state(OverwriteType.script, script: script),
        script: (rules) => ['DOMAIN-KEYWORD,example,DIRECT', ...rules],
      );
      expect(judge(reordered).shadow, 'DOMAIN-KEYWORD,example,DIRECT');

      // A script that puts the TUN inbound first: the connection comes in
      // through the tunnel, so that line wins.
      final inType = await build(
        state(OverwriteType.script, script: script),
        script: (rules) => ['IN-TYPE,TUN,DIRECT', ...rules],
      );
      expect(inType.first, 'IN-TYPE,INNER,DIRECT');
      expect(judge(inType).shadow, 'IN-TYPE,TUN,DIRECT');
    });
  });

  test('only Flint\'s probe connections count, not an app\'s', () {
    final probe = tracker(
      'p',
      host: 'ipinfo.io',
      chains: ['nl-1', 'Proxy'],
      specialProxy: 'Proxy',
    );
    // An app reaches the same host directly at the same time.
    final app = tracker('a', host: 'ipinfo.io', chains: ['DIRECT']);
    expect(probeConnections([app, probe]), {'p': probe});
  });

  test('the probe of another check, run before this one\'s turn, is not '
      'this one\'s', () async {
    final home = tracker(
      'home',
      host: 'ipinfo.io',
      chains: const ['DIRECT'],
      specialProxy: 'GLOBAL',
    );
    final mine = tracker(
      'mine',
      host: 'ipinfo.io',
      chains: const ['nl-1', 'Proxy'],
      specialProxy: 'Proxy',
    );
    final turn = Completer<void Function()>();
    final ended = Completer<String>();
    // Home's probe runs while this check waits for its turn; then Home's
    // check ends and this one's probe runs.
    var listed = [home];
    final pending = probesOfOwnTurn<String>(
      check: (onTurn) {
        turn.complete(onTurn);
        return ended.future;
      },
      connections: () async => listed,
      every: const Duration(milliseconds: 2),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    listed = [mine];
    (await turn.future)();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    ended.complete('answer');
    final (answer, seen) = await pending;
    expect(answer, 'answer');
    expect(seen.keys, ['mine']);
  });

  test('a list that comes back after the check ended is not read', () async {
    final next = tracker(
      'next',
      host: 'ipinfo.io',
      chains: const ['DIRECT'],
      specialProxy: 'GLOBAL',
    );
    final ended = Completer<String>();
    final read = Completer<List<TrackerInfo>>();
    final pending = probesOfOwnTurn<String>(
      check: (onTurn) {
        onTurn();
        return ended.future;
      },
      connections: () => read.future,
    );
    await Future<void>.delayed(Duration.zero);
    // The check ends, the next one begins, and only then the core answers.
    ended.complete('answer');
    await Future<void>.delayed(Duration.zero);
    read.complete([next]);
    final (_, seen) = await pending;
    expect(seen, isEmpty);
  });

  test('the probe route is that of the app\'s own request', () {
    RouteKind? of(
      CheckRoute route, {
      bool directMode = false,
      List<ChainExit?> coreProbe = const [],
    }) => probeRoute(
      coreProbe,
      route: route,
      answered: true,
      directMode: directMode,
    );
    expect(of(CheckRoute.viaCore), RouteKind.vpn);
    // A rule sent the check's site out directly, or the request went around.
    expect(of(CheckRoute.direct), RouteKind.direct);
    expect(of(CheckRoute.around), RouteKind.direct);
    // The core's probe is not the app's request: it tells nothing with the
    // tunnel up.
    for (final route in [CheckRoute.unconfirmed, CheckRoute.tunnelBroken]) {
      expect(of(route, coreProbe: [ChainExit.proxy]), isNull, reason: '$route');
    }
    expect(of(CheckRoute.unconfirmed, directMode: true), RouteKind.direct);
  });

  test('without the tunnel the core\'s own probe tells, when seen once', () {
    RouteKind? of(List<ChainExit?> coreProbe, {bool answered = true}) =>
        probeRoute(
          coreProbe,
          route: CheckRoute.none,
          answered: answered,
          directMode: false,
        );
    expect(of([ChainExit.proxy]), RouteKind.vpn);
    expect(of([ChainExit.direct]), RouteKind.direct);
    expect(of([ChainExit.block]), RouteKind.block);
    expect(of([null]), isNull);
    expect(of([]), isNull);
    expect(of([ChainExit.proxy, ChainExit.proxy]), isNull);
    expect(of([ChainExit.proxy], answered: false), isNull);
  });

  test('the Override rule for the same address is found to replace', () {
    final line = addressRoutingRule(
      const AddressRule(RuleAction.DOMAIN, 'example.com'),
      toBlock,
      'Proxy',
    );
    const own = Rule(id: 7, value: 'DOMAIN,Example.com,DIRECT');
    expect(
      overrideFor(const [Rule(id: 6, value: 'GEOIP,RU,DIRECT'), own], line),
      own,
    );
    expect(
      overrideFor(const [Rule(id: 6, value: 'GEOIP,RU,DIRECT')], line),
      isNull,
    );
  });

  test('198.18.0.0/15 is fake-ip, nothing else is', () {
    expect(isFakeIp('198.18.0.14'), isTrue);
    expect(isFakeIp('198.19.255.1'), isTrue);
    expect(isFakeIp('198.20.0.1'), isFalse);
    expect(isFakeIp('2001:db8::1'), isFalse);
    expect(isFakeIp('fastly.net'), isFalse);
  });

  test('«по времени» puts the newest connection first', () {
    final now = DateTime(2026, 12, 8, 15);
    final state = TrackerInfosState(
      trackerInfos: [
        tracker('old', start: now.subtract(const Duration(minutes: 5))),
        tracker('new', start: now),
      ],
    );
    expect(sortedConnections(state).map((t) => t.id), ['new', 'old']);
    final byTraffic = state.copyWith(sortType: ConnectionsSortType.traffic);
    expect(sortedConnections(byTraffic), hasLength(2));
  });

  test('durations split into hours, minutes and seconds', () {
    final d = splitDuration(
      const Duration(minutes: 38, seconds: 19).inMilliseconds,
    );
    expect((d.h, d.m, d.s), (0, 38, 19));
  });

  test('bytes read as «1.6 KB» in the app\'s language', () async {
    await AppLocalizations.load(const Locale('en'));
    expect(bytesText(1638), '1.6 KB');
    await AppLocalizations.load(const Locale('ru'));
    expect(bytesText(1638), '1,6 КБ');
    expect(bytesText(16 * 1024 * 1024), '16 МБ');
  });

  test(
    'a connection of this minute reads «только что», not «Только что»',
    () async {
      await AppLocalizations.load(const Locale('ru'));
      final fresh = tracker('a').copyWith(start: DateTime.now());
      expect(connectionSummary(fresh), contains(' · только что · '));
      final older = fresh.copyWith(
        start: DateTime.now().subtract(const Duration(minutes: 1, seconds: 5)),
      );
      expect(connectionSummary(older), contains(' · 1 минуту назад · '));
    },
  );
}
