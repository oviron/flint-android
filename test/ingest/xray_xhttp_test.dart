import 'dart:convert';

import 'package:flint/common/share_link.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/xray.dart';
import 'package:flutter_test/flutter_test.dart';

// Xray JSON and the share link of the same XHTTP settings are one reading
// (`xhttpOpts`): the same node, or the same refusal.

const _link =
    'vless://00000000-0000-4000-8000-000000000001@c.example:443'
    '?type=xhttp&security=reality&pbk=K&sni=c.example&path=%2Fx';

String _xray(Map<String, dynamic> xhttpSettings, {String remark = 'r'}) =>
    jsonEncode([
      {
        'remarks': remark,
        'outbounds': [
          {
            'protocol': 'vless',
            'settings': {
              'vnext': [
                {
                  'address': 'c.example',
                  'port': 443,
                  'users': [
                    {'id': '00000000-0000-4000-8000-000000000001'},
                  ],
                },
              ],
            },
            'streamSettings': {
              'network': 'xhttp',
              'security': 'reality',
              'realitySettings': {'publicKey': 'K', 'serverName': 'c.example'},
              'xhttpSettings': xhttpSettings,
            },
          },
        ],
      },
    ]);

Map<String, dynamic> _fromLink(Map<String, dynamic> extra, {String top = ''}) {
  final e = Uri.encodeQueryComponent(jsonEncode(extra));
  return parseShareLink('$_link$top&extra=$e#x')!['xhttp-opts']
      as Map<String, dynamic>;
}

Map<String, dynamic> _fromJson(Map<String, dynamic> xhttpSettings) =>
    parseXrayJson(_xray(xhttpSettings)).single['xhttp-opts']
        as Map<String, dynamic>;

// The reason an Xray JSON with [xhttpSettings] is refused; fails when it is
// imported.
String _refused(Map<String, dynamic> xhttpSettings) {
  final n = normalize(_xray(xhttpSettings));
  expect(n.proxies, isEmpty);
  expect(n.skipped, 1);
  expect(n.refused, hasLength(1));
  return n.refused.single;
}

void main() {
  const extras = <String, Map<String, dynamic>>{
    'every key': {
      'xPaddingBytes': '100-1000',
      'xPaddingObfsMode': true,
      'xPaddingKey': 'k',
      'xPaddingHeader': 'X-P',
      'xPaddingPlacement': 'header',
      'xPaddingMethod': 'tokenish',
      'uplinkHTTPMethod': 'PUT',
      'uplinkDataPlacement': 'body',
      'uplinkDataKey': 'd',
      'scMaxEachPostBytes': 1000000,
      'scMinPostsIntervalMs': '10-50',
      'noGRPCHeader': true,
      'xmux': {
        'maxConcurrency': '8-16',
        'hMaxRequestTimes': 100,
        'hKeepAlivePeriod': 15,
      },
    },
    'zeros are the defaults': {
      'xPaddingBytes': 0,
      'scMaxEachPostBytes': '0',
      'scMinPostsIntervalMs': '0-0',
      'xmux': {'maxConnections': 0, 'hKeepAlivePeriod': 0},
    },
    'padding only keeps the xmux defaults': {'xPaddingBytes': '100-1000'},
    'empty': <String, dynamic>{},
  };

  group('Xray JSON xhttpSettings match the share link', () {
    for (final MapEntry(key: name, value: extra) in extras.entries) {
      test('extra: $name', () {
        final link = _fromLink(extra, top: '&host=h.example&mode=packet-up');
        final json = _fromJson({
          'path': '/x',
          'host': 'h.example',
          'mode': 'packet-up',
          'extra': extra,
        });
        expect(json, link);
      });

      test('the same keys at the top of xhttpSettings: $name', () {
        expect(_fromJson({'path': '/x', ...extra}), _fromLink(extra));
      });
    }

    test('zeros never reach the core', () {
      final opts = _fromJson({
        'path': '/x',
        'xPaddingBytes': 0,
        'scMaxEachPostBytes': 0,
        'scMinPostsIntervalMs': '0-0',
      });
      expect(opts.keys, ['path', 'mode', 'reuse-settings']);
    });

    test('with extra, the other top keys are not read, as in Xray', () {
      expect(
        _fromJson({
          'path': '/x',
          'scMaxEachPostBytes': 0,
          'extra': {'xPaddingBytes': '100-1000'},
        }),
        _fromLink({'xPaddingBytes': '100-1000'}),
      );
    });

    test('a null extra reads as an empty one', () {
      expect(
        _fromJson({'path': '/x', 'xPaddingBytes': 'junk', 'extra': null}),
        _fromLink({}),
      );
    });

    test('reuseSettings is the older spelling of xmux', () {
      const xmux = {'maxConcurrency': '10-20', 'maxConnections': 5};
      expect(
        _fromJson({'path': '/x', 'reuseSettings': xmux}),
        _fromLink({'xmux': xmux}),
      );
    });
  });

  group('Xray JSON xhttpSettings refused with a reason', () {
    test('a key the core would lose', () {
      final reason = _refused({
        'path': '/x',
        'extra': {
          'scMaxBufferedPosts': 30,
          'xmux': <String, dynamic>{'x': 1},
        },
      });
      expect(
        reason,
        'r: xhttpSettings.extra: unsupported fields: scMaxBufferedPosts, xmux.x',
      );
    });

    test('a range the core reads otherwise', () {
      expect(
        _refused({'path': '/x', 'scMaxEachPostBytes': '1000-1'}),
        'r: xhttpSettings.scMaxEachPostBytes: '
        'expected a number or a range like 100-1000',
      );
    });

    test('a host in extra that contradicts the top one', () {
      expect(
        _refused({
          'path': '/x',
          'host': 'a.example',
          'extra': {'host': 'b.example'},
        }),
        'r: xhttpSettings.extra.host: "b.example" contradicts "a.example"',
      );
    });

    test('an extra that is not an object', () {
      expect(
        _refused({'path': '/x', 'extra': 'x'}),
        'r: xhttpSettings.extra: is not a JSON object',
      );
    });

    test('reuseSettings beside xmux', () {
      expect(
        _refused({
          'path': '/x',
          'reuseSettings': {'maxConcurrency': '1'},
          'xmux': {'maxConcurrency': '1'},
        }),
        'r: xhttpSettings.reuseSettings: contradicts xmux',
      );
    });

    test('the share link of the same settings is refused too', () {
      final (:proxy, :refusal) = readShareLink(
        '$_link&extra=${Uri.encodeQueryComponent('{"scMaxBufferedPosts":30}')}',
      );
      expect(proxy, isNull);
      expect(refusal!.reason, 'extra: unsupported fields: scMaxBufferedPosts');
    });

    test('a refused node leaves the others of the feed in', () {
      final good = jsonDecode(_xray({'path': '/x'}, remark: 'ok')) as List;
      final bad = jsonDecode(_xray({'path': '/x', 'headers': {}})) as List;
      final n = normalize(jsonEncode([...good, ...bad]));
      expect(n.proxies, hasLength(1));
      expect(n.groups!.single.remark, 'ok');
      expect(n.refused, ['r: xhttpSettings: unsupported fields: headers']);
    });

    test('a single-config object reports its refusal too', () {
      final profile =
          (jsonDecode(_xray({'path': '/x', 'extra': 1})) as List).single as Map;
      final n = normalize(jsonEncode({'outbounds': profile['outbounds']}));
      expect(n.proxies, isEmpty);
      expect(n.refused, ['xhttpSettings.extra: is not a JSON object']);
    });
  });
}
