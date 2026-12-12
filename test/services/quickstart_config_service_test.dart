import 'dart:convert';

import 'package:flint/common/yaml.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

String _b64(String s) => base64.encode(utf8.encode(s));

void main() {
  group('synthesizeConfig', () {
    test('wraps proxies into the node envelope (topology only)', () {
      final cfg = synthesize((
        proxies: [
          {'name': 'n1', 'type': 'vless', 'server': '1.2.3.4', 'port': 443},
        ],
        groups: null,
        skipped: 0,
        refused: const [],
      ));
      expect((cfg['proxies'] as List).length, 1);

      final groups = cfg['proxy-groups'] as List;
      expect(groups.length, 1);
      expect(groups.first['name'], 'PROXY');
      expect(groups.first['type'], 'url-test');
      expect(groups.first['proxies'], ['n1']);

      // Routing is added by the model writer, not assembled here.
      expect(cfg.containsKey('rules'), false);
      // No dns block: rely on the app's hardened model defaults.
      expect(cfg.containsKey('dns'), false);
    });

    test('applyQuickStartRouting adds the full-tunnel rule via the writer', () {
      final envelope = yaml.encode(
        synthesize((
          proxies: [
            {'name': 'n1', 'type': 'vless', 'server': '1.2.3.4', 'port': 443},
          ],
          groups: null,
          skipped: 0,
          refused: const [],
        )),
      );
      final full = applyQuickStartRouting(envelope);
      expect(ProfileRulesDocument(full).rules.map((r) => r.serialize()), [
        'MATCH,PROXY',
      ]);
      // The envelope's nodes and exit group survive untouched.
      expect(full, contains('n1'));
      expect(ProfileRulesDocument(full).proxyGroups.single.name, 'PROXY');
    });

    // A pasted key is the whole device's VPN: no tun package list, which
    // the VPN service reads as every app (an empty whitelist would keep
    // Flint alone in the tunnel and let every other app bypass it).
    test('a pasted link sends every app through the tunnel', () async {
      final bytes = await artifactToConfigBytes(
        normalize('vless://uuid-1@1.2.3.4:443?security=tls&type=tcp#node'),
      );
      final text = utf8.decode(bytes!);
      expect(text, isNot(contains('include-package')));
      expect(text, isNot(contains('exclude-package')));
      final doc = ProfileRulesDocument(text);
      expect(doc.includedPackages, isEmpty);
      expect(doc.excludedPackages, isEmpty);
      final config = Map<String, dynamic>.from(loadYaml(text) as Map);
      expect(aclFromTunYaml(config), isNull);
      expect(
        resolveEffectiveAccessControl(
          isGlobalMode: false,
          profileConfig: config,
        ).enable,
        false,
      );
    });

    test('a pasted base64 list sends every app through the tunnel', () async {
      final bytes = await artifactToConfigBytes(
        normalize(_b64('vless://u1@1.2.3.4:443?security=tls&type=tcp#a\n')),
      );
      final text = utf8.decode(bytes!);
      expect(text, isNot(contains('include-package')));
      expect(text, isNot(contains('exclude-package')));
    });

    test('assigns unique non-empty names', () {
      final cfg = synthesize((
        proxies: [
          {'type': 'vless', 'server': 'a', 'port': 1},
          {'name': '', 'type': 'vless', 'server': 'b', 'port': 2},
          {'name': 'dup', 'type': 'ss', 'server': 'c', 'port': 3},
          {'name': 'dup', 'type': 'ss', 'server': 'd', 'port': 4},
        ],
        groups: null,
        skipped: 0,
        refused: const [],
      ));
      final proxies = (cfg['proxies'] as List).cast<Map<String, dynamic>>();
      final names = proxies.map((p) => p['name'] as String).toList();
      expect(
        names.toSet().length,
        names.length,
        reason: 'names must be unique',
      );
      expect(names.every((n) => n.isNotEmpty), true);
      expect(
        (cfg['proxy-groups'] as List).first['proxies'],
        names,
        reason: 'group references every proxy by its final name',
      );
    });

    test('throws on empty proxy list (caller guards node-count)', () {
      expect(
        () => synthesize((
          proxies: <Map<String, dynamic>>[],
          groups: null,
          skipped: 0,
          refused: const [],
        )),
        throwsArgumentError,
      );
    });
  });

  group('deriveSubscriptionName', () {
    test('base64: profile-title is decoded', () {
      expect(
        deriveSubscriptionName(
          profileTitle: 'base64:${_b64('GoVPN')}',
          url: '',
        ),
        'GoVPN',
      );
    });

    test('plain profile-title is verbatim, never base64-decoded', () {
      expect(deriveSubscriptionName(profileTitle: 'GoVPN', url: ''), 'GoVPN');
      // A plain title that happens to be valid base64 stays literal.
      expect(
        deriveSubscriptionName(profileTitle: 'R29WUE4=', url: ''),
        'R29WUE4',
      );
    });

    test('malformed base64: title falls through to filename', () {
      expect(
        deriveSubscriptionName(
          profileTitle: 'base64:@@@not-base64',
          dispositionFilename: 'GoVPN',
          url: '',
        ),
        'GoVPN',
      );
    });

    test('non-alphanumeric title (emoji/flag) falls through, not "sub"', () {
      expect(
        deriveSubscriptionName(
          profileTitle: '🇷🇺',
          dispositionFilename: 'GoVPN',
          url: '',
        ),
        'GoVPN',
      );
    });

    test('disposition filename when no title (key-safe)', () {
      expect(
        deriveSubscriptionName(
          dispositionFilename: 'GoVPN_7416285898',
          url: '',
        ),
        'GoVPN-7416285898',
      );
    });

    test('host fallback when no title or filename', () {
      expect(
        deriveSubscriptionName(url: 'https://m7.gosapi.com/sub/abc'),
        'm7-gosapi-com',
      );
    });

    test('all empty -> "sub"', () {
      expect(deriveSubscriptionName(url: ''), 'sub');
    });

    test('normalizeSubKey keeps case, collapses runs, trims edges', () {
      expect(normalizeSubKey('My Sub | Main'), 'My-Sub-Main');
      expect(normalizeSubKey('  -Go VPN-  '), 'Go-VPN');
      expect(normalizeSubKey('🎉'), isNull);
      expect(normalizeSubKey(''), isNull);
    });

    test('disposition filename loses its config extension', () {
      expect(
        deriveSubscriptionName(dispositionFilename: 'Home.yaml', url: ''),
        'Home',
      );
    });
  });

  group('subscriptionTitle', () {
    test('plain Profile-Title, trimmed', () {
      expect(
        subscriptionTitle(
          profileTitle: '  Мой VPN ',
          disposition: 'attachment; filename="Home.yaml"',
        ),
        'Мой VPN',
      );
    });

    test('base64: Profile-Title in any case, UTF-8, unpadded or URL-safe', () {
      expect(
        subscriptionTitle(profileTitle: 'base64:${_b64('Мой VPN')}'),
        'Мой VPN',
      );
      expect(subscriptionTitle(profileTitle: 'BASE64: R29WUE4'), 'GoVPN');
      expect(subscriptionTitle(profileTitle: 'base64:0J_QvtC8'), 'Пом');
    });

    test('malformed base64 falls back to the filename', () {
      const disposition = 'attachment; filename="Home.yaml"';
      expect(
        subscriptionTitle(profileTitle: 'base64:@@@', disposition: disposition),
        'Home',
      );
      // Valid base64 that is not UTF-8.
      expect(
        subscriptionTitle(
          profileTitle: 'base64:/w==',
          disposition: disposition,
        ),
        'Home',
      );
      // Nor a plain title whose bytes were not UTF-8 (Windows-1251 "Дом").
      expect(
        subscriptionTitle(profileTitle: 'D\uFFFDm', disposition: disposition),
        'Home',
      );
      // A title with a control character is no name either.
      expect(
        subscriptionTitle(
          profileTitle: 'base64:${_b64('a\u0007b')}',
          disposition: disposition,
        ),
        'Home',
      );
    });

    test('the filename without folder and config extension', () {
      for (final (header, title) in [
        ('attachment; filename="Home.yaml"', 'Home'),
        ('attachment; filename="Mobile.YML"', 'Mobile'),
        ('attachment; filename="sub.txt"', 'sub'),
        ('attachment; filename="a.json"', 'a'),
        ('attachment; filename="b.conf"', 'b'),
        ('attachment; filename="dir/Blacklist.yaml"', 'Blacklist'),
        ('attachment; filename="v1.2"', 'v1.2'),
        ('attachment; filename=".yaml"', null),
      ]) {
        expect(subscriptionTitle(disposition: header), title, reason: header);
      }
    });

    test('filename*= UTF-8 form', () {
      expect(
        subscriptionTitle(
          disposition: "attachment; filename*=UTF-8''%D0%94%D0%BE%D0%BC.yaml",
        ),
        'Дом',
      );
      // A malformed escape leaves the plain filename.
      expect(
        subscriptionTitle(
          disposition:
              "attachment; filename*=UTF-8''%E0%A4%A; filename=\"Home.yaml\"",
        ),
        'Home',
      );
    });

    test('no title, no filename: null', () {
      expect(subscriptionTitle(), isNull);
      expect(
        subscriptionTitle(profileTitle: ' ', disposition: 'attachment'),
        isNull,
      );
    });

    test('at most 100 characters', () {
      expect(subscriptionTitle(profileTitle: 'я' * 150), 'я' * 100);
    });
  });

  group('subscriptionLabel', () {
    const disposition = 'attachment; filename="Home.yaml"';

    test('a first download takes the clean name', () {
      expect(subscriptionLabel('', disposition: disposition), 'Home');
      expect(
        subscriptionLabel('', profileTitle: 'base64:${_b64('Дом')}'),
        'Дом',
      );
    });

    test('the old auto name, the raw filename, is replaced', () {
      expect(subscriptionLabel('Home.yaml', disposition: disposition), 'Home');
      expect(
        subscriptionLabel(
          'Home.yaml',
          profileTitle: 'Домашний',
          disposition: disposition,
        ),
        'Домашний',
      );
    });

    test("a person's label stays", () {
      expect(subscriptionLabel('Дом', disposition: disposition), 'Дом');
      expect(
        subscriptionLabel(
          'Home.yml',
          profileTitle: 'Other',
          disposition: disposition,
        ),
        'Home.yml',
      );
    });

    test('nothing from the provider leaves the label', () {
      expect(subscriptionLabel('Home.yaml'), 'Home.yaml');
      expect(subscriptionLabel(''), '');
    });
  });
}
