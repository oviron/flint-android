import 'dart:convert';

import 'package:flint/common/share_link.dart';
import 'package:flint/ingest/singbox.dart';
import 'package:flint/ingest/xray.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ML-KEM REALITY fingerprint gating', () {
    test('carriesMlkemFingerprint matches desktop carriesMLKEM', () {
      expect(carriesMlkemFingerprint('firefox'), isTrue);
      expect(carriesMlkemFingerprint('chrome155'), isTrue);
      expect(carriesMlkemFingerprint('chrome'), isFalse);
      expect(carriesMlkemFingerprint('random'), isFalse);
      expect(carriesMlkemFingerprint('safari'), isFalse);
      expect(carriesMlkemFingerprint(''), isFalse);
      expect(carriesMlkemFingerprint(null), isFalse);
    });

    test(
      'share_link VLESS REALITY sets support-x25519mlkem768 only for PQ fps',
      () {
        final ff = parseShareLink(
          'vless://11111111-1111-1111-1111-111111111111@example.com:443'
          '?security=reality&pbk=PUBKEY&sid=ab12&fp=firefox&sni=cdn.example'
          '&encryption=mlkem768x25519plus.native.0rtt.TEST#ff',
        )!;
        expect(ff['client-fingerprint'], 'firefox');
        expect(ff['encryption'], 'mlkem768x25519plus.native.0rtt.TEST');
        expect((ff['reality-opts'] as Map)['support-x25519mlkem768'], isTrue);

        final chrome = parseShareLink(
          'vless://11111111-1111-1111-1111-111111111111@example.com:443'
          '?security=reality&pbk=PUBKEY&sid=ab12&fp=chrome&sni=cdn.example#ch',
        )!;
        expect(
          (chrome['reality-opts'] as Map).containsKey('support-x25519mlkem768'),
          isFalse,
        );
      },
    );

    test('xray VLESS REALITY sets support-x25519mlkem768 only for PQ fps', () {
      final res = parseXrayJson(
        jsonEncode([
          {
            'remarks': 'test',
            'outbounds': [
              {
                'protocol': 'vless',
                'settings': {
                  'vnext': [
                    {
                      'address': 'example.com',
                      'port': 443,
                      'users': [
                        {
                          'id': '11111111-1111-1111-1111-111111111111',
                          'encryption': 'mlkem768x25519plus.native.0rtt.TEST',
                        },
                      ],
                    },
                  ],
                },
                'streamSettings': {
                  'network': 'tcp',
                  'security': 'reality',
                  'realitySettings': {
                    'serverName': 'cdn.example',
                    'publicKey': 'PUBKEY',
                    'shortId': 'ab12',
                    'fingerprint': 'firefox',
                  },
                },
              },
            ],
          },
        ]),
        fingerprint: 'upstream',
      );
      final proxy = res.single;
      expect(proxy['encryption'], 'mlkem768x25519plus.native.0rtt.TEST');
      expect((proxy['reality-opts'] as Map)['support-x25519mlkem768'], isTrue);
    });

    test(
      'sing-box VLESS REALITY sets support-x25519mlkem768 for chrome155',
      () {
        final proxies = parseSingbox({
          'outbounds': [
            {
              'type': 'vless',
              'tag': 'pq',
              'server': 'example.com',
              'server_port': 443,
              'uuid': '11111111-1111-1111-1111-111111111111',
              'encryption': 'mlkem768x25519plus.native.0rtt.TEST',
              'tls': {
                'enabled': true,
                'server_name': 'cdn.example',
                'utls': {'enabled': true, 'fingerprint': 'chrome155'},
                'reality': {
                  'enabled': true,
                  'public_key': 'PUBKEY',
                  'short_id': 'ab12',
                },
              },
            },
          ],
        })!;
        final proxy = proxies.single;
        expect(proxy['encryption'], 'mlkem768x25519plus.native.0rtt.TEST');
        expect(
          (proxy['reality-opts'] as Map)['support-x25519mlkem768'],
          isTrue,
        );
      },
    );
  });

  group('Non-blocking weak cipher warnings', () {
    test('warns on aes-128-*, legacy SS stream ciphers, and VMess auto', () {
      expect(weakCipherWarning('ss', 'aes-128-gcm'), isNotNull);
      expect(weakCipherWarning('ss', 'rc4-md5'), isNotNull);
      expect(weakCipherWarning('ss', 'chacha20'), isNotNull);
      expect(weakCipherWarning('vmess', 'auto'), isNotNull);

      expect(weakCipherWarning('ss', 'aes-256-gcm'), isNull);
      expect(weakCipherWarning('ss', 'chacha20-ietf-poly1305'), isNull);
      expect(weakCipherWarning('ss', '2022-blake3-aes-256-gcm'), isNull);
      expect(weakCipherWarning('vmess', 'aes-256-gcm'), isNull);
    });

    test('collectWeakCipherWarnings collects without blocking parse', () {
      final proxies = parseSingbox({
        'outbounds': [
          {
            'type': 'shadowsocks',
            'tag': 'legacy-ss',
            'server': 'example.com',
            'server_port': 8388,
            'method': 'aes-128-gcm',
            'password': 'pass',
          },
          {
            'type': 'vmess',
            'tag': 'auto-vmess',
            'server': 'example.com',
            'server_port': 443,
            'uuid': '11111111-1111-1111-1111-111111111111',
            'security': 'auto',
          },
          {
            'type': 'shadowsocks',
            'tag': 'strong-ss',
            'server': 'example.com',
            'server_port': 8389,
            'method': '2022-blake3-aes-256-gcm',
            'password': 'pass',
          },
        ],
      })!;
      expect(proxies, hasLength(3));
      final warnings = collectWeakCipherWarnings(proxies);
      expect(warnings, hasLength(2));
    });
  });

  group('WireGuard pre-shared-key non-blocking warnings', () {
    test('warns when WireGuard proxy omits pre-shared-key', () {
      final w = wireguardPskWarning({
        'name': 'wg-no-psk',
        'type': 'wireguard',
        'server': 'wg.example.com',
        'port': 51820,
      });
      expect(w, isNotNull);
      expect(w, contains('wg-no-psk'));
      expect(w, contains('pre-shared-key'));
    });

    test('does not warn when top-level pre-shared-key is set', () {
      final w = wireguardPskWarning({
        'name': 'wg-psk',
        'type': 'wireguard',
        'server': 'wg.example.com',
        'port': 51820,
        'pre-shared-key': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      });
      expect(w, isNull);
    });

    test('checks peers list when top-level pre-shared-key is absent', () {
      expect(
        wireguardPskWarning({
          'name': 'wg-peers-ok',
          'type': 'wireguard',
          'peers': [
            {
              'server': 'wg.example.com',
              'port': 51820,
              'pre-shared-key': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
            },
          ],
        }),
        isNull,
      );
      expect(
        wireguardPskWarning({
          'name': 'wg-peers-missing',
          'type': 'wireguard',
          'peers': [
            {'server': 'wg.example.com', 'port': 51820},
          ],
        }),
        isNotNull,
      );
      expect(
        wireguardPskWarning({
          'name': 'wg-peers-override',
          'type': 'wireguard',
          'pre-shared-key': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
          'peers': [
            {
              'server': 'wg.example.com',
              'port': 51820,
              'pre-shared-key': 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
            },
            {'server': 'wg2.example.com', 'port': 51820},
          ],
        }),
        isNotNull,
      );
    });

    test('collectWeakCipherWarnings includes WireGuard PSK warning', () {
      final warnings = collectWeakCipherWarnings([
        {'name': 'wg1', 'type': 'wireguard', 'server': 'wg.example.com'},
        {'name': 'vless1', 'type': 'vless', 'server': 'v.example.com'},
      ]);
      expect(warnings, hasLength(1));
      expect(warnings.single, contains('wg1'));
    });
  });
}
