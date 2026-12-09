import 'dart:convert';

import 'package:flint/common/share_link.dart';
import 'package:flutter_test/flutter_test.dart';

String _b64(String s) => base64.encode(utf8.encode(s));

// Xray's xmux defaults, written out when a link sets none.
const _xmuxDefaults = {
  'max-concurrency': '16-32',
  'max-connections': '0',
  'c-max-reuse-times': '0',
  'h-max-request-times': '600-900',
  'h-max-reusable-secs': '1800-3000',
  'h-keep-alive-period': 0,
};

const _xBase =
    'vless://00000000-0000-4000-8000-000000000001@c.example:443'
    '?type=xhttp&security=reality&pbk=K&sni=c.example&path=%2Fx';

String _extra(Object json) => Uri.encodeQueryComponent(jsonEncode(json));

Map<String, dynamic> _xOpts(String link) =>
    parseShareLink(link)!['xhttp-opts'] as Map<String, dynamic>;

// The reason [link] is refused; fails when it is not.
String _refusal(String link) {
  final (:proxy, :refusal) = readShareLink(link);
  expect(proxy, isNull, reason: link);
  expect(refusal, isNotNull, reason: link);
  return refusal!.reason;
}

void main() {
  group('parseShareLink vless', () {
    test('reality + vision over tcp', () {
      final p = parseShareLink(
        'vless://b831381d-6324-4d53-ad4f-8cda48b30811@1.2.3.4:443'
        '?encryption=none&security=reality&sni=example.com&fp=chrome'
        '&pbk=PUBKEY&sid=ab12&type=tcp&flow=xtls-rprx-vision#My%20Node',
      );
      expect(p, isNotNull);
      expect(p!['type'], 'vless');
      expect(p['name'], 'My Node');
      expect(p['server'], '1.2.3.4');
      expect(p['port'], 443);
      expect(p['uuid'], 'b831381d-6324-4d53-ad4f-8cda48b30811');
      expect(p['network'], 'tcp');
      expect(p['tls'], true);
      expect(p['flow'], 'xtls-rprx-vision');
      expect(p['servername'], 'example.com');
      expect(p['client-fingerprint'], 'chrome');
      expect(p['reality-opts'], {'public-key': 'PUBKEY', 'short-id': 'ab12'});
    });

    test('tls over ws maps ws-opts and omits reality', () {
      final p = parseShareLink(
        'vless://uuid@host:443?encryption=none&security=tls&sni=h.com'
        '&type=ws&path=%2Fws&host=h.com#ws',
      );
      expect(p!['network'], 'ws');
      expect(p['tls'], true);
      expect(p.containsKey('reality-opts'), false);
      expect(p['ws-opts'], {
        'path': '/ws',
        'headers': {'Host': 'h.com'},
      });
    });
  });

  group('honest-drop parity with xray_json', () {
    test('vless drops vision flow on a non-tcp network', () {
      final p = parseShareLink(
        'vless://uuid@1.2.3.4:443?security=tls&type=ws&path=%2Fws'
        '&flow=xtls-rprx-vision#n',
      );
      expect(p, isNotNull);
      expect(p!['network'], 'ws');
      expect(p.containsKey('flow'), isFalse);
    });

    test('vless reality with no pbk is dropped', () {
      final p = parseShareLink(
        'vless://uuid@1.2.3.4:443?security=reality&type=tcp&sni=e.com#n',
      );
      expect(p, isNull);
    });

    test('trojan drops vision flow on a non-tcp network', () {
      final p = parseShareLink(
        'trojan://pass@1.2.3.4:443?type=grpc&serviceName=gs'
        '&flow=xtls-rprx-vision#n',
      );
      expect(p, isNotNull);
      expect(p!['network'], 'grpc');
      expect(p.containsKey('flow'), isFalse);
    });
  });

  group('parseShareLink ss legacy base64 form', () {
    test(
      'a fully-base64 blob (no plaintext @) parses cipher/password/host',
      () {
        final p = parseShareLink(
          'ss://${_b64('aes-256-gcm:pass123@1.2.3.4:8388')}#legacy',
        );
        expect(p, isNotNull);
        expect(p!['cipher'], 'aes-256-gcm');
        expect(p['password'], 'pass123');
        expect(p['server'], '1.2.3.4');
        expect(p['port'], 8388);
      },
    );

    test('a base64 blob that decodes without an @ is dropped', () {
      expect(parseShareLink('ss://${_b64('no-at-sign-here')}#x'), isNull);
    });

    test('a legacy blob whose method:pass has no colon is dropped', () {
      expect(parseShareLink('ss://${_b64('methodpass@host:443')}#x'), isNull);
    });
  });

  test('parseShareLink vmess decodes base64 json', () {
    final json = jsonEncode({
      'v': '2',
      'ps': 'vm',
      'add': '1.1.1.1',
      'port': '443',
      'id': 'the-uuid',
      'aid': '0',
      'scy': 'auto',
      'net': 'ws',
      'type': 'none',
      'host': 'h.com',
      'path': '/p',
      'tls': 'tls',
      'sni': 'h.com',
    });
    final p = parseShareLink('vmess://${_b64(json)}');
    expect(p!['type'], 'vmess');
    expect(p['name'], 'vm');
    expect(p['server'], '1.1.1.1');
    expect(p['port'], 443);
    expect(p['uuid'], 'the-uuid');
    expect(p['alterId'], 0);
    expect(p['cipher'], 'auto');
    expect(p['network'], 'ws');
    expect(p['tls'], true);
    expect(p['servername'], 'h.com');
    expect(p['ws-opts'], {
      'path': '/p',
      'headers': {'Host': 'h.com'},
    });
  });

  test('parseShareLink ss (SIP002 base64 userinfo)', () {
    final p = parseShareLink(
      'ss://${_b64('aes-256-gcm:secretpass')}@1.2.3.4:8388#ss-node',
    );
    expect(p!['type'], 'ss');
    expect(p['name'], 'ss-node');
    expect(p['server'], '1.2.3.4');
    expect(p['port'], 8388);
    expect(p['cipher'], 'aes-256-gcm');
    expect(p['password'], 'secretpass');
  });

  group('parseShareLink ss SIP002 plugin', () {
    test('obfs plugin maps to plugin + plugin-opts', () {
      final p = parseShareLink(
        'ss://${_b64('aes-256-gcm:pw')}@1.2.3.4:8388'
        '?plugin=obfs-local%3Bobfs%3Dhttp%3Bobfs-host%3Dexample.com#n',
      );
      expect(p!['plugin'], 'obfs');
      expect(p['plugin-opts'], {'mode': 'http', 'host': 'example.com'});
    });

    test('v2ray-plugin maps mode/host/path/tls', () {
      final p = parseShareLink(
        'ss://${_b64('aes-256-gcm:pw')}@1.2.3.4:8388'
        '?plugin=v2ray-plugin%3Bmode%3Dwebsocket%3Bhost%3Dh.com%3Btls%3Bpath%3D%2Fx#n',
      );
      expect(p!['plugin'], 'v2ray-plugin');
      expect(p['plugin-opts'], {
        'mode': 'websocket',
        'host': 'h.com',
        'path': '/x',
        'tls': true,
      });
    });

    test('an unsupported plugin returns null (honest no-node), not broken', () {
      final p = parseShareLink(
        'ss://${_b64('aes-256-gcm:pw')}@1.2.3.4:8388?plugin=exotic-thing#n',
      );
      expect(p, isNull);
    });

    test('no plugin still parses and carries no plugin keys', () {
      final p = parseShareLink(
        'ss://${_b64('aes-256-gcm:pw')}@1.2.3.4:8388?foo=bar#n',
      );
      expect(p!['type'], 'ss');
      expect(p.containsKey('plugin'), false);
    });
  });

  test('parseShareLink trojan', () {
    final p = parseShareLink(
      'trojan://mypass@host.tld:443?sni=h.com&type=tcp#tj',
    );
    expect(p!['type'], 'trojan');
    expect(p['name'], 'tj');
    expect(p['server'], 'host.tld');
    expect(p['port'], 443);
    expect(p['password'], 'mypass');
    expect(p['sni'], 'h.com');
  });

  group('robustness', () {
    test('returns null for malformed / unknown', () {
      expect(parseShareLink('vless://'), isNull);
      expect(parseShareLink('not-a-scheme'), isNull);
      expect(parseShareLink('vless://uuid@host'), isNull); // no port
      expect(parseShareLink('tuic://x@h:443'), isNull); // no tuic parser yet
      expect(parseShareLink('hysteria2://h:443'), isNull); // no auth userinfo
    });
  });

  group('parseSubscriptionContent', () {
    test('decodes a base64 blob of multiple links', () {
      final body = _b64(
        'vless://uuid@1.2.3.4:443?security=tls&type=tcp#a\n'
        'trojan://pw@h.tld:443?type=tcp#b\n',
      );
      final res = parseSubscriptionContent(body);
      expect(res.proxies.length, 2);
      expect(res.proxies[0]['type'], 'vless');
      expect(res.proxies[1]['type'], 'trojan');
      expect(res.skipped, 0);
    });

    test('handles a plain newline list and skips garbage', () {
      const body =
          'vless://uuid@1.2.3.4:443?security=tls&type=tcp#a\n'
          '# a comment line\n'
          'trojan://pw@h.tld:443?type=tcp#b';
      expect(parseSubscriptionContent(body).proxies.length, 2);
    });

    test(
      'counts recognized-but-unsupported links as skipped, ignores garbage',
      () {
        const body =
            'vless://uuid@1.2.3.4:443?security=tls&type=tcp#a\n'
            'hysteria2://x@h:443#hy\n'
            'tuic://y@h:443#tu\n'
            'plain-garbage-line';
        final res = parseSubscriptionContent(body);
        expect(res.proxies.length, 2); // vless + hysteria2 now parse
        expect(res.skipped, 1); // only tuic recognized-but-unsupported
      },
    );
  });

  group('parseShareLink vless happ-tier transports', () {
    test('xhttp transport carries host + mode, no TLS', () {
      final p = parseShareLink(
        'vless://uuid@host:10443?encryption=none&security=none'
        '&type=xhttp&path=%2Fmy-bucket&host=s3.example&mode=stream-up#x',
      );
      expect(p!['network'], 'xhttp');
      expect(p['tls'], false);
      expect(p['xhttp-opts'], {
        'path': '/my-bucket',
        'mode': 'stream-up',
        'host': 's3.example',
        'reuse-settings': _xmuxDefaults,
      });
    });

    test('VLESS encryption (ML-KEM) passed through, none ignored', () {
      final p = parseShareLink(
        'vless://uuid@host:443?encryption=mlkem768x25519plus.native.0rtt.BLOB'
        '&security=none&type=xhttp#e',
      );
      expect(p!['encryption'], 'mlkem768x25519plus.native.0rtt.BLOB');
      final none = parseShareLink(
        'vless://uuid@host:443?encryption=none&type=tcp#n',
      );
      expect(none!.containsKey('encryption'), false);
    });

    test('grpc serviceName + alpn', () {
      final p = parseShareLink(
        'vless://uuid@host:443?security=reality&pbk=K&sid=ab&type=grpc'
        '&serviceName=grpc&alpn=h2#g',
      );
      expect(p!['grpc-opts'], {'grpc-service-name': 'grpc'});
      expect(p['alpn'], ['h2']);
    });
  });

  test('parseShareLink hysteria2', () {
    final p = parseShareLink(
      'hysteria2://secret@host.tld:443?sni=h.com&alpn=h3&obfs=salamander'
      '&obfs-password=xyz#hy',
    );
    expect(p!['type'], 'hysteria2');
    expect(p['name'], 'hy');
    expect(p['server'], 'host.tld');
    expect(p['port'], 443);
    expect(p['password'], 'secret');
    expect(p['sni'], 'h.com');
    expect(p['alpn'], ['h3']);
    expect(p['obfs'], 'salamander');
    expect(p['obfs-password'], 'xyz');
  });

  test('parseShareLink vmess grpc serviceName', () {
    final json = jsonEncode({
      'ps': 'vg',
      'add': '1.1.1.1',
      'port': '443',
      'id': 'u',
      'net': 'grpc',
      'path': 'mygrpc',
      'tls': 'tls',
    });
    final p = parseShareLink('vmess://${_b64(json)}');
    expect(p!['network'], 'grpc');
    expect(p['grpc-opts'], {'grpc-service-name': 'mygrpc'});
  });

  test('parseShareLink trojan flow + alpn', () {
    final p = parseShareLink(
      'trojan://pw@host:443?sni=h.com&flow=xtls-rprx-vision&alpn=h2,http%2F1.1#t',
    );
    expect(p!['flow'], 'xtls-rprx-vision');
    expect(p['alpn'], ['h2', 'http/1.1']);
  });

  group('vless xhttp extra and Throne aliases', () {
    test('extra carries padding, the other keys and xmux', () {
      final opts = _xOpts(
        '$_xBase&mode=packet-up&extra=${_extra({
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
          'xmux': {'maxConcurrency': '8-16', 'hMaxRequestTimes': 100, 'hKeepAlivePeriod': 15},
        })}#x',
      );
      expect(opts, {
        'path': '/x',
        'mode': 'packet-up',
        'x-padding-bytes': '100-1000',
        'x-padding-obfs-mode': true,
        'x-padding-key': 'k',
        'x-padding-header': 'X-P',
        'x-padding-placement': 'header',
        'x-padding-method': 'tokenish',
        'uplink-http-method': 'PUT',
        'uplink-data-placement': 'body',
        'uplink-data-key': 'd',
        'sc-max-each-post-bytes': 1000000,
        'sc-min-posts-interval-ms': '10-50',
        'no-grpc-header': true,
        // A partly set xmux turns the defaults of the rest off, as in Xray.
        'reuse-settings': {
          'max-concurrency': '8-16',
          'h-max-request-times': '100',
          'h-keep-alive-period': 15,
        },
      });
    });

    test('every alias lands where its extra key does', () {
      final opts = _xOpts(
        '$_xBase&x_padding_bytes=100-1000&no_grpc_header=1'
        '&sc_max_each_post_bytes=1000000&sc_min_posts_interval_ms=30'
        '&max_concurrency=16-32&max_connections=0&max_reuse_times=0'
        '&max_request_times=600-900&max_reusable_secs=1800-3000'
        '&keep_alive_period=15#x',
      );
      expect(opts, {
        'path': '/x',
        'mode': 'auto',
        'x-padding-bytes': '100-1000',
        'no-grpc-header': true,
        'sc-max-each-post-bytes': '1000000',
        'sc-min-posts-interval-ms': '30',
        'reuse-settings': {
          'max-concurrency': '16-32',
          'max-connections': '0',
          'c-max-reuse-times': '0',
          'h-max-request-times': '600-900',
          'h-max-reusable-secs': '1800-3000',
          'h-keep-alive-period': 15,
        },
      });
    });

    test('only padding keeps the xmux defaults', () {
      final opts = _xOpts('$_xBase&x_padding_bytes=100-1000#p');
      expect(opts['x-padding-bytes'], '100-1000');
      expect(opts['reuse-settings'], _xmuxDefaults);
    });

    test('a link with neither extra nor aliases gets the xmux defaults', () {
      expect(_xOpts('$_xBase#d'), {
        'path': '/x',
        'mode': 'auto',
        'reuse-settings': _xmuxDefaults,
      });
    });

    test('an alias that agrees with extra joins it', () {
      final extra = _extra({
        'xPaddingBytes': '100-1000',
        'xmux': {'maxConcurrency': '1'},
      });
      final opts = _xOpts(
        '$_xBase&extra=$extra&x_padding_bytes=100-1000&max_connections=4#b',
      );
      expect(opts['x-padding-bytes'], '100-1000');
      expect(opts['reuse-settings'], {
        'max-concurrency': '1',
        'max-connections': '4',
      });
    });

    test('1e+06 in extra and 1000000 in the link are one number', () {
      // jsonEncode would write 1000000; the link carries what Xray writes.
      final extra = Uri.encodeQueryComponent(
        '{"scMaxEachPostBytes":1e+06,"noGRPCHeader":true}',
      );
      final opts = _xOpts(
        '$_xBase&extra=$extra&sc_max_each_post_bytes=1000000'
        '&no_grpc_header=true#n',
      );
      expect(opts['sc-max-each-post-bytes'], 1000000);
      expect(opts['no-grpc-header'], true);
    });

    test('zero is the Xray default: not passed, xmux of zeros is none', () {
      final opts = _xOpts(
        '$_xBase&x_padding_bytes=0&sc_max_each_post_bytes=0'
        '&sc_min_posts_interval_ms=0-0&keep_alive_period=0'
        '&max_connections=0#z',
      );
      expect(opts.containsKey('x-padding-bytes'), isFalse);
      expect(opts.containsKey('sc-max-each-post-bytes'), isFalse);
      expect(opts.containsKey('sc-min-posts-interval-ms'), isFalse);
      expect(opts['reuse-settings'], _xmuxDefaults);

      // 0 in extra, 0-0 and an empty repeat in the link: all the same zero.
      final zz = _xOpts(
        '$_xBase&extra=${_extra({'xPaddingBytes': 0})}'
        '&x_padding_bytes=0-0&x_padding_bytes=#zz',
      );
      expect(zz.containsKey('x-padding-bytes'), isFalse);

      final xmuxZeros = _xOpts(
        '$_xBase&extra=${_extra({
          'xmux': {'maxConcurrency': '0', 'hKeepAlivePeriod': 0},
        })}#xz',
      );
      expect(xmuxZeros['reuse-settings'], _xmuxDefaults);
    });

    test('extra=null is no extra', () {
      expect(_xOpts('$_xBase&extra=null#e'), {
        'path': '/x',
        'mode': 'auto',
        'reuse-settings': _xmuxDefaults,
      });
    });

    test('host and mode in extra: the same value or the only one', () {
      final same = _xOpts(
        '$_xBase&host=h.example&mode=stream-one'
        '&extra=${_extra({'host': 'h.example', 'mode': 'stream-one'})}#s',
      );
      expect(same['host'], 'h.example');
      expect(same['mode'], 'stream-one');
      final only = _xOpts(
        '$_xBase&extra=${_extra({'host': 'h.example', 'mode': 'packet-up'})}#o',
      );
      expect(only['host'], 'h.example');
      expect(only['mode'], 'packet-up');
    });

    test('noGRPCHeader reads 0/1/true/false in the link, a bool in extra', () {
      for (final (v, want) in [
        ('0', false),
        ('1', true),
        ('false', false),
        ('true', true),
      ]) {
        expect(
          _xOpts('$_xBase&no_grpc_header=$v#g')['no-grpc-header'],
          want,
          reason: v,
        );
      }
      expect(
        _xOpts(
          '$_xBase&extra=${_extra({'noGRPCHeader': false})}#g',
        )['no-grpc-header'],
        false,
      );
    });

    test('a flag that does not read is said once, not as a contradiction', () {
      final reason = _refusal(
        '$_xBase&extra=${_extra({'noGRPCHeader': true})}&no_grpc_header=yes',
      );
      expect(reason, contains('expected 0 or 1'));
      expect(reason, isNot(contains('contradicts')));
    });

    test('contradictions and broken values refuse the link with a reason', () {
      final extra = _extra({
        'xPaddingBytes': '100-1000',
        'xmux': {'maxConcurrency': '1'},
      });
      final cases = {
        '$_xBase&extra=$extra&x_padding_bytes=1-2':
            'x_padding_bytes: "1-2" contradicts extra.xPaddingBytes 100-1000',
        '$_xBase&extra=$extra&max_concurrency=8':
            'max_concurrency: "8" contradicts extra.xmux.maxConcurrency 1',
        '$_xBase&keep_alive_period=soon':
            'keep_alive_period: expected a whole number, got "soon"',
        '$_xBase&no_grpc_header=yes':
            'no_grpc_header: expected 0 or 1, got "yes"',
        '$_xBase&extra=%5B%5D&x_padding_bytes=1-2':
            'extra: is not a JSON object',
        '$_xBase&extra=%7Bbroken': 'extra: is not a JSON object',
        '$_xBase&x_padding_bytes=1-2&x_padding_bytes=3-4':
            'x_padding_bytes: "3-4" contradicts "1-2"',
        '$_xBase&x_padding_bytes=&x_padding_bytes=1-2&x_padding_bytes=3-4':
            'x_padding_bytes: "3-4" contradicts "1-2"',
        '$_xBase&x_padding_bytes=0-0-0':
            'extra.xPaddingBytes: expected a number or a range',
        '$_xBase&max_concurrency=8-x':
            'extra.xmux.maxConcurrency: expected a number or a range',
        '$_xBase&extra=${_extra({'noGRPCHeader': 'yes'})}':
            'extra.noGRPCHeader: expected true or false',
        '$_xBase&extra=${_extra({'noGRPCHeader': 1})}':
            'extra.noGRPCHeader: expected true or false',
        '$_xBase&host=a.example&extra=${_extra({'host': 'b.example'})}':
            'extra.host: "b.example" contradicts "a.example"',
        '$_xBase&mode=packet-up&extra=${_extra({'mode': 'stream-up'})}':
            'extra.mode: "stream-up" contradicts "packet-up"',
        '$_xBase&extra=${_extra({'xmux': 'on'})}':
            'extra.xmux: expected an object',
        '$_xBase&extra=${_extra({
              'xmux': {'hKeepAlivePeriod': 1.5},
            })}':
            'extra.xmux.hKeepAlivePeriod: expected a whole number',
        '$_xBase&extra=${_extra({
              'headers': {'X': 'y'},
              'downloadSettings': <String, Object>{},
              'xmux': {'maxConcurrency': '1', 'extra': 1},
            })}':
            'extra: unsupported fields: downloadSettings, headers, xmux.extra',
        'trojan://pw@a.example:443?type=xhttp&x_padding_bytes=1-2':
            'type: XHTTP is supported for VLESS only',
        'trojan://pw@a.example:443?type=xhttp':
            'type: XHTTP is supported for VLESS only',
        '$_xBase&host=a.example&host=b.example':
            'host: "b.example" contradicts "a.example"',
        '$_xBase&host=a.example&host=b.example'
                '&extra=${_extra({'host': 'b.example'})}':
            'host: "b.example" contradicts "a.example"',
        '$_xBase&mode=packet-up&mode=stream-up':
            'mode: "stream-up" contradicts "packet-up"',
        '$_xBase&extra=${_extra({'xPaddingBytes': '1-2'})}'
                '&extra=${_extra({'xPaddingBytes': '3-4'})}':
            'extra: "{"xPaddingBytes":"3-4"}" contradicts',
        '$_xBase&path=%2Fb': 'path: "/b" contradicts "/x"',
        '$_xBase&keep_alive_period=99999999999999999999':
            'keep_alive_period: expected a whole number',
        '$_xBase&x_padding_bytes=99999999999':
            'extra.xPaddingBytes: expected a number or a range',
        '$_xBase&extra=${Uri.encodeQueryComponent('{"scMaxEachPostBytes":1e20}')}':
            'extra.scMaxEachPostBytes: expected a number or a range',
        '$_xBase&extra=${Uri.encodeQueryComponent('{"xmux":{"hKeepAlivePeriod":1e20}}')}':
            'extra.xmux.hKeepAlivePeriod: expected a whole number',
        '$_xBase&x_padding_bytes=8-1':
            'extra.xPaddingBytes: expected a number or a range',
        '$_xBase&max_request_times=900-600':
            'extra.xmux.hMaxRequestTimes: expected a number or a range',
        '$_xBase&extra=${_extra({'xPaddingBytes': null})}':
            'extra.xPaddingBytes: expected a plain value',
        '$_xBase&extra=${_extra({'xmux': null})}':
            'extra.xmux: expected an object',
        '$_xBase&extra=${_extra({
              'xmux': {'maxConcurrency': null},
            })}':
            'extra.xmux.maxConcurrency: expected a number or a range',
        '$_xBase&host=a.example&extra=${_extra({'host': null})}':
            'extra.host: "" contradicts "a.example"',
        '$_xBase&sni=a;b': 'query: a raw ";" in the parameters',
        'trojan://pw@a.example:443?sni=a;b': 'query: a raw ";"',
        'hysteria2://pw@a.example:443?sni=a;b': 'query: a raw ";"',
        'vmess://${_b64(jsonEncode({'add': 'a.example', 'port': 443, 'id': 'u', 'net': 'xhttp'}))}':
            'net: transport "xhttp" is not supported',
      };
      for (final MapEntry(key: link, value: want) in cases.entries) {
        expect(_refusal(link), contains(want), reason: link);
      }
    });

    test('a refused link keeps its name, and parseShareLink says null', () {
      const link = '$_xBase&x_padding_bytes=0-0-0#my%20node';
      expect(parseShareLink(link), isNull);
      expect(
        readShareLink(link).refusal!.describe(),
        'my node: extra.xPaddingBytes: '
        'expected a number or a range like 100-1000',
      );
    });

    test('a subscription skips a refused line and says why', () {
      final res = parseSubscriptionContent(
        '$_xBase#ok\n'
        '$_xBase&x_padding_bytes=1-2&x_padding_bytes=3-4#bad\n'
        'tuic://y@h:443#tu',
      );
      expect(res.proxies.map((p) => p['name']), ['ok']);
      expect(res.skipped, 2);
      expect(res.refused, ['bad: x_padding_bytes: "3-4" contradicts "1-2"']);
    });
  });

  group('vless xhttp: what the desktop reads alike', () {
    test('a repeated parameter with the same value is one value', () {
      final opts = _xOpts('$_xBase&host=a.example&host=a.example#r');
      expect(opts['host'], 'a.example');
    });

    test('the flag of no_grpc_header is its first value', () {
      expect(
        _xOpts(
          '$_xBase&no_grpc_header=&no_grpc_header=true#g',
        )['no-grpc-header'],
        false,
      );
    });

    test('an explicit null reads as the desktop reads it', () {
      final g = _xOpts('$_xBase&extra=${_extra({'noGRPCHeader': null})}#g');
      expect(g['no-grpc-header'], false);
      final h = _xOpts('$_xBase&extra=${_extra({'host': null})}#h');
      expect(h.containsKey('host'), isFalse);
      final k = _xOpts(
        '$_xBase&extra=${_extra({
          'xmux': {'maxConcurrency': '4', 'hKeepAlivePeriod': null},
        })}#k',
      );
      expect(k['reuse-settings'], {
        'max-concurrency': '4',
        'h-keep-alive-period': 0,
      });
    });

    test('%3B is a semicolon inside a value', () {
      expect(_xOpts('$_xBase&host=a%3Bb#s')['host'], 'a;b');
    });
  });
}
